import 'package:financial_assistant/app/export_screen.dart';
import 'package:financial_assistant/app/export_service.dart';
import 'package:financial_assistant/core/backup/backup_providers.dart';
import 'package:financial_assistant/features/audit/infrastructure/sqlite_audit_store.dart';
import 'package:financial_assistant/features/audit/presentation/audit_screen.dart';
import 'package:financial_assistant/features/transactions/presentation/labels.dart';
import 'package:financial_assistant/app/coach_facts.dart';
import 'package:financial_assistant/app/habit_facts.dart';
import 'package:financial_assistant/app/home_content.dart';
import 'package:financial_assistant/app/purchase_context.dart';
import 'package:financial_assistant/app/schedule_sources.dart';
import 'package:financial_assistant/core/database/database_provider.dart';
import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/home_header.dart';
import 'package:financial_assistant/core/ui/navigation.dart';
import 'package:financial_assistant/core/ui/preferences.dart';
import 'package:financial_assistant/features/accounting/infrastructure/sqlite_accounting_ledger.dart';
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

/// Les alertes passent après les chiffres de l'accueil.
final alertsAfterHome = alertTurnProvider.overrideWith(
  (ref) => () async {
    try {
      await ref.read(budgetOverviewProvider.future);
      await ref.read(cycleReportProvider(null).future);
    } on Object {
      // L'accueil affiche sa propre erreur ; les alertes continuent.
    }
  },
);

