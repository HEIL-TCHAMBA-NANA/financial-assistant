import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/features/accounting/infrastructure/sqlite_accounting_ledger.dart';
import 'package:financial_assistant/features/budget/application/goal_service.dart';
import 'package:financial_assistant/features/budget/application/income_service.dart';
import 'package:financial_assistant/features/budget/application/plan_service.dart';
import 'package:financial_assistant/features/budget/application/statistics_service.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/budget/domain/goal.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_cycle_store.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_goal_store.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_income_store.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_plan_store.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_statistics_store.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

import 'cycle_test.dart' show CycleFixture, d, m, noon;

/// Objectifs et fonds d'urgence (V0.4 lot 3, ADR-095). Données fictives.
/// Cycle : 9 octobre au 8 novembre 2026. Revenu de 100 000 : Savings 40 000,
/// Personal Usage 30 000, autres 10 000.
void main() {
  late CycleFixture f;
  late GoalService service;
  late IncomeService incomes;
  late Wallet cash;

  setUp(() async {
    f = CycleFixture();
    await f.start();
    f.now = noon('2026-10-20');
    DateTime clock() => f.now;
    incomes = IncomeService(
      incomes: SqliteIncomeStore(f.db),
      plans: PlanService(
        plans: SqlitePlanStore(f.db),
        cycles: SqliteCycleStore(f.db),
        budget: f.store,
        ledger: SqliteAccountingLedger(f.db),
        unitOfWork: DriftUnitOfWork(f.db),
        clock: clock,
      ),
      cycles: SqliteCycleStore(f.db),
      budget: f.store,
      ledger: SqliteAccountingLedger(f.db),
      unitOfWork: DriftUnitOfWork(f.db),
      clock: clock,
    );
    service = GoalService(
      goals: SqliteGoalStore(f.db),
      budget: f.store,
      envelopes: f.budget,
      stats: StatisticsService(
        stats: SqliteStatisticsStore(f.db),
        cycles: SqliteCycleStore(f.db),
        plans: SqlitePlanStore(f.db),
        clock: clock,
      ),
      incomes: incomes,
      ledger: SqliteAccountingLedger(f.db),
      unitOfWork: DriftUnitOfWork(f.db),
      clock: clock,
    );
    cash = await f.wallet('Caisse');
    await f.income(cash, 100000, '2026-10-10');
  });
  tearDown(() => f.db.close());

  BigInt n(int v) => BigInt.from(v);

  Future<String> create({
    GoalKind kind = GoalKind.goal,
    String label = 'Ordinateur fictif',
    int? target = 90000,
    int? months,
    int? monthly,
    String? due,
    GoalPriority priority = GoalPriority.normal,
    String? envelope,
    String? key,
  }) => service.create(
    ownerId: f.owner,
    idempotencyKey: key ?? f.key(),
    kind: kind,
    settings: GoalSettings(
      label: label,
      targetMinor: target,
      months: months,
      monthlyMinor: monthly,
      dueOn: due == null ? null : d(due),
      priority: priority,
    ),
    envelopeId: envelope,
  );
  Future<String> emergency({int months = 3, int? monthly}) => create(
    kind: GoalKind.emergency,
    label: 'Urgence',
    target: null,
    months: months,
    monthly: monthly,
    envelope: f.subs['Urgence'],
  );
  Future<void> update(String id, GoalSettings s) => service.update(
    ownerId: f.owner,
    idempotencyKey: f.key(),
    goalId: id,
    settings: s,
  );
  Future<void> reserve(String id, int v, {EnvelopeCode? from, String? key}) =>
      service.reserve(
        ownerId: f.owner,
        idempotencyKey: key ?? f.key(),
        goalId: id,
        walletId: cash.id,
        fromEnvelopeId: f.main[from ?? EnvelopeCode.savings],
        amount: m(v),
      );
  Future<void> status(String id, GoalStatus s) => service.setStatus(
    ownerId: f.owner,
    idempotencyKey: f.key(),
    goalId: id,
    status: s,
  );
  Future<GoalView> get(String id) async =>
      (await service.report(f.owner)).goals.firstWhere((g) => g.goal.id == id);
  Matcher refused(BudgetErrorCode code) =>
      throwsA(isA<BudgetException>().having((e) => e.code, 'code', code));

  test('AC-061, AC-062, AC-065 : 45 000 sur 90 000 = 50 % ; sans cible, '
      'indéterminé', () async {
    final id = await create();
    await reserve(id, 40000);
    await reserve(id, 5000, from: EnvelopeCode.personalUsage);
    final g = await get(id);
    expect(g.reserved, n(45000));
    expect(g.progress!.permille, n(500));
    expect(g.remaining, n(45000));
    final unknown = await get(await create(label: 'Projet', target: null));
    expect(unknown.target, isNull);
    expect(unknown.progress, isNull);
    expect(unknown.remaining, isNull);
    expect(unknown.reached, isFalse);
  });

  test('AC-064-01 : réserver ne crée pas d\'argent ni de double '
      'réservation', () async {
    final id = await create();
    final other = await create(label: 'Voyage fictif');
    final before = await f.budget.overview(f.owner);
    const key = 'goal-reserve-replay';
    await reserve(id, 30000, key: key);
    await reserve(id, 30000, key: key);
    final after = await f.budget.overview(f.owner);
    expect(after.treasury, before.treasury);
    expect(after.savingsTotal, before.savingsTotal);
    expect(after.inconsistentWallets, isEmpty);
    expect((await get(id)).reserved, n(30000));
    // Il ne reste que 10 000 dans Savings.
    await expectLater(
      reserve(other, 10001),
      refused(BudgetErrorCode.sourceInsufficient),
    );
    await reserve(other, 10000);
    expect((await service.report(f.owner)).reserved, n(40000));
  });

  test('AC-067-01 : modifier, suspendre et reprendre gardent '
      'l\'historique', () async {
    final id = await create(due: '2026-12-01');
    await reserve(id, 10000);
    await update(
      id,
      const GoalSettings(
        label: 'Ordinateur révisé',
        targetMinor: 80000,
        priority: GoalPriority.high,
      ),
    );
    await status(id, GoalStatus.suspended);
    await status(id, GoalStatus.active);
    final g = await get(id);
    expect(g.label, 'Ordinateur révisé');
    expect(
      [
        for (final v in g.goal.versions)
          (v.version, v.status, v.settings.targetMinor, v.reserved),
      ],
      [
        (1, GoalStatus.active, 90000, n(0)),
        (2, GoalStatus.active, 80000, n(10000)),
        (3, GoalStatus.suspended, 80000, n(10000)),
        (4, GoalStatus.active, 80000, n(10000)),
      ],
    );
    expect(g.goal.versions.first.settings.label, 'Ordinateur fictif');
    expect(g.goal.versions.first.settings.dueOn, d('2026-12-01'));
    for (final sql in [
      'DELETE FROM goal_versions',
      "UPDATE goal_versions SET status = 'CLOSED'",
      'DELETE FROM goals',
      "UPDATE goals SET kind = 'EMERGENCY'",
    ]) {
      await expectLater(
        f.db.customStatement(sql),
        throwsA(predicate((e) => '$e'.contains('GOAL_IMMUTABLE'))),
        reason: sql,
      );
    }
  });

  test('AC-068-01 : clôturer ne crée ni dépense ni mouvement ; la '
      'sous-enveloppe resservira', () async {
    final id = await create(target: 20000);
    await reserve(id, 20000);
    expect((await get(id)).reached, isTrue);
    final transactions = await f.count('transactions');
    final movements = await f.count('budget_movements');
    await status(id, GoalStatus.closed);
    expect(await f.count('transactions'), transactions);
    expect(await f.count('budget_movements'), movements);
    final envelope = (await get(id)).goal.envelopeId;
    final next = await create(
      label: 'Suite fictive',
      target: 50000,
      envelope: envelope,
    );
    await reserve(next, 1000);
    expect((await get(next)).reserved, n(21000));
    final closed = await get(id);
    expect(closed.reserved, n(20000), reason: 'figé à la clôture');
    expect(closed.label, 'Ordinateur fictif');
    expect((await service.report(f.owner)).reserved, n(21000));
    for (final action in [
      () => status(id, GoalStatus.active),
      () => reserve(id, 1),
      () => update(id, const GoalSettings(label: 'x')),
    ]) {
      await expectLater(action(), refused(BudgetErrorCode.goalClosed));
    }
  });

  test('échéance : contribution par cycle, retard, suspension', () async {
    final id = await create(target: 100000, due: '2026-12-25');
    var g = await get(id);
    // Cycles d'octobre, novembre et décembre.
    expect(g.cyclesLeft, 3);
    expect(g.perCycle, n(33334));
    await reserve(id, 10000);
    g = await get(id);
    expect(g.perCycle, n(30000));
    f.now = noon('2026-12-26');
    g = await get(id);
    expect(g.late, isTrue);
    expect(g.perCycle, isNull);
    // Modifier autre chose ne force pas à changer une échéance passée.
    await update(
      id,
      GoalSettings(
        label: 'Ordinateur fictif',
        targetMinor: 100001,
        dueOn: d('2026-12-25'),
      ),
    );
    await status(id, GoalStatus.suspended);
    expect((await get(id)).late, isFalse);
  });

  test('fonds d\'urgence : inconnu, puis moyenne des cycles terminés, ou '
      'montant choisi', () async {
    final id = await emergency();
    expect((await get(id)).target, isNull);
    expect((await get(id)).progress, isNull);
    await f.ops.ensureDefaultCategories(f.owner);
    final essential = (await f.ops.categories(f.owner))
        .firstWhere((c) => c.essential)
        .id;
    Future<void> spend(int v, String on) => f.ops.recordExpense(
      ownerId: f.owner,
      idempotencyKey: f.key(),
      walletId: cash.id,
      amount: m(v),
      occurredAt: noon(on),
      categoryId: essential,
      confirmNegativeBalance: true,
    );
    await spend(500, '2026-07-20');
    await spend(10000, '2026-08-20');
    await spend(20001, '2026-09-20');
    await spend(7777, '2026-10-19');
    final g = await get(id);
    // Juillet écarté (premier cycle), octobre en cours : (10 000 + 20 001) / 2
    // arrondi au franc supérieur, × 3 mois.
    expect(g.needs!.cycles, 2);
    expect(g.needs!.minor, n(15001));
    expect(g.target, n(45003));
    await update(
      id,
      const GoalSettings(label: 'Urgence', months: 6, monthlyMinor: 12000),
    );
    final chosen = await get(id);
    expect(chosen.target, n(72000));
    expect(chosen.needs!.cycles, 0);
    await expectLater(
      emergency(),
      refused(BudgetErrorCode.emergencyGoalExists),
    );
  });

  test('saisies et sous-enveloppes refusées ; rien d\'enregistré', () async {
    final id = await create();
    final envelope = (await get(id)).goal.envelopeId;
    final goals = await f.count('goals');
    final envelopes = await f.count('envelopes');
    for (final (action, code) in [
      (() => create(label: ' '), BudgetErrorCode.invalidLabel),
      (() => create(target: 0), BudgetErrorCode.invalidAmount),
      (() => create(months: 3), BudgetErrorCode.invalidGoal),
      (() => emergency(months: 0), BudgetErrorCode.invalidGoal),
      (() => emergency(months: 25), BudgetErrorCode.invalidGoal),
      (() => create(due: '2026-10-19'), BudgetErrorCode.invalidGoalDate),
      (() => create(envelope: envelope), BudgetErrorCode.goalEnvelopeTaken),
      (
        () => create(envelope: f.main[EnvelopeCode.help]),
        BudgetErrorCode.envelopeNotFound,
      ),
    ]) {
      await expectLater(action(), refused(code));
    }
    expect(await f.count('goals'), goals);
    expect(await f.count('envelopes'), envelopes);
    // Sous-enveloppe d'un objectif en cours : pas d'archivage.
    Future<void> archive() => f.budget.archiveSubEnvelope(
      ownerId: f.owner,
      idempotencyKey: f.key(),
      envelopeId: envelope,
    );
    await expectLater(archive(), refused(BudgetErrorCode.goalOpen));
    await expectLater(
      f.db.customStatement(
        'UPDATE envelopes SET archived_at = 1 WHERE id = ?',
        [envelope],
      ),
      throwsA(predicate((e) => '$e'.contains('GOAL_OPEN'))),
    );
    await status(id, GoalStatus.closed);
    await archive();
    expect((await get(id)).label, 'Ordinateur fictif');
  });

  test('ordre : fonds d\'urgence, priorité, échéance', () async {
    await create(label: 'C', due: '2027-01-01');
    await create(label: 'B', due: '2026-12-01');
    await create(label: 'D');
    await create(label: 'A', priority: GoalPriority.high);
    await create(label: 'E', priority: GoalPriority.low, due: '2026-11-01');
    await emergency();
    expect((await service.report(f.owner)).goals.map((g) => g.label), [
      'Urgence',
      'A',
      'B',
      'C',
      'D',
      'E',
    ]);
  });
}
