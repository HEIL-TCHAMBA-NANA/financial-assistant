import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import 'package:financial_assistant/app/export_screen.dart';
import 'package:financial_assistant/app/export_service.dart';
import 'package:financial_assistant/core/backup/backup_providers.dart';
import 'package:financial_assistant/features/audit/infrastructure/sqlite_audit_store.dart';
import 'package:financial_assistant/features/audit/presentation/audit_screen.dart';
import 'package:financial_assistant/features/transactions/presentation/labels.dart';
import 'package:financial_assistant/core/ui/home_header.dart';
import 'package:financial_assistant/core/ui/navigation.dart';
import 'package:financial_assistant/core/ui/preferences.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/app/app.dart';
import 'package:financial_assistant/app/coach_facts.dart';
import 'package:financial_assistant/app/habit_facts.dart';
import 'package:financial_assistant/app/home_content.dart';
import 'package:financial_assistant/app/purchase_context.dart';
import 'package:financial_assistant/app/schedule_sources.dart';
import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/database/database_provider.dart';
import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/features/budget/application/adjustment_service.dart';
import 'package:financial_assistant/features/budget/application/autonomy_service.dart';
import 'package:financial_assistant/features/budget/application/budget_service.dart';
import 'package:financial_assistant/features/budget/application/cycle_service.dart';
import 'package:financial_assistant/features/budget/application/goal_service.dart';
import 'package:financial_assistant/features/budget/application/income_service.dart';
import 'package:financial_assistant/features/budget/application/plan_service.dart';
import 'package:financial_assistant/features/budget/application/statistics_service.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_budget_store.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_cycle_store.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_goal_store.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_income_store.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_plan_store.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_statistics_store.dart';
import 'package:financial_assistant/features/budget/presentation/budget_providers.dart';
import 'package:financial_assistant/features/accounting/infrastructure/sqlite_accounting_ledger.dart';
import 'package:financial_assistant/features/coach/application/alert_service.dart';
import 'package:financial_assistant/features/coach/application/habit_service.dart';
import 'package:financial_assistant/features/coach/infrastructure/sqlite_coach_store.dart';
import 'package:financial_assistant/features/coach/infrastructure/sqlite_habit_store.dart';
import 'package:financial_assistant/features/coach/presentation/coach_providers.dart';
import 'package:financial_assistant/features/obligations/application/obligation_service.dart';
import 'package:financial_assistant/features/obligations/infrastructure/sqlite_obligation_store.dart';
import 'package:financial_assistant/features/obligations/presentation/obligation_providers.dart';
import 'package:financial_assistant/features/planning/application/recurrence_service.dart';
import 'package:financial_assistant/features/planning/application/recurring_incomes.dart';
import 'package:financial_assistant/features/planning/application/schedule_service.dart';
import 'package:financial_assistant/features/planning/infrastructure/sqlite_recurrence_store.dart';
import 'package:financial_assistant/features/planning/presentation/planning_providers.dart';
import 'package:financial_assistant/features/profile/application/profile_service.dart';
import 'package:financial_assistant/features/profile/infrastructure/sqlite_profile_repository.dart';
import 'package:financial_assistant/features/profile/presentation/profile_screen.dart';
import 'package:financial_assistant/features/purchases/application/purchase_service.dart';
import 'package:financial_assistant/features/purchases/infrastructure/sqlite_purchase_store.dart';
import 'package:financial_assistant/features/purchases/presentation/purchase_providers.dart';
import 'package:financial_assistant/features/transactions/application/operations_service.dart';
import 'package:financial_assistant/features/transactions/infrastructure/sqlite_operations_repository.dart';
import 'package:financial_assistant/features/transactions/presentation/operations_providers.dart';
import 'package:financial_assistant/features/wallets/application/wallet_service.dart';
import 'package:financial_assistant/features/wallets/infrastructure/sqlite_wallet_repository.dart';
import 'package:financial_assistant/features/wallets/presentation/wallet_providers.dart';

