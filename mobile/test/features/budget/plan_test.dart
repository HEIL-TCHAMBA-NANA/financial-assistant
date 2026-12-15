import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/features/accounting/infrastructure/sqlite_accounting_ledger.dart';
import 'package:financial_assistant/features/budget/application/plan_service.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/budget/domain/plan.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_cycle_store.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_plan_store.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

import 'cycle_test.dart' show CycleFixture, d, m, noon;

/// Plans, plafonds, suivi et alertes (V0.3 lot 1, ADR-089). Données
/// fictives, horloge contrôlée : cycle du 9 octobre au 8 novembre 2026.
void main() {
  late CycleFixture f;
  late PlanService plans;
  late Wallet cash;
  late Map<String, String> categories;
  late String usage;
  late String help;

  setUp(() async {
    f = CycleFixture();
    await f.start();
    plans = PlanService(
      plans: SqlitePlanStore(f.db),
      cycles: SqliteCycleStore(f.db),
      budget: f.store,
      ledger: SqliteAccountingLedger(f.db),
      unitOfWork: DriftUnitOfWork(f.db),
      clock: () => f.now,
    );
    await f.ops.ensureDefaultCategories(f.owner);
    categories = {
      for (final c in await f.ops.categories(f.owner)) c.label: c.id,
    };
    usage = f.main[EnvelopeCode.personalUsage]!;
    help = f.main[EnvelopeCode.help]!;
    cash = await f.wallet('Caisse');
    await f.income(cash, 100000, '2026-10-10');
  });
  tearDown(() => f.db.close());

  Future<String> spend(
    int v, {
    String on = '2026-10-12',
    String? category,
    EnvelopeCode envelope = EnvelopeCode.personalUsage,
    String? key,
  }) => f.ops.recordExpense(
    ownerId: f.owner,
    idempotencyKey: key ?? f.key(),
    walletId: cash.id,
    amount: m(v),
    occurredAt: noon(on),
    envelopeId: f.main[envelope],
    categoryId: category == null ? null : categories[category],
    confirmNegativeBalance: true,
  );

  Future<String> save(
    List<PlanLine> lines, {
    int version = 0,
    String start = '2026-10-09',
    String? key,
  }) => plans.savePlan(
    ownerId: f.owner,
    idempotencyKey: key ?? f.key(),
    cycleStart: d(start),
    expectedVersion: version,
    lines: lines,
  );

  PlanLine line(int planned, {String? category, int? cap, String? envelope}) =>
      PlanLine(
        envelopeId: envelope ?? usage,
        categoryId: category == null ? null : categories[category],
        plannedMinor: planned,
        capMinor: cap,
      );

  Matcher refused(BudgetErrorCode code) =>
      throwsA(isA<BudgetException>().having((e) => e.code, 'code', code));

  Future<Map<String, Object?>> registers() async => {
    for (final t in [
      'transactions',
      'postings',
      'budget_movements',
      'budget_lines',
    ])
      t: [
        for (final r in await f.db.customSelect('SELECT * FROM $t').get())
          r.data,
      ],
  };

  test('AC-053-01 : un plan ne modifie aucun registre', () async {
    final before = await registers();
    await save([line(20000, cap: 25000), line(5000, category: 'Transport')]);
    expect(await registers(), before);
    final r = await plans.report(f.owner);
    expect(r.cycle.start, d('2026-10-09'));
    expect(r.of(usage)!.plannedMinor, 20000);
    expect(r.of(usage, categories['Transport'])!.plannedMinor, 5000);
    expect(r.of(usage)!.consumed, BigInt.zero);
  });

  test('consommé : dépenses et frais de transfert, nets des remboursements et '
      'annulations ; ni revenu, ni réaffectation, ni principal', () async {
    final bank = await f.wallet('Banque');
    await save([line(20000), line(8000, category: 'Transport')]);
    final bus = await spend(6000, category: 'Transport');
    await spend(1000);
    final wrong = await spend(3000, category: 'Transport');
    await f.ops.cancel(
      ownerId: f.owner,
      idempotencyKey: f.key(),
      transactionId: wrong,
    );
    await f.ops.recordRefund(
      ownerId: f.owner,
      idempotencyKey: f.key(),
      expenseTransactionId: bus,
      walletId: cash.id,
      amount: m(500),
      occurredAt: noon('2026-10-13'),
    );
    await f.wallets.transfer(
      ownerId: f.owner,
      idempotencyKey: f.key(),
      sourceWalletId: cash.id,
      destinationWalletId: bank.id,
      amount: m(10000),
      fee: m(250),
      occurredAt: noon('2026-10-13'),
    );
    await f.budget.reallocate(
      ownerId: f.owner,
      idempotencyKey: f.key(),
      walletId: cash.id,
      fromEnvelopeId: usage,
      toEnvelopeId: help,
      amount: m(700),
    );
    final r = await plans.report(f.owner);
    expect(r.of(usage, categories['Transport'])!.consumed, BigInt.from(5500));
    expect(r.of(usage)!.consumed, BigInt.from(6750));
    expect(r.of(usage)!.remaining, BigInt.from(13250));
    expect(r.of(help), isNull);
  });

  test('alertes à 80 % puis 100 %, bornes exactes ; AC-109-01 : la dépense '
      'reste enregistrable au-delà', () async {
    await save([line(10000, cap: 10000)]);
    Future<AlertLevel> level() async =>
        (await plans.report(f.owner)).of(usage)!.level;
    await spend(7999);
    expect(await level(), AlertLevel.none);
    await spend(1);
    expect(await level(), AlertLevel.warning);
    await spend(1999);
    expect(await level(), AlertLevel.warning);
    await spend(1);
    expect(await level(), AlertLevel.limit);
    await spend(50000);
    final r = await plans.report(f.owner);
    expect(r.of(usage)!.consumed, BigInt.from(60000));
    expect(r.alerts, hasLength(1));
  });

  test('seuils réglables ; valeurs incohérentes refusées', () async {
    Future<void> change(int warning, int limit) => plans.changeThresholds(
      ownerId: f.owner,
      idempotencyKey: f.key(),
      thresholds: AlertThresholds(warning: warning, limit: limit),
    );
    await save([line(10000, cap: 10000)]);
    await spend(5000);
    expect((await plans.report(f.owner)).alerts, isEmpty);
    await change(50, 90);
    expect(
      (await plans.report(f.owner)).alerts.single.level,
      AlertLevel.warning,
    );
    for (final (w, l) in [(0, 100), (90, 90), (95, 90), (80, 101)]) {
      await expectLater(
        change(w, l),
        refused(BudgetErrorCode.invalidThresholds),
      );
    }
    await change(80, 100);
    expect((await plans.report(f.owner)).alerts, isEmpty);
  });

  test('plan invalide refusé, rien n\'est écrit', () async {
    final t = line(5000, category: 'Transport');
    for (final (lines, code) in [
      ([t], BudgetErrorCode.invalidPlan),
      ([line(4999), t], BudgetErrorCode.planBreakdownExceeds),
      ([line(1), line(2)], BudgetErrorCode.invalidPlan),
      ([line(-1)], BudgetErrorCode.invalidPlan),
      ([line(1, cap: 0)], BudgetErrorCode.invalidPlan),
      (
        [line(1, envelope: '99999999-9999-4999-8999-999999999999')],
        BudgetErrorCode.envelopeNotFound,
      ),
      // Catégorie de revenu.
      ([line(9), line(1, category: 'Salaire')], BudgetErrorCode.invalidPlan),
    ]) {
      await expectLater(save(lines), refused(code));
    }
    expect((await plans.report(f.owner)).plan, isNull);
  });

  test('versions : historique gardé, conflit détecté, rejeu sans doublon ; '
      'seuls le cycle en cours et le suivant sont planifiables', () async {
    final id = await save([line(100)], key: 'plan-key-0001');
    expect(await save([line(100)], key: 'plan-key-0001'), id);
    await expectLater(save([line(1)]), refused(BudgetErrorCode.planChanged));
    await save([line(200)], version: 1);
    final rows = await f.db
        .customSelect('SELECT version FROM cycle_plans ORDER BY version')
        .get();
    expect(rows.map((r) => r.data.values.single), [1, 2]);
    expect((await plans.report(f.owner)).of(usage)!.plannedMinor, 200);

    for (final start in ['2026-09-09', '2026-12-09', '2026-10-10']) {
      await expectLater(
        save([line(1)], start: start),
        refused(BudgetErrorCode.planCycleNotOpen),
      );
    }
    final next = await plans.report(f.owner, next: true);
    expect(next.cycle.start, d('2026-11-09'));
    expect(next.plan, isNull);
    expect(next.previousPlan!.lines.single.plannedMinor, 200);
    await save([line(300)], start: '2026-11-09');
    expect(
      (await plans.report(f.owner, next: true)).of(usage)!.plannedMinor,
      300,
    );
    expect((await plans.report(f.owner)).of(usage)!.plannedMinor, 200);
  });

  test('plan figé en base : ni modification, ni suppression', () async {
    await save([line(100)]);
    for (final sql in [
      'UPDATE cycle_plans SET version = 9',
      'DELETE FROM cycle_plans',
      'UPDATE cycle_plan_lines SET planned_minor = 1',
      'DELETE FROM cycle_plan_lines',
    ]) {
      await expectLater(
        f.db.customStatement(sql),
        throwsA(predicate((e) => '$e'.contains('PLAN_IMMUTABLE'))),
      );
    }
  });

  test('chaque cycle a son propre consommé', () async {
    await spend(1000, on: '2026-10-12');
    f.now = noon('2026-11-10');
    await spend(400, on: '2026-11-10');
    expect((await plans.report(f.owner)).of(usage)!.consumed, BigInt.from(400));
  });

  test('catégorie archivée : sa ligne reste, aucune nouvelle ligne', () async {
    final t = line(50, category: 'Transport');
    await save([line(100), t]);
    for (final label in ['Transport', 'Loisirs']) {
      await f.ops.archiveCategory(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        categoryId: categories[label]!,
      );
    }
    await save([line(200), t], version: 1);
    await expectLater(
      save([line(200), t, line(1, category: 'Loisirs')], version: 2),
      refused(BudgetErrorCode.invalidPlan),
    );
  });

  test('catégories essentielles : liste initiale, puis modifiable ; refusé '
      'pour un revenu', () async {
    Future<Set<String>> essentials() async => {
      for (final c in await f.ops.categories(f.owner))
        if (c.essential) c.label,
    };
    expect(await essentials(), {
      'Alimentation',
      'Transport',
      'Logement',
      'Santé',
      'Études',
    });
    Future<void> mark(String label, bool essential) =>
        f.ops.setCategoryEssential(
          ownerId: f.owner,
          idempotencyKey: f.key(),
          categoryId: categories[label]!,
          essential: essential,
        );
    await mark('Transport', false);
    await mark('Hygiène', true);
    expect(await essentials(), {
      'Alimentation',
      'Logement',
      'Santé',
      'Études',
      'Hygiène',
    });
    await expectLater(mark('Salaire', true), throwsA(anything));
  });
}
