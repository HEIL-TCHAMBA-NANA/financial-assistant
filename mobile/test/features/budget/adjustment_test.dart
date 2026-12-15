import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/features/accounting/infrastructure/sqlite_accounting_ledger.dart';
import 'package:financial_assistant/features/budget/application/adjustment_service.dart';
import 'package:financial_assistant/features/budget/domain/adjustment.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

import 'cycle_test.dart' show CycleFixture;

/// Rééquilibrage et répartition alternative (V0.3 lot 1, ADR-090). Données
/// fictives.
void main() {
  late CycleFixture f;
  late AdjustmentService adjust;
  late Wallet cash;

  setUp(() async {
    f = CycleFixture();
    await f.start();
    adjust = AdjustmentService(
      repo: f.store,
      ledger: SqliteAccountingLedger(f.db),
      wallets: f.wallets,
      unitOfWork: DriftUnitOfWork(f.db),
      clock: () => f.now,
    );
    cash = await f.wallet('Caisse');
  });
  tearDown(() => f.db.close());

  Matcher refused(BudgetErrorCode code) =>
      throwsA(isA<BudgetException>().having((e) => e.code, 'code', code));

  Future<Map<EnvelopeCode, int>> totals() async {
    final o = await f.budget.overview(f.owner);
    expect(o.inconsistentWallets, isEmpty);
    return {
      for (final b in o.envelopes)
        if (b.envelope.isMain) b.envelope.code: b.total.minor.toInt(),
    };
  }

  Future<int> count(String table) async =>
      (await f.db.customSelect('SELECT count(*) AS n FROM $table').getSingle())
          .read<int>('n');

  group('Rééquilibrage (US-056, US-057)', () {
    test(
      'AC-056-01 puis AC-057-01 : proposition sans effet ; accord = un '
      'seul mouvement, sans écriture comptable ; rejeu sans doublon',
      () async {
        await f.income(cash, 10000, '2026-10-10');
        await f.expense(cash, 5000, '2026-10-11');
        final before = await totals();
        expect(before[EnvelopeCode.personalUsage], -2000);
        final movements = await count('budget_movements');
        final postings = await count('postings');

        final p = await adjust.rebalanceProposal(f.owner);
        expect(
          [for (final m in p.moves) (m.fromEnvelopeId, m.amountMinor)],
          [
            (f.main[EnvelopeCode.personalHelp], 1000),
            (f.main[EnvelopeCode.help], 1000),
          ],
        );
        expect(p.uncovered, isEmpty);
        expect(await totals(), before);
        expect(await count('budget_movements'), movements);

        Future<String> apply() => adjust.applyRebalance(
          ownerId: f.owner,
          idempotencyKey: 'rebalance-key-1',
          moves: p.moves,
        );
        final id = await apply();
        expect(await apply(), id);
        expect(await count('budget_movements'), movements + 1);
        expect(await count('postings'), postings);
        expect(await totals(), {
          ...before,
          EnvelopeCode.personalUsage: 0,
          EnvelopeCode.personalHelp: 0,
          EnvelopeCode.help: 0,
        });
        expect((await adjust.rebalanceProposal(f.owner)).moves, isEmpty);
      },
    );

    test(
      'déficit trop grand : Savings et Tithe intactes, reste signalé',
      () async {
        await f.income(cash, 10000, '2026-10-10');
        await f.expense(cash, 9000, '2026-10-11');
        final p = await adjust.rebalanceProposal(f.owner);
        expect(p.uncovered, {
          f.main[EnvelopeCode.personalUsage]!: BigInt.from(4000),
        });
        await adjust.applyRebalance(
          ownerId: f.owner,
          idempotencyKey: f.key(),
          moves: p.moves,
        );
        final after = await totals();
        expect(after[EnvelopeCode.savings], 4000);
        expect(after[EnvelopeCode.tithe], 1000);
        expect(after[EnvelopeCode.personalUsage], -4000);
      },
    );

    test(
      'proposition périmée ou modifiée : refusée, rien n\'est écrit',
      () async {
        await f.income(cash, 10000, '2026-10-10');
        await f.expense(cash, 4000, '2026-10-11');
        final old = await adjust.rebalanceProposal(f.owner);
        await f.expense(cash, 500, '2026-10-11');
        final movements = await count('budget_movements');
        for (final moves in [old.moves, const <EnvelopeMove>[]]) {
          await expectLater(
            adjust.applyRebalance(
              ownerId: f.owner,
              idempotencyKey: f.key(),
              moves: moves,
            ),
            refused(BudgetErrorCode.proposalChanged),
          );
        }
        expect(await count('budget_movements'), movements);
      },
    );

    test('propriétés sur 2 000 cas aléatoires : total par portefeuille '
        'conservé, aucune source en déficit, sources autorisées seulement', () {
      final random = Random(20261215);
      final envelopes = [
        for (final (i, c) in EnvelopeCode.main.indexed)
          Envelope(id: c.code, code: c, label: c.code, sortOrder: i),
      ];
      const allowed = {null, 'PERSONAL_USAGE', 'PERSONAL_HELP', 'HELP'};
      for (var n = 0; n < 2000; n++) {
        final positions = <(String, String?), BigInt>{
          for (final w in ['a', 'b'])
            for (final e in [null, ...envelopes.map((e) => e.id)])
              if (random.nextBool())
                (w, e): BigInt.from(random.nextInt(2001) - 1000),
        };
        BigInt total(Map<(String, String?), BigInt> p, String? e) => p.entries
            .where((x) => x.key.$2 == e)
            .fold(BigInt.zero, (t, x) => t + x.value);
        final p = RebalanceProposal.of(envelopes, positions);
        final after = {...positions};
        for (final m in p.moves) {
          expect(m.amountMinor, greaterThan(0));
          expect(allowed, contains(m.fromEnvelopeId));
          final v = BigInt.from(m.amountMinor);
          final from = (m.walletId, m.fromEnvelopeId);
          after[from] = after[from]! - v;
          expect(after[from]! >= BigInt.zero, isTrue);
          final to = (m.walletId, m.toEnvelopeId);
          after[to] = after[to]! + v;
        }
        for (final e in envelopes) {
          final was = total(positions, e.id);
          final now = total(after, e.id);
          if (was >= BigInt.zero) {
            expect(now >= BigInt.zero, isTrue);
          } else {
            expect(now <= BigInt.zero && now >= was, isTrue);
            expect(p.uncovered[e.id] ?? BigInt.zero, -now);
          }
        }
      }
    });
  });

  group('Répartition alternative (US-050)', () {
    Map<String, int> parts(int s, int pu, int ph, int h, int t) => {
      f.main[EnvelopeCode.savings]!: s,
      f.main[EnvelopeCode.personalUsage]!: pu,
      f.main[EnvelopeCode.personalHelp]!: ph,
      f.main[EnvelopeCode.help]!: h,
      f.main[EnvelopeCode.tithe]!: t,
    };
    Future<String> apply(
      String tx,
      Map<String, int> basisPoints, {
      String? reason,
      String? key,
    }) => adjust.applyAlternative(
      ownerId: f.owner,
      idempotencyKey: key ?? f.key(),
      transactionId: tx,
      basisPoints: basisPoints,
      derogationReason: reason,
    );

    test('AC-050-01 : somme exacte, une seule fois, politique inchangée ; '
        'rejeu sans doublon', () async {
      final tx = await f.income(cash, 10001, '2026-10-10');
      final policy = (await f.budget.activePolicy(f.owner))!.id;
      final before = await totals();
      expect((await adjust.incomeAllocation(f.owner, tx))!.total, 10001);
      expect(await totals(), before);

      final id = await apply(
        tx,
        parts(6000, 1000, 1000, 1000, 1000),
        key: 'alt-key-0001',
      );
      expect(
        await apply(
          tx,
          parts(6000, 1000, 1000, 1000, 1000),
          key: 'alt-key-0001',
        ),
        id,
      );
      final after = await totals();
      expect(after.values.reduce((a, b) => a + b), 10001);
      expect(after[EnvelopeCode.savings], closeTo(6000, 1));
      expect((await f.budget.activePolicy(f.owner))!.id, policy);
      await expectLater(
        apply(tx, parts(7000, 0, 1000, 1000, 1000)),
        refused(BudgetErrorCode.alternativeUnavailable),
      );
    });

    test('baisser Savings exige une justification tracée', () async {
      final tx = await f.income(cash, 10000, '2026-10-10');
      final lower = parts(1000, 6000, 1000, 1000, 1000);
      await expectLater(
        apply(tx, lower),
        refused(BudgetErrorCode.derogationRequired),
      );
      expect((await totals())[EnvelopeCode.savings], 4000);
      await apply(tx, lower, reason: 'Achat fictif indispensable');
      expect((await totals())[EnvelopeCode.savings], 1000);
      final d = (await f.cycles.derogations(f.owner)).single;
      expect(d.amountMinor, 3000);
    });

    test('annuler le revenu défait aussi la répartition alternative', () async {
      await f.income(cash, 5000, '2026-10-10');
      final before = await totals();
      final tx = await f.income(cash, 10000, '2026-10-10');
      await apply(tx, parts(9000, 0, 0, 0, 1000));
      await f.ops.cancel(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        transactionId: tx,
      );
      expect(await totals(), before);
      await expectLater(
        apply(tx, parts(5000, 2000, 1000, 1000, 1000)),
        refused(BudgetErrorCode.alternativeUnavailable),
      );
    });

    test('parts invalides, identiques, ou dépense : refusées', () async {
      final tx = await f.income(cash, 10000, '2026-10-10');
      for (final (p, code) in [
        (parts(4000, 3000, 1000, 1000, 999), BudgetErrorCode.invalidPolicy),
        (parts(11000, -1000, 0, 0, 0), BudgetErrorCode.invalidPolicy),
        ({f.main[EnvelopeCode.savings]!: 10000}, BudgetErrorCode.invalidPolicy),
        (
          parts(4000, 3000, 1000, 1000, 1000),
          BudgetErrorCode.alternativeUnchanged,
        ),
      ]) {
        await expectLater(apply(tx, p), refused(code));
      }
      final expense = await f.expense(cash, 100, '2026-10-11');
      await expectLater(
        apply(expense, parts(10000, 0, 0, 0, 0)),
        refused(BudgetErrorCode.alternativeUnavailable),
      );
    });
  });
}