/// Application complète sur une base en mémoire (données fictives).
final class WalletUiHarness {
  /// [clock] : horloge du budget et du cycle (défaut : horloge réelle).
  /// [db] : base fournie (défaut : en mémoire). [operationsClock] : date de
  /// saisie des opérations (défaut : horloge réelle).
  WalletUiHarness({
    DateTime Function()? clock,
    DateTime Function()? operationsClock,
    AppDatabase? db,
  }) : db = db ?? AppDatabase.inMemory() {
    final db = this.db;
    service = WalletService(
      ledger: SqliteAccountingLedger(db),
      budget: SqliteBudgetStore(db, clock: clock),
      repository: SqliteWalletRepository(db),
      unitOfWork: DriftUnitOfWork(db),
      clock: clock,
    );
    operations = OperationsService(
      ledger: SqliteAccountingLedger(db),
      budget: SqliteBudgetStore(db, clock: clock),
      wallets: service,
      repository: SqliteOperationsRepository(db),
      unitOfWork: DriftUnitOfWork(db),
      clock: operationsClock,
    );
    budget = BudgetService(
      repository: SqliteBudgetStore(db, clock: clock),
      ledger: SqliteAccountingLedger(db),
      wallets: service,
      unitOfWork: DriftUnitOfWork(db),
      clock: clock,
    );
    adjustments = AdjustmentService(
      repo: SqliteBudgetStore(db, clock: clock),
      ledger: SqliteAccountingLedger(db),
      wallets: service,
      unitOfWork: DriftUnitOfWork(db),
      clock: clock,
    );
    plans = PlanService(
      plans: SqlitePlanStore(db),
      cycles: SqliteCycleStore(db),
      budget: SqliteBudgetStore(db, clock: clock),
      ledger: SqliteAccountingLedger(db),
      unitOfWork: DriftUnitOfWork(db),
      clock: clock,
    );
    incomes = IncomeService(
      incomes: SqliteIncomeStore(db),
      recurring: RecurringIncomes(SqliteRecurrenceStore(db)),
      plans: plans,
      cycles: SqliteCycleStore(db),
      budget: SqliteBudgetStore(db, clock: clock),
      ledger: SqliteAccountingLedger(db),
      unitOfWork: DriftUnitOfWork(db),
      clock: clock,
    );
    statistics = StatisticsService(
      stats: SqliteStatisticsStore(db),
      cycles: SqliteCycleStore(db),
      plans: SqlitePlanStore(db),
      clock: clock,
    );
    goals = GoalService(
      goals: SqliteGoalStore(db),
      budget: SqliteBudgetStore(db, clock: clock),
      envelopes: budget,
      stats: statistics,
      incomes: incomes,
      ledger: SqliteAccountingLedger(db),
      unitOfWork: DriftUnitOfWork(db),
      clock: clock,
    );
    obligations = ObligationService(
      repository: SqliteObligationStore(db),
      receipts: SqliteBudgetStore(db, clock: clock),
      ledger: SqliteAccountingLedger(db),
      budget: SqliteBudgetStore(db, clock: clock),
      wallets: service,
      unitOfWork: DriftUnitOfWork(db),
      clock: clock,
    );
    autonomy = AutonomyService(
      budget: budget,
      goals: goals,
      incomes: incomes,
      obligations: obligations,
    );
    recurrences = RecurrenceService(
      repository: SqliteRecurrenceStore(db),
      receipts: SqliteBudgetStore(db, clock: clock),
      ledger: SqliteAccountingLedger(db),
      budget: SqliteBudgetStore(db, clock: clock),
      wallets: service,
      operations: operations,
      incomeSources: incomes,
      unitOfWork: DriftUnitOfWork(db),
      clock: clock,
    );
    schedule = ScheduleService([
      RecurrenceSchedule(recurrences),
      ExpectedIncomeSchedule(incomes),
      ObligationSchedule(obligations),
    ], clock: clock);
    cycles = CycleService(
      cycles: SqliteCycleStore(db),
      budget: SqliteBudgetStore(db, clock: clock),
      ledger: SqliteAccountingLedger(db),
      unitOfWork: DriftUnitOfWork(db),
      clock: clock,
    );
    purchases = PurchaseService(
      repo: SqlitePurchaseStore(db),
      context: AppPurchaseContext(budget: budget, plans: plans),
      receipts: SqliteBudgetStore(db, clock: clock),
      ledger: SqliteAccountingLedger(db),
      unitOfWork: DriftUnitOfWork(db),
      clock: clock,
    );
    final habitStore = SqliteHabitStore(db);
    habits = HabitService(
      facts: AppHabitFacts(
        store: habitStore,
        cycles: cycles,
        plans: plans,
        goals: goals,
        statistics: statistics,
        purchases: purchases,
      ),
      repo: habitStore,
      clock: clock,
    );
    alerts = AlertService(
      facts: AppCoachFacts(
        db: db,
        budget: budget,
        cycles: cycles,
        plans: plans,
        goals: goals,
        schedule: schedule,
        operations: operations,
        purchases: purchases,
        habits: habits,
        clock: clock,
      ),
      repo: SqliteCoachStore(db),
      clock: clock,
    );
  }

