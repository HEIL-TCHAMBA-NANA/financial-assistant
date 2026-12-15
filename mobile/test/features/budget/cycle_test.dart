import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/accounting/infrastructure/sqlite_accounting_ledger.dart';
import 'package:financial_assistant/features/budget/application/budget_service.dart';
import 'package:financial_assistant/features/budget/application/cycle_service.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/cycle_ledger.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_budget_store.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_cycle_store.dart';
import 'package:financial_assistant/features/transactions/application/operations_service.dart';
import 'package:financial_assistant/features/transactions/infrastructure/sqlite_operations_repository.dart';
import 'package:financial_assistant/features/wallets/application/wallet_service.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';
import 'package:financial_assistant/features/wallets/infrastructure/sqlite_wallet_repository.dart';

import '../../support/schema_downgrade.dart';

const xaf = Currency.xaf;
Money m(int v) => Money(v, xaf);
CivilDay d(String s) => CivilDay.parse(s);

/// Instant à midi (heure de Douala) du jour [s].
DateTime noon(String s) {
  final c = d(s);
  return DateTime.utc(c.year, c.month, c.day, 11);
}

/// Cycle financier de bout en bout (V0.2 lot 2, ADR-084), horloge
/// contrôlée pour le registre budgétaire et le cycle. Données fictives.
final class CycleFixture {
  CycleFixture([AppDatabase? file]) : db = file ?? AppDatabase.inMemory() {
    final ledger = SqliteAccountingLedger(db);
    store = SqliteBudgetStore(db, clock: () => now);
    wallets = WalletService(
      ledger: ledger,
      budget: store,
      repository: SqliteWalletRepository(db),
      unitOfWork: DriftUnitOfWork(db),
    );
    ops = OperationsService(
      ledger: ledger,
      budget: store,
      wallets: wallets,
      repository: SqliteOperationsRepository(db),
      unitOfWork: DriftUnitOfWork(db),
      clock: () => now,
    );
    budget = BudgetService(
      repository: store,
      ledger: ledger,
      wallets: wallets,
      unitOfWork: DriftUnitOfWork(db),
      clock: () => now,
    );
    cycles = CycleService(
      cycles: SqliteCycleStore(db),
      budget: store,
      ledger: ledger,
      unitOfWork: DriftUnitOfWork(db),
      clock: () => now,
    );
  }

  final AppDatabase db;
  late final SqliteBudgetStore store;
  late final WalletService wallets;
  late final OperationsService ops;
  late final BudgetService budget;
  late final CycleService cycles;
  late String owner;
  late Map<EnvelopeCode, String> main;
  late Map<String, String> subs;
  DateTime now = noon('2026-10-10');
  var _seq = 0;

  String key() => 'cyc-key-${(_seq++).toString().padLeft(6, '0')}';

  Future<void> start() async {
    owner = await wallets.bootstrap();
    final all = await budget.envelopes(owner);
    main = {
      for (final e in all)
        if (e.isMain) e.code: e.id,
    };
    subs = {
      for (final e in all)
        if (!e.isMain) e.label: e.id,
    };
  }

  Future<Wallet> wallet(String label) => wallets.createWallet(
    ownerId: owner,
    idempotencyKey: key(),
    label: label,
    type: WalletType.cash,
    occurredAt: noon('2026-10-10'),
  );

  Future<String> income(Wallet w, int v, String on) => ops.recordIncome(
    ownerId: owner,
    idempotencyKey: key(),
    walletId: w.id,
    amount: m(v),
    occurredAt: noon(on),
  );

  Future<String> expense(
    Wallet w,
    int v,
    String on, {
    EnvelopeCode? envelope,
    String? reason,
  }) => ops.recordExpense(
    ownerId: owner,
    idempotencyKey: key(),
    walletId: w.id,
    amount: m(v),
    occurredAt: noon(on),
    envelopeId: envelope == null ? null : main[envelope],
    confirmNegativeBalance: true,
    derogationReason: reason,
  );

  Future<int> count(String table) async =>
      (await db.customSelect('SELECT count(*) AS n FROM $table').getSingle())
          .read<int>('n');
}

Future<CycleFixture> fixture() async {
  final f = CycleFixture();
  addTearDown(f.db.close);
  await f.start();
  return f;
}

