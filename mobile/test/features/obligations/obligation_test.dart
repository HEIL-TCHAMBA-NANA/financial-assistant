import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_error.dart';
import 'package:financial_assistant/features/accounting/domain/account.dart';
import 'package:financial_assistant/features/accounting/domain/commands.dart';
import 'package:financial_assistant/features/accounting/domain/transaction_kind.dart';
import 'package:financial_assistant/features/accounting/infrastructure/sqlite_accounting_ledger.dart';
import 'package:financial_assistant/features/budget/application/budget_service.dart';
import 'package:financial_assistant/features/budget/application/plan_service.dart';
import 'package:financial_assistant/features/budget/application/statistics_service.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/budget/domain/statistics.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_cycle_store.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_plan_store.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_statistics_store.dart';
import 'package:financial_assistant/features/obligations/application/obligation_service.dart';
import 'package:financial_assistant/features/obligations/domain/obligation.dart';
import 'package:financial_assistant/features/obligations/infrastructure/sqlite_obligation_store.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

import '../budget/cycle_test.dart' show CycleFixture, d, m, noon;

/// Dettes et créances (V0.4 lot 1, ADR-093). Noms et montants fictifs.
/// Cycle : 9 octobre au 8 novembre 2026. Revenu initial de 100 000.
void main() {
  late CycleFixture f;
  late ObligationService service;
  late StatisticsService stats;
  late SqliteAccountingLedger ledger;
  late Wallet cash;

  setUp(() async {
    f = CycleFixture();
    await f.start();
    f.now = noon('2026-10-20');
    ledger = SqliteAccountingLedger(f.db);
    service = ObligationService(
      repository: SqliteObligationStore(f.db),
      receipts: f.store,
      ledger: ledger,
      budget: f.store,
      wallets: f.wallets,
      unitOfWork: DriftUnitOfWork(f.db),
      clock: () => f.now,
    );
    stats = StatisticsService(
      stats: SqliteStatisticsStore(f.db),
      cycles: SqliteCycleStore(f.db),
      plans: SqlitePlanStore(f.db),
      clock: () => f.now,
    );
    cash = await f.wallet('Caisse');
    await f.income(cash, 100000, '2026-10-10');
  });
  tearDown(() => f.db.close());

  BigInt n(int v) => BigInt.from(v);

  Future<String> create(
    ObligationKind kind,
    int amount, {
    String name = 'Awa Fictive',
    String on = '2026-10-12',
    bool existing = false,
    EnvelopeCode? envelope,
    int? fee,
    String? due,
    String? key,
    bool confirm = false,
    String? reason,
  }) => service.create(
    ownerId: f.owner,
    idempotencyKey: key ?? f.key(),
    kind: kind,
    counterparty: name,
    amount: m(amount),
    occurredAt: noon(on),
    walletId: existing ? null : cash.id,
    envelopeId: envelope == null ? null : f.main[envelope],
    fee: fee == null ? null : m(fee),
    dueOn: due == null ? null : d(due),
    confirmNegativeBalance: confirm,
    derogationReason: reason,
  );
  Future<String> borrow(int v) => create(ObligationKind.debt, v);
  Future<String> lend(int v) => create(ObligationKind.receivable, v);

  Future<String> pay(
    String id,
    int amount, {
    int? charges,
    EnvelopeCode? envelope,
    String on = '2026-10-15',
    String? key,
    bool confirm = false,
  }) => service.pay(
    ownerId: f.owner,
    idempotencyKey: key ?? f.key(),
    obligationId: id,
    walletId: cash.id,
    amount: m(amount),
    charges: charges == null ? null : m(charges),
    envelopeId: envelope == null ? null : f.main[envelope],
    occurredAt: noon(on),
    confirmNegativeBalance: confirm,
  );

  Future<String> writeOff(String id) => service.writeOff(
    ownerId: f.owner,
    idempotencyKey: f.key(),
    obligationId: id,
    occurredAt: noon('2026-10-18'),
  );

  Future<void> cancel(String id, String tx) => service.cancelOperation(
    ownerId: f.owner,
    idempotencyKey: f.key(),
    obligationId: id,
    transactionId: tx,
  );

  Future<Obligation> get(String id) async =>
      (await service.report(f.owner)).items.firstWhere((o) => o.id == id);
  Future<BudgetOverview> overview() => f.budget.overview(f.owner);
  Future<int> position(EnvelopeCode code) async => (await overview()).envelopes
      .firstWhere((b) => b.envelope.code == code)
      .total
      .minor
      .toInt();
  Future<CycleStats> cycle() async {
    final r = await stats.report(f.owner);
    return r.cycles[r.indexOf(r.current)];
  }

  Matcher refused(ObligationErrorCode code) =>
      throwsA(isA<ObligationException>().having((e) => e.code, 'code', code));

  test('AC-069-01 : emprunt = passif, argent non affecté, ni revenu ni '
      'répartition ni dîme', () async {
    final tithe = await position(EnvelopeCode.tithe);
    final id = await borrow(30000);
    final o = await get(id);
    expect(o.remaining, m(30000));
    expect(o.status, ObligationStatus.open);
    final b = await overview();
    expect(b.treasury.minor, n(130000));
    expect(b.unassigned[cash.id]!.minor, n(30000));
    expect(b.inconsistentWallets, isEmpty);
    expect(await position(EnvelopeCode.tithe), tithe);
    final s = await cycle();
    expect(s.income, n(100000));
    expect(s.expenses, BigInt.zero);
    expect(s.obligations, n(30000));
    expect(s.treasuryChange, n(130000));
  });

  test('AC-070-01, INV-011 : prêt payé par Help, hors trésorerie et hors '
      'dépenses ; frais d\'envoi en dépense', () async {
    final id = await create(ObligationKind.receivable, 8000, fee: 200);
    final o = await get(id);
    expect(o.remaining, m(8000));
    expect(o.origin.charges, m(200));
    expect((await overview()).treasury.minor, n(91800));
    expect(await position(EnvelopeCode.help), 10000 - 8200);
    final s = await cycle();
    expect(s.expenses, n(200));
    expect(s.obligations, n(-8000));
    expect(s.treasuryChange, n(91800));
  });

  test('AC-072-01, INV-022 : remboursement reçu rendu à l\'enveloppe du prêt, '
      'sans revenu', () async {
    final id = await create(
      ObligationKind.receivable,
      8000,
      envelope: EnvelopeCode.personalHelp,
    );
    await pay(id, 3000);
    expect((await get(id)).remaining, m(5000));
    expect(await position(EnvelopeCode.personalHelp), 10000 - 5000);
    expect((await cycle()).income, n(100000));
    await expectLater(
      pay(id, 1000, envelope: EnvelopeCode.savings),
      refused(ObligationErrorCode.invalidAmount),
    );
    await expectLater(
      pay(id, 1000, charges: 10),
      refused(ObligationErrorCode.invalidAmount),
    );
  });

  test('AC-073-01, AC-074-01 : dette réglée en deux fois ; intérêts en '
      'dépense ; ni trop-perçu ni double règlement', () async {
    final id = await borrow(10000);
    await pay(id, 4000, charges: 500);
    var o = await get(id);
    expect(o.remaining, m(6000));
    expect(o.repaid, n(4000));
    expect(await position(EnvelopeCode.personalUsage), 30000 - 4500);
    await expectLater(
      pay(id, 6001),
      refused(ObligationErrorCode.exceedsRemaining),
    );
    final key = f.key();
    final tx = await pay(id, 6000, key: key, envelope: EnvelopeCode.help);
    expect(await pay(id, 6000, key: key, envelope: EnvelopeCode.help), tx);
    o = await get(id);
    expect(o.remaining.isZero, isTrue);
    expect(o.status, ObligationStatus.settled);
    await expectLater(pay(id, 1), refused(ObligationErrorCode.closed));
    final s = await cycle();
    expect(s.expenses, n(500));
    expect(s.obligations, BigInt.zero);
  });

  test('même clé, autre contenu : conflit, rien d\'enregistré', () async {
    final key = f.key();
    final id = await create(ObligationKind.debt, 5000, key: key);
    expect(await create(ObligationKind.debt, 5000, key: key), id);
    await expectLater(
      create(ObligationKind.debt, 6000, key: key),
      refused(ObligationErrorCode.idempotencyConflict),
    );
    expect(await f.count('obligations'), 1);
  });

  test('DM-07 : passage en perte explicite, sans effet sur l\'argent ni les '
      'dépenses, annulable', () async {
    final debt = await borrow(1000);
    await expectLater(
      writeOff(debt),
      refused(ObligationErrorCode.notReceivable),
    );
    final id = await lend(8000);
    await pay(id, 3000);
    final before = await overview();
    final tx = await writeOff(id);
    var o = await get(id);
    expect(o.status, ObligationStatus.writtenOff);
    expect(o.remaining.isZero, isTrue);
    expect((await overview()).treasury.minor, before.treasury.minor);
    expect(await position(EnvelopeCode.help), 10000 - 5000);
    expect((await cycle()).expenses, BigInt.zero);
    await cancel(id, tx);
    o = await get(id);
    expect(o.status, ObligationStatus.open);
    expect(o.remaining, m(5000));
  });

  test('annulations : remboursement d\'abord, origine ensuite ; tout revient '
      'à l\'état initial', () async {
    final id = await lend(8000);
    final origin = (await get(id)).origin.transactionId;
    final payment = await pay(id, 8000);
    await expectLater(
      cancel(id, origin),
      refused(ObligationErrorCode.hasPayments),
    );
    // Défense SQL : même en passant directement par le registre.
    await expectLater(
      ledger.reverse(
        ReverseTransactionCommand(
          ownerId: f.owner,
          idempotencyKey: f.key(),
          transactionId: origin,
          occurredAt: noon('2026-10-18'),
        ),
      ),
      throwsA(
        isA<AccountingException>().having(
          (e) => e.code,
          'code',
          AccountingErrorCode.integrityViolation,
        ),
      ),
    );
    await cancel(id, payment);
    expect((await get(id)).remaining, m(8000));
    await expectLater(
      cancel(id, payment),
      refused(ObligationErrorCode.operationNotActive),
    );
    await cancel(id, origin);
    expect((await get(id)).status, ObligationStatus.cancelled);
    final b = await overview();
    expect(b.treasury.minor, n(100000));
    expect(b.inconsistentWallets, isEmpty);
    expect(await position(EnvelopeCode.help), 10000);
    final s = await cycle();
    expect(s.obligations, BigInt.zero);
    expect(s.expenses, BigInt.zero);
    await expectLater(pay(id, 1), refused(ObligationErrorCode.closed));
  });

  test('déjà existant avant l\'application : aucun argent en mouvement ; '
      'remboursement reçu non affecté', () async {
    final before = await overview();
    final debt = await create(
      ObligationKind.debt,
      20000,
      existing: true,
      due: '2026-10-01',
    );
    final loan = await create(ObligationKind.receivable, 6000, existing: true);
    final o = await get(debt);
    expect(o.remaining, m(20000));
    expect(o.origin.kind, TransactionKind.obligationOpening);
    expect(o.dueState(d('2026-10-20')), DueState.late);
    expect((await overview()).treasury.minor, before.treasury.minor);
    expect((await cycle()).treasuryChange, n(100000));
    await pay(loan, 6000);
    expect((await overview()).unassigned[cash.id]!.minor, n(6000));
    await expectLater(
      create(ObligationKind.receivable, 100, existing: true, fee: 5),
      refused(ObligationErrorCode.invalidAmount),
    );
  });

  test(
    'AC-071-01 : échéance conservée, modifiable, rappel et retard',
    () async {
      final id = await create(ObligationKind.debt, 5000, due: '2026-11-20');
      Future<DueState> state(String today) async =>
          (await get(id)).dueState(d(today));
      expect(await state('2026-11-12'), DueState.later);
      expect(await state('2026-11-13'), DueState.soon);
      expect(await state('2026-11-20'), DueState.soon);
      expect(await state('2026-11-21'), DueState.late);
      Future<void> due(String? on) => service.setDueOn(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        obligationId: id,
        dueOn: on == null ? null : d(on),
      );
      await due('2026-12-20');
      expect((await get(id)).dueOn, d('2026-12-20'));
      await expectLater(
        due('2026-10-01'),
        refused(ObligationErrorCode.invalidDueDate),
      );
      await due(null);
      expect(await state('2030-01-01'), DueState.none);
      await due('2026-10-13');
      expect((await service.report(f.owner)).count(DueState.late), 1);
      await pay(id, 5000);
      expect((await service.report(f.owner)).count(DueState.late), 0);
    },
  );

  test('dates : ni futures, ni avant la dette', () async {
    final id = await borrow(5000);
    await expectLater(
      pay(id, 100, on: '2026-10-11'),
      refused(ObligationErrorCode.beforeOrigin),
    );
    await expectLater(
      create(ObligationKind.debt, 100, on: '2999-01-01'),
      throwsA(isA<AccountingException>()),
    );
    expect(await f.count('obligations'), 1);
  });

  test('solde négatif confirmé ; Savings justifié ; un refus n\'enregistre '
      'rien', () async {
    await expectLater(
      lend(100001),
      refused(ObligationErrorCode.negativeBalanceConfirmationRequired),
    );
    await expectLater(
      create(ObligationKind.receivable, 1000, envelope: EnvelopeCode.savings),
      throwsA(
        isA<BudgetException>().having(
          (e) => e.code,
          'code',
          BudgetErrorCode.derogationRequired,
        ),
      ),
    );
    for (final t in [
      'obligations',
      'obligation_operations',
      'counterparties',
    ]) {
      expect(await f.count(t), 0, reason: t);
    }
    await create(ObligationKind.receivable, 100001, confirm: true);
    await create(
      ObligationKind.receivable,
      1000,
      envelope: EnvelopeCode.savings,
      confirm: true,
      reason: 'Urgence fictive',
    );
    expect(await f.count('derogations'), 1);
  });

  test('un emprunt placé dans Savings n\'est pas de l\'épargne', () async {
    final before = await cycle();
    await create(ObligationKind.debt, 50000, envelope: EnvelopeCode.savings);
    final after = await cycle();
    expect(after.savingsNetRate!.permille, before.savingsNetRate!.permille);
    expect(await position(EnvelopeCode.savings), 90000);
  });

  test('budget du cycle : seuls intérêts et frais sont consommés', () async {
    final plans = PlanService(
      plans: SqlitePlanStore(f.db),
      cycles: SqliteCycleStore(f.db),
      budget: f.store,
      ledger: ledger,
      unitOfWork: DriftUnitOfWork(f.db),
      clock: () => f.now,
    );
    Future<BigInt> consumed() async =>
        (await plans.report(f.owner)).progress
            .fold<BigInt>(BigInt.zero, (t, p) => t + p.consumed);
    final id = await borrow(10000);
    await pay(id, 4000);
    expect(await consumed(), BigInt.zero);
    final tx = await pay(id, 4000, charges: 300);
    expect(await consumed(), n(300));
    await cancel(id, tx);
    expect(await consumed(), BigInt.zero);
  });

  test('contrepartie réutilisée sans tenir compte de la casse, renommée '
      'partout, sans doublon', () async {
    await borrow(1000);
    await create(ObligationKind.receivable, 500, name: '  awa fictive ');
    await create(ObligationKind.debt, 500, name: 'Éric Exemple');
    final all = await service.counterparties(f.owner);
    expect(all.map((c) => c.label), ['Awa Fictive', 'Éric Exemple']);
    Future<void> rename(String label) => service.renameCounterparty(
      ownerId: f.owner,
      idempotencyKey: f.key(),
      counterpartyId: all.first.id,
      label: label,
    );
    await expectLater(
      rename('eric exemple'),
      refused(ObligationErrorCode.duplicateCounterparty),
    );
    await rename('Awa Renommée');
    expect(
      (await service.report(f.owner)).items.map((o) => o.counterparty.label),
      containsAll(['Awa Renommée', 'Éric Exemple']),
    );
    await expectLater(borrowNamed(create, ' '), throwsA(anything));
  });

  test(
    'défense SQL : lien invalide, colonnes figées, aucune suppression',
    () async {
      final id = await borrow(1000);
      final income = await f.income(cash, 10, '2026-10-12');
      for (final sql in [
        "INSERT INTO obligation_operations VALUES ('$income', '${f.owner}', "
            "'$id', 'PAYMENT')",
        "UPDATE obligations SET kind = 'RECEIVABLE'",
        'DELETE FROM obligations',
        'DELETE FROM obligation_operations',
        "UPDATE obligation_operations SET role = 'PAYMENT'",
        'DELETE FROM counterparties',
      ]) {
        await expectLater(
          f.db.customStatement(sql),
          throwsA(anything),
          reason: sql,
        );
      }
    },
  );

  test('propriété : 200 opérations aléatoires ; restants dus, trésorerie et '
      'enveloppes restent cohérents', () async {
    final random = Random(20261216);
    final expected = <String, int>{};
    final payments = <(String, String, int)>[];
    var treasury = 100000;
    for (var i = 0; i < 200; i++) {
      final on = '${CivilDay(2026, 10, 12).addDays(random.nextInt(8))}';
      final v = 1 + random.nextInt(20000);
      switch (random.nextInt(4)) {
        case 0:
          final debt = random.nextBool();
          final id = await create(
            debt ? ObligationKind.debt : ObligationKind.receivable,
            v,
            name: 'Personne fictive ${random.nextInt(5)}',
            confirm: true,
          );
          expected[id] = v;
          treasury += debt ? v : -v;
        case 1 || 2 when expected.values.any((x) => x > 0):
          final open = [
            for (final e in expected.entries)
              if (e.value > 0) e.key,
          ];
          final id = open[random.nextInt(open.length)];
          final part = 1 + random.nextInt(expected[id]!);
          final tx = await pay(id, part, on: on, confirm: true);
          expected[id] = expected[id]! - part;
          treasury += (await get(id)).kind == ObligationKind.debt
              ? -part
              : part;
          payments.add((id, tx, part));
        case 3 when payments.isNotEmpty:
          final (id, tx, part) = payments.removeAt(
            random.nextInt(payments.length),
          );
          await cancel(id, tx);
          expected[id] = expected[id]! + part;
          treasury += (await get(id)).kind == ObligationKind.debt
              ? part
              : -part;
      }
    }
    final report = await service.report(f.owner);
    expect({for (final o in report.items) o.id: o.remaining.minor}, expected);
    final b = await overview();
    expect(b.treasury.minor, n(treasury));
    expect(b.inconsistentWallets, isEmpty);
    final s = await stats.report(f.owner);
    expect(
      s.cycles.fold(BigInt.zero, (t, c) => t + c.treasuryChange),
      n(treasury),
    );
    expect(AccountFunction.debt.family, AccountFamily.liability);
  });
}

Future<String> borrowNamed(
  Future<String> Function(ObligationKind, int, {String name}) create,
  String name,
) => create(ObligationKind.debt, 100, name: name);