/// Câblage des modules (seule la couche `app` connaît les implémentations).
final appOverrides = [
  coachBadgeProvider.overrideWith(
    (ref) => ref.watch(alertReportProvider).value?.unread.length ?? 0,
  ),
  spiritualDimensionProvider.overrideWith(
    (ref) => ref.watch(alertSettingsProvider).value?.spiritual ?? true,
  ),
  purchaseSetupProvider.overrideWith(
    (ref) => ref.watch(operationsServiceProvider).ensureDefaultCategories,
  ),
  purchaseServiceProvider.overrideWith((ref) {
    final db = ref.watch(appDatabaseProvider);
    return PurchaseService(
      repo: SqlitePurchaseStore(db),
      context: AppPurchaseContext(
        budget: ref.watch(budgetServiceProvider),
        plans: ref.watch(planServiceProvider),
      ),
      receipts: SqliteBudgetStore(db),
      ledger: SqliteAccountingLedger(db),
      unitOfWork: DriftUnitOfWork(db),
    );
  }),
  habitServiceProvider.overrideWith((ref) {
    final store = SqliteHabitStore(ref.watch(appDatabaseProvider));
    return HabitService(
      facts: AppHabitFacts(
        store: store,
        cycles: ref.watch(cycleServiceProvider),
        plans: ref.watch(planServiceProvider),
        goals: ref.watch(goalServiceProvider),
        statistics: ref.watch(statisticsServiceProvider),
        purchases: ref.watch(purchaseServiceProvider),
      ),
      repo: store,
    );
  }),
  alertsAfterHome,
  alertServiceProvider.overrideWith((ref) {
    final db = ref.watch(appDatabaseProvider);
    return AlertService(
      facts: AppCoachFacts(
        db: db,
        budget: ref.watch(budgetServiceProvider),
        cycles: ref.watch(cycleServiceProvider),
        plans: ref.watch(planServiceProvider),
        goals: ref.watch(goalServiceProvider),
        schedule: ref.watch(scheduleServiceProvider),
        operations: ref.watch(operationsServiceProvider),
        purchases: ref.watch(purchaseServiceProvider),
        habits: ref.watch(habitServiceProvider),
      ),
      repo: SqliteCoachStore(db),
    );
  }),
  homeHeaderProvider.overrideWithValue(const HomeContent()),
  auditRepositoryProvider.overrideWith(
    (ref) => SqliteAuditStore(ref.watch(appDatabaseProvider)),
  ),
  auditOperationLabelProvider.overrideWithValue(kindLabel),
  exportServiceProvider.overrideWith(
    (ref) => ExportService(
      operations: ref.watch(operationsServiceProvider),
      wallets: ref.watch(walletServiceProvider),
      statistics: ref.watch(statisticsServiceProvider),
      documents: ref.watch(documentStoreProvider),
      workDir: ref.watch(backupWorkDirProvider),
    ),
  ),
  walletServiceProvider.overrideWith((ref) {
    final db = ref.watch(appDatabaseProvider);
    return WalletService(
      ledger: SqliteAccountingLedger(db),
      budget: SqliteBudgetStore(db),
      repository: SqliteWalletRepository(db),
      unitOfWork: DriftUnitOfWork(db),
    );
  }),
  ownerSessionProvider.overrideWith((ref) => ref.watch(walletServiceProvider)),
  operationsServiceProvider.overrideWith((ref) {
    final db = ref.watch(appDatabaseProvider);
    return OperationsService(
      ledger: SqliteAccountingLedger(db),
      budget: SqliteBudgetStore(db),
      wallets: ref.watch(walletServiceProvider),
      repository: SqliteOperationsRepository(db),
      unitOfWork: DriftUnitOfWork(db),
    );
  }),
  budgetServiceProvider.overrideWith((ref) {
    final db = ref.watch(appDatabaseProvider);
    return BudgetService(
      repository: SqliteBudgetStore(db),
      ledger: SqliteAccountingLedger(db),
      wallets: ref.watch(walletServiceProvider),
      unitOfWork: DriftUnitOfWork(db),
    );
  }),
  obligationServiceProvider.overrideWith((ref) {
    final db = ref.watch(appDatabaseProvider);
    return ObligationService(
      repository: SqliteObligationStore(db),
      receipts: SqliteBudgetStore(db),
      ledger: SqliteAccountingLedger(db),
      budget: SqliteBudgetStore(db),
      wallets: ref.watch(walletServiceProvider),
      unitOfWork: DriftUnitOfWork(db),
    );
  }),
  adjustmentServiceProvider.overrideWith((ref) {
    final db = ref.watch(appDatabaseProvider);
    return AdjustmentService(
      repo: SqliteBudgetStore(db),
      ledger: SqliteAccountingLedger(db),
      wallets: ref.watch(walletServiceProvider),
      unitOfWork: DriftUnitOfWork(db),
    );
  }),
  profileServiceProvider.overrideWith(
    (ref) =>
        ProfileService(SqliteProfileRepository(ref.watch(appDatabaseProvider))),
  ),
  planSetupProvider.overrideWith(
    (ref) => ref.watch(operationsServiceProvider).ensureDefaultCategories,
  ),
  planServiceProvider.overrideWith((ref) {
    final db = ref.watch(appDatabaseProvider);
    return PlanService(
      plans: SqlitePlanStore(db),
      cycles: SqliteCycleStore(db),
      budget: SqliteBudgetStore(db),
      ledger: SqliteAccountingLedger(db),
      unitOfWork: DriftUnitOfWork(db),
    );
  }),
  statisticsServiceProvider.overrideWith((ref) {
    final db = ref.watch(appDatabaseProvider);
    return StatisticsService(
      stats: SqliteStatisticsStore(db),
      cycles: SqliteCycleStore(db),
      plans: SqlitePlanStore(db),
    );
  }),
  goalServiceProvider.overrideWith((ref) {
    final db = ref.watch(appDatabaseProvider);
    return GoalService(
      goals: SqliteGoalStore(db),
      budget: SqliteBudgetStore(db),
      envelopes: ref.watch(budgetServiceProvider),
      stats: ref.watch(statisticsServiceProvider),
      incomes: ref.watch(incomeServiceProvider),
      ledger: SqliteAccountingLedger(db),
      unitOfWork: DriftUnitOfWork(db),
    );
  }),
  autonomyServiceProvider.overrideWith(
    (ref) => AutonomyService(
      budget: ref.watch(budgetServiceProvider),
      goals: ref.watch(goalServiceProvider),
      incomes: ref.watch(incomeServiceProvider),
      obligations: ref.watch(obligationServiceProvider),
    ),
  ),
  incomeServiceProvider.overrideWith((ref) {
    final db = ref.watch(appDatabaseProvider);
    return IncomeService(
      incomes: SqliteIncomeStore(db),
      recurring: RecurringIncomes(SqliteRecurrenceStore(db)),
      plans: ref.watch(planServiceProvider),
      cycles: SqliteCycleStore(db),
      budget: SqliteBudgetStore(db),
      ledger: SqliteAccountingLedger(db),
      unitOfWork: DriftUnitOfWork(db),
    );
  }),
  recurrenceServiceProvider.overrideWith((ref) {
    final db = ref.watch(appDatabaseProvider);
    return RecurrenceService(
      repository: SqliteRecurrenceStore(db),
      receipts: SqliteBudgetStore(db),
      ledger: SqliteAccountingLedger(db),
      budget: SqliteBudgetStore(db),
      wallets: ref.watch(walletServiceProvider),
      operations: ref.watch(operationsServiceProvider),
      incomeSources: ref.watch(incomeServiceProvider),
      unitOfWork: DriftUnitOfWork(db),
    );
  }),
  scheduleServiceProvider.overrideWith(
    (ref) => ScheduleService([
      RecurrenceSchedule(ref.watch(recurrenceServiceProvider)),
      ExpectedIncomeSchedule(ref.watch(incomeServiceProvider)),
      ObligationSchedule(ref.watch(obligationServiceProvider)),
    ]),
  ),
  cycleServiceProvider.overrideWith((ref) {
    final db = ref.watch(appDatabaseProvider);
    return CycleService(
      cycles: SqliteCycleStore(db),
      budget: SqliteBudgetStore(db),
      ledger: SqliteAccountingLedger(db),
      unitOfWork: DriftUnitOfWork(db),
    );
  }),
];