  final AppDatabase db;
  late final AlertService alerts;
  late final HabitService habits;
  late final PurchaseService purchases;
  late final WalletService service;
  late final OperationsService operations;
  late final BudgetService budget;
  late final CycleService cycles;
  late final ObligationService obligations;
  late final RecurrenceService recurrences;
  late final ScheduleService schedule;
  late final PlanService plans;
  late final IncomeService incomes;
  late final StatisticsService statistics;
  late final GoalService goals;
  late final AutonomyService autonomy;
  late final AdjustmentService adjustments;

  /// Application complète, ou un seul écran ([home]) avec les mêmes
  /// dépendances.
  Widget app({Widget? home, List<Override> overrides = const []}) =>
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          walletServiceProvider.overrideWithValue(service),
          ownerSessionProvider.overrideWithValue(service),
          operationsServiceProvider.overrideWithValue(operations),
          budgetServiceProvider.overrideWithValue(budget),
          cycleServiceProvider.overrideWithValue(cycles),
          obligationServiceProvider.overrideWithValue(obligations),
          recurrenceServiceProvider.overrideWithValue(recurrences),
          scheduleServiceProvider.overrideWithValue(schedule),
          adjustmentServiceProvider.overrideWithValue(adjustments),
          profileServiceProvider.overrideWithValue(
            ProfileService(SqliteProfileRepository(db)),
          ),
          planServiceProvider.overrideWithValue(plans),
          incomeServiceProvider.overrideWithValue(incomes),
          statisticsServiceProvider.overrideWithValue(statistics),
          goalServiceProvider.overrideWithValue(goals),
          alertServiceProvider.overrideWithValue(alerts),
          habitServiceProvider.overrideWithValue(habits),
          purchaseServiceProvider.overrideWithValue(purchases),
          purchaseSetupProvider.overrideWithValue(
            operations.ensureDefaultCategories,
          ),
          coachBadgeProvider.overrideWith(
            (ref) => ref.watch(alertReportProvider).value?.unread.length ?? 0,
          ),
          spiritualDimensionProvider.overrideWith(
            (ref) => ref.watch(alertSettingsProvider).value?.spiritual ?? true,
          ),
          autonomyServiceProvider.overrideWithValue(autonomy),
          planSetupProvider.overrideWithValue(
            operations.ensureDefaultCategories,
          ),
          homeHeaderProvider.overrideWithValue(const HomeContent()),
          auditRepositoryProvider.overrideWithValue(SqliteAuditStore(db)),
          auditOperationLabelProvider.overrideWithValue(kindLabel),
          exportServiceProvider.overrideWith(
            (ref) => ExportService(
              operations: operations,
              wallets: service,
              statistics: statistics,
              documents: ref.watch(documentStoreProvider),
              workDir: ref.watch(backupWorkDirProvider),
            ),
          ),
          ...overrides,
        ],
        child: home == null
            ? const FinancialAssistantApp()
            : MaterialApp(home: home),
      );

  /// Les accès SQLite sont de vraies E/S : on les laisse s'exécuter hors
  /// de l'horloge simulée, puis on redessine.
  /// Écran de téléphone (411 × 914 points logiques, densité 2,625).
  static void phoneSize(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pumpAndSettle();
    }
  }

  Future<void> close() => db.close();
}

/// Retour arrière par la flèche de l'AppBar. `WidgetTester.pageBack` cherche
/// l'info-bulle anglaise « Back » ; l'interface est en français (« Retour »,
/// défaut R-2 de la recette V0.2.1).
extension FrenchPageBack on WidgetTester {
  Future<void> back() => tap(find.byType(BackButton).last);
}