void main() {
  group('calendrier (US-019, RM-014, INV-020)', () {
    final cal = CycleCalendar([CycleCalendar.defaultSetting]);

    test('cycle du 9 au 8, y compris au changement d\'année', () {
      expect(
        cal.cycleOf(d('2026-12-09')),
        Cycle(d('2026-12-09'), d('2027-01-08')),
      );
      expect(
        cal.cycleOf(d('2027-01-08')),
        Cycle(d('2026-12-09'), d('2027-01-08')),
      );
      expect(
        cal.cycleOf(d('2027-01-09')),
        Cycle(d('2027-01-09'), d('2027-02-08')),
      );
      expect(
        cal.cycleOf(d('2028-02-29')),
        Cycle(d('2028-02-09'), d('2028-03-08')),
      );
      expect(
        cal.cycleOf(d('1999-05-01')),
        Cycle(d('1999-04-09'), d('1999-05-08')),
      );
    });

    test('propriété : cycles contigus et sans chevauchement, chaque jour '
        'dans exactement un cycle (plusieurs réglages)', () {
      final random = Random(20261206);
      for (var run = 0; run < 20; run++) {
        final settings = <CycleSetting>[CycleCalendar.defaultSetting];
        var c = CycleCalendar(settings);
        var from = d('2024-01-15');
        for (var k = 0; k < 3; k++) {
          from = c.next(c.cycleOf(from.addDays(random.nextInt(300)))).start;
          settings.add(
            CycleSetting(startDay: 1 + random.nextInt(28), effectiveFrom: from),
          );
          c = CycleCalendar(settings);
        }
        var cycle = c.cycleOf(d('2023-12-01'));
        for (var i = 0; i < 60; i++) {
          final next = c.next(cycle);
          expect(next.start, cycle.end.addDays(1), reason: 'run $run');
          expect(cycle.end >= cycle.start, isTrue);
          for (var day = cycle.start; day <= cycle.end; day = day.addDays(1)) {
            expect(c.cycleOf(day), cycle);
          }
          cycle = next;
        }
      }
    });

    test('changement du jour de début : cycle de transition puis nouveau '
        'rythme, sans rétroactivité', () {
      final c = CycleCalendar([
        CycleCalendar.defaultSetting,
        CycleSetting(startDay: 1, effectiveFrom: d('2027-01-09')),
      ]);
      expect(
        c.cycleOf(d('2027-01-05')),
        Cycle(d('2026-12-09'), d('2027-01-08')),
      );
      expect(
        c.cycleOf(d('2027-01-20')),
        Cycle(d('2027-01-09'), d('2027-01-31')),
      );
      expect(
        c.cycleOf(d('2027-02-15')),
        Cycle(d('2027-02-01'), d('2027-02-28')),
      );
    });
  });

  group('clôture (US-058, US-059, D-1, D-2)', () {
    test('AC-059-01 : 3500 + 4000 versés à Savings ; Help et Tithe '
        'inchangés ; trésorerie inchangée', () async {
      final f = await fixture();
      final cash = await f.wallet('Espèces');
      await f.income(cash, 40000, '2026-10-12');
      await f.expense(cash, 8500, '2026-10-20');
      f.now = noon('2026-11-10');
      final p = (await f.cycles.proposal(f.owner))!;
      expect(p.cycle, Cycle(d('2026-10-09'), d('2026-11-08')));
      expect(
        {for (final s in p.sweeps) s.envelopeId: s.amountMinor},
        {
          f.main[EnvelopeCode.personalUsage]: 3500,
          f.main[EnvelopeCode.personalHelp]: 4000,
        },
      );
      final balance = await f.wallets.balance(cash);
      final id = await f.cycles.close(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        cycleStart: p.cycle.start,
        sweeps: p.sweeps,
      );
      expect(await f.wallets.balance(cash), balance, reason: 'INV-021');
      final o = await f.budget.overview(f.owner);
      expect(o.inconsistentWallets, isEmpty);
      final totals = {
        for (final b in o.envelopes)
          if (b.envelope.isMain) b.envelope.code: b.total.minor.toInt(),
      };
      expect(totals, {
        EnvelopeCode.savings: 16000 + 7500,
        EnvelopeCode.personalUsage: 0,
        EnvelopeCode.personalHelp: 0,
        EnvelopeCode.help: 4000,
        EnvelopeCode.tithe: 4000,
      });
      final closure = (await f.cycles.closures(f.owner)).single;
      expect(closure.id, id);
      final pu = closure.lines.firstWhere(
        (l) => l.envelopeId == f.main[EnvelopeCode.personalUsage],
      );
      expect(pu.closing.toInt(), 3500);
      expect(pu.toSavings.toInt(), 3500);
      expect(pu.retained.toInt(), 0);
      // Le report compte au cycle suivant.
      final next = await f.cycles.report(f.owner);
      expect(next.cycle.start, d('2026-11-09'));
      expect(next.rows[f.main[EnvelopeCode.savings]]!.inflows.toInt(), 7500);
    });

    test('part conservée pour les besoins immédiats ; montant au-delà du '
        'reste refusé ; rejouée sans double report', () async {
      final f = await fixture();
      final cash = await f.wallet('Espèces');
      await f.income(cash, 10000, '2026-10-12');
      f.now = noon('2026-11-10');
      final usage = f.main[EnvelopeCode.personalUsage]!;
      await expectLater(
        f.cycles.close(
          ownerId: f.owner,
          idempotencyKey: f.key(),
          cycleStart: d('2026-10-09'),
          sweeps: [(walletId: cash.id, envelopeId: usage, amountMinor: 3001)],
        ),
        throwsA(
          isA<BudgetException>().having(
            (e) => e.code,
            'code',
            BudgetErrorCode.invalidClosure,
          ),
        ),
      );
      final k = f.key();
      Future<String> close() => f.cycles.close(
        ownerId: f.owner,
        idempotencyKey: k,
        cycleStart: d('2026-10-09'),
        sweeps: [(walletId: cash.id, envelopeId: usage, amountMinor: 2000)],
      );
      final first = await close();
      final movements = await f.count('budget_movements');
      expect(await close(), first, reason: 'INV-032');
      expect(await f.count('budget_movements'), movements);
      expect(await f.count('cycle_closures'), 1);
      final line = (await f.cycles.closures(f.owner)).single.lines
          .firstWhere((l) => l.envelopeId == usage);
      expect(line.toSavings.toInt(), 2000);
      expect(line.retained.toInt(), 1000);
      // Personal Help non versé : conservé entièrement.
      final help = (await f.cycles.closures(f.owner)).single.lines
          .firstWhere((l) => l.envelopeId == f.main[EnvelopeCode.personalHelp]);
      expect(help.toSavings.toInt(), 0);
      expect(help.retained.toInt(), 1000);
    });

    test('ordre imposé : cycle non terminé ou précédent non clôturé → '
        'refus', () async {
      final f = await fixture();
      final cash = await f.wallet('Espèces');
      await f.income(cash, 10000, '2026-10-12');
      f.now = noon('2026-11-05');
      expect(await f.cycles.closableCycle(f.owner), isNull);
      f.now = noon('2026-12-20');
      expect((await f.cycles.closableCycle(f.owner))!.start, d('2026-10-09'));
      await expectLater(
        f.cycles.close(
          ownerId: f.owner,
          idempotencyKey: f.key(),
          cycleStart: d('2026-11-09'),
          sweeps: const [],
        ),
        throwsA(
          isA<BudgetException>().having(
            (e) => e.code,
            'code',
            BudgetErrorCode.cycleNotClosable,
          ),
        ),
      );
      await f.cycles.close(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        cycleStart: d('2026-10-09'),
        sweeps: const [],
      );
      expect((await f.cycles.closableCycle(f.owner))!.start, d('2026-11-09'));
    });

    test(
      'déficit reporté tel quel, qualifié (AC-055-01), jamais compensé',
      () async {
        final f = await fixture();
        final cash = await f.wallet('Espèces');
        await f.income(cash, 10000, '2026-10-12');
        await f.expense(cash, 1500, '2026-10-15', envelope: EnvelopeCode.help);
        f.now = noon('2026-11-10');
        final p = (await f.cycles.proposal(f.owner))!;
        expect(p.deficits, [f.main[EnvelopeCode.help]]);
        await f.cycles.close(
          ownerId: f.owner,
          idempotencyKey: f.key(),
          cycleStart: p.cycle.start,
          sweeps: const [],
          overrunCauses: {f.main[EnvelopeCode.help]!: OverrunCause.urgency},
        );
        final line = (await f.cycles.closures(f.owner)).single.lines
            .firstWhere((l) => l.envelopeId == f.main[EnvelopeCode.help]);
        expect(line.closing.toInt(), -500);
        expect(line.overrunCause, OverrunCause.urgency);
        final next = await f.cycles.report(f.owner);
        expect(next.rows[f.main[EnvelopeCode.help]]!.opening.toInt(), -500);
      },
    );
  });

  group('opérations tardives (D-3)', () {
    test('saisie après clôture : bilan figé intact, comptée au cycle ouvert, '
        'bilan révisé à côté', () async {
      final f = await fixture();
      final cash = await f.wallet('Espèces');
      await f.income(cash, 10000, '2026-10-12');
      f.now = noon('2026-11-10');
      await f.cycles.close(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        cycleStart: d('2026-10-09'),
        sweeps: const [],
      );
      final frozen = (await f.cycles.closures(f.owner)).single;
      f.now = noon('2026-11-12');
      await f.expense(cash, 700, '2026-10-20');
      final again = (await f.cycles.closures(f.owner)).single;
      expect(
        [for (final l in again.lines) '${l.envelopeId}:${l.closing}'],
        [for (final l in frozen.lines) '${l.envelopeId}:${l.closing}'],
      );
      final usage = f.main[EnvelopeCode.personalUsage];
      final current = await f.cycles.report(f.owner);
      expect(current.late, hasLength(1));
      expect(current.rows[usage]!.outflows.toInt(), 700);
      final october = await f.cycles.report(
        f.owner,
        cycle: Cycle(d('2026-10-09'), d('2026-11-08')),
      );
      expect(october.closure, isNotNull);
      expect(october.revised![usage]!.closing.toInt(), 3000 - 700);
      expect(october.rows[usage]!.closing.toInt(), 3000);
    });
  });

  group('dérogations Savings (US-048, D-4, INV-030)', () {
    test('dépense sur Savings : justification exigée, rien n\'est écrit sans '
        'elle ; tracée avec elle', () async {
      final f = await fixture();
      final cash = await f.wallet('Espèces');
      await f.income(cash, 10000, '2026-10-12');
      final before = await f.wallets.balance(cash);
      await expectLater(
        f.expense(cash, 500, '2026-10-13', envelope: EnvelopeCode.savings),
        throwsA(
          isA<BudgetException>().having(
            (e) => e.code,
            'code',
            BudgetErrorCode.derogationRequired,
          ),
        ),
      );
      expect(await f.wallets.balance(cash), before, reason: 'INV-014');
      await f.expense(
        cash,
        500,
        '2026-10-13',
        envelope: EnvelopeCode.savings,
        reason: 'Réparation urgente du téléphone',
      );
      final list = await f.cycles.derogations(f.owner);
      expect(list.single.amountMinor, 500);
      expect(list.single.reason, 'Réparation urgente du téléphone');
    });

    test('mouvements internes à Savings sans dérogation ; sortie d\'une '
        'sous-enveloppe vers une autre enveloppe : dérogation', () async {
      final f = await fixture();
      final cash = await f.wallet('Espèces');
      final momo = await f.wallet('Mobile Money');
      await f.income(cash, 10000, '2026-10-12');
      final urgence = f.subs['Urgence']!;
      await f.budget.reallocate(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        walletId: cash.id,
        fromEnvelopeId: f.main[EnvelopeCode.savings],
        toEnvelopeId: urgence,
        amount: m(1000),
      );
      await f.wallets.transfer(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        sourceWalletId: cash.id,
        destinationWalletId: momo.id,
        amount: m(1000),
        occurredAt: noon('2026-10-13'),
        envelopeId: f.main[EnvelopeCode.savings],
      );
      expect(await f.count('derogations'), 0);
      await expectLater(
        f.budget.reallocate(
          ownerId: f.owner,
          idempotencyKey: f.key(),
          walletId: cash.id,
          fromEnvelopeId: urgence,
          toEnvelopeId: f.main[EnvelopeCode.personalUsage],
          amount: m(200),
        ),
        throwsA(isA<BudgetException>()),
      );
      await f.budget.reallocate(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        walletId: cash.id,
        fromEnvelopeId: urgence,
        toEnvelopeId: f.main[EnvelopeCode.personalUsage],
        amount: m(200),
        derogationReason: 'Besoin du mois',
      );
      expect(await f.count('derogations'), 1);
      // Une annulation qui retire de Savings n'est pas une dérogation.
      final tx = await f.income(cash, 1000, '2026-10-14');
      await f.ops.cancel(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        transactionId: tx,
      );
      expect(await f.count('derogations'), 1);
    });
  });

  group('jour de début et valeurs par défaut', () {
    test('changement appliqué au cycle suivant ; un seul en attente ; jour '
        'hors 1–28 refusé', () async {
      final f = await fixture();
      f.now = noon('2026-12-20');
      await expectLater(
        f.cycles.changeStartDay(
          ownerId: f.owner,
          idempotencyKey: f.key(),
          startDay: 29,
        ),
        throwsA(isA<BudgetException>()),
      );
      final from = await f.cycles.changeStartDay(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        startDay: 1,
      );
      expect(from, d('2027-01-09'));
      final cal = await f.cycles.calendar(f.owner);
      expect(
        cal.cycleOf(d('2026-12-20')),
        Cycle(d('2026-12-09'), d('2027-01-08')),
      );
      expect(
        cal.cycleOf(d('2027-02-03')),
        Cycle(d('2027-02-01'), d('2027-02-28')),
      );
      await expectLater(
        f.cycles.changeStartDay(
          ownerId: f.owner,
          idempotencyKey: f.key(),
          startDay: 5,
        ),
        throwsA(
          isA<BudgetException>().having(
            (e) => e.code,
            'code',
            BudgetErrorCode.cycleChangePending,
          ),
        ),
      );
    });

    test('règles de report de la méthode, créées une seule fois', () async {
      final f = await fixture();
      await f.wallets.bootstrap();
      final rows = await f.db
          .customSelect(
            'SELECT e.code, c.rule FROM envelope_carry_rules c '
            'JOIN envelopes e ON e.id = c.envelope_id ORDER BY e.sort_order',
          )
          .get();
      expect(
        {for (final r in rows) r.read<String>('code'): r.read<String>('rule')},
        {
          'SAVINGS': 'ACCUMULATE',
          'PERSONAL_USAGE': 'TO_SAVINGS',
          'PERSONAL_HELP': 'TO_SAVINGS',
          'HELP': 'ACCUMULATE',
          'TITHE': 'UNTIL_PAID',
        },
      );
      expect(await f.count('cycle_settings'), 1);
    });

    test(
      'rappel de dîme tant qu\'elle n\'est pas versée dans le cycle',
      () async {
        final f = await fixture();
        final cash = await f.wallet('Espèces');
        await f.income(cash, 10000, '2026-10-12');
        expect((await f.cycles.report(f.owner)).titheReminder, isTrue);
        await f.expense(cash, 1000, '2026-10-12', envelope: EnvelopeCode.tithe);
        expect((await f.cycles.report(f.owner)).titheReminder, isFalse);
      },
    );
  });

  group('migration v6 → v7 avec données (fictives)', () {
    test('registre et positions intacts ; réglage et règles de report créés '
        'au démarrage ; clôture possible ensuite', () async {
      final dir = Directory.systemTemp.createTempSync('fa_cycle_v7_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/app.sqlite');
      final f = CycleFixture(AppDatabase(NativeDatabase(file)));
      await f.start();
      final cash = await f.wallet('Espèces');
      await f.income(cash, 10000, '2026-10-12');
      await f.expense(cash, 1000, '2026-10-15');
      final before = (await f.budget.overview(f.owner)).envelopes
          .map((b) => '${b.envelope.code.code}=${b.total.minor}')
          .toList();
      final movements = await f.count('budget_movements');
      // Retour à une base v6 (tables du cycle retirées), puis migration
      // réelle à la réouverture.
      await downgradeSchema(f.db, 6);
      await f.db.close();

      final g = CycleFixture(AppDatabase(NativeDatabase(file)));
      addTearDown(g.db.close);
      g._seq = 100000;
      g.now = noon('2026-11-10');
      await g.start();
      expect(await g.count('budget_movements'), movements);
      expect(
        (await g.budget.overview(g.owner)).envelopes
            .map((b) => '${b.envelope.code.code}=${b.total.minor}')
            .toList(),
        before,
      );
      expect(await g.count('cycle_settings'), 1);
      expect(await g.count('envelope_carry_rules'), 5);
      final p = await g.cycles.proposal(g.owner);
      expect(p!.cycle, Cycle(d('2026-10-09'), d('2026-11-08')));
      await g.cycles.close(
        ownerId: g.owner,
        idempotencyKey: g.key(),
        cycleStart: p.cycle.start,
        sweeps: p.sweeps,
      );
      expect(await g.count('cycle_closures'), 1);
    });
  });
}
