import 'package:go_router/go_router.dart';

import 'package:financial_assistant/app/export_screen.dart';
import 'package:financial_assistant/app/planning_screen.dart';
import 'package:financial_assistant/features/audit/presentation/audit_screen.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/goal.dart';
import 'package:financial_assistant/features/budget/presentation/autonomy_screen.dart';
import 'package:financial_assistant/features/budget/presentation/alternative_screen.dart';
import 'package:financial_assistant/features/budget/presentation/close_cycle_screen.dart';
import 'package:financial_assistant/features/budget/presentation/cycle_screen.dart';
import 'package:financial_assistant/features/budget/presentation/derogations_screen.dart';
import 'package:financial_assistant/features/budget/presentation/envelope_detail_screen.dart';
import 'package:financial_assistant/features/budget/presentation/envelopes_screen.dart';
import 'package:financial_assistant/features/budget/presentation/goal_detail_screen.dart';
import 'package:financial_assistant/features/budget/presentation/goal_form_screen.dart';
import 'package:financial_assistant/features/budget/presentation/goal_reserve_screen.dart';
import 'package:financial_assistant/features/budget/presentation/goals_screen.dart';
import 'package:financial_assistant/features/budget/presentation/income_screen.dart';
import 'package:financial_assistant/features/budget/presentation/income_source_screen.dart';
import 'package:financial_assistant/features/budget/presentation/plan_screen.dart';
import 'package:financial_assistant/features/budget/presentation/policy_screen.dart';
import 'package:financial_assistant/features/budget/presentation/reallocate_screen.dart';
import 'package:financial_assistant/features/budget/presentation/rebalance_screen.dart';
import 'package:financial_assistant/features/budget/presentation/statistics_screen.dart';
import 'package:financial_assistant/features/coach/domain/habits.dart';
import 'package:financial_assistant/features/coach/presentation/alerts_screen.dart';
import 'package:financial_assistant/features/coach/presentation/habits_screen.dart';
import 'package:financial_assistant/features/coach/presentation/review_screen.dart';
import 'package:financial_assistant/features/obligations/presentation/obligation_detail_screen.dart';
import 'package:financial_assistant/features/obligations/presentation/obligation_form_screen.dart';
import 'package:financial_assistant/features/obligations/presentation/obligations_screen.dart';
import 'package:financial_assistant/features/planning/presentation/occurrence_screen.dart';
import 'package:financial_assistant/features/planning/presentation/recurrence_detail_screen.dart';
import 'package:financial_assistant/features/planning/presentation/recurrence_form_screen.dart';
import 'package:financial_assistant/features/planning/presentation/recurrences_screen.dart';
import 'package:financial_assistant/features/planning/presentation/schedule_screen.dart';
import 'package:financial_assistant/features/profile/presentation/profile_screen.dart';

import 'package:financial_assistant/features/purchases/presentation/purchase_detail_screen.dart';
import 'package:financial_assistant/features/purchases/presentation/purchase_form_screen.dart';
import 'package:financial_assistant/features/purchases/presentation/purchases_screen.dart';
import 'package:financial_assistant/features/purchases/presentation/reflection_delays_screen.dart';
import 'package:financial_assistant/features/security/presentation/recovery_copies_screen.dart';
import 'package:financial_assistant/features/security/presentation/recovery_key_screen.dart';
import 'package:financial_assistant/features/security/presentation/security_screen.dart';
import 'package:financial_assistant/features/transactions/presentation/categories_screen.dart';
import 'package:financial_assistant/features/transactions/presentation/history_screen.dart';
import 'package:financial_assistant/features/transactions/presentation/operation_detail_screen.dart';
import 'package:financial_assistant/features/transactions/presentation/operation_form_screen.dart';

import 'package:financial_assistant/features/wallets/presentation/archived_wallets_screen.dart';
import 'package:financial_assistant/features/wallets/presentation/create_wallet_screen.dart';
import 'package:financial_assistant/features/wallets/presentation/instruments_screen.dart';
import 'package:financial_assistant/features/wallets/presentation/move_money_screen.dart';
import 'package:financial_assistant/features/wallets/presentation/reconcile_screen.dart';
import 'package:financial_assistant/features/wallets/presentation/wallet_detail_screen.dart';
import 'package:financial_assistant/features/wallets/presentation/wallets_screen.dart';

/// Routes de l'application : portefeuilles (lot 3), opérations (lot 4),
/// réglages de sécurité (lot 5), enveloppes (V0.2 lot 1).
GoRouter buildRouter() => GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const WalletsScreen()),
    GoRoute(
      path: '/planning',
      builder: (context, state) => const PlanningScreen(),
    ),
    GoRoute(
      path: '/envelopes',
      builder: (context, state) => const EnvelopesScreen(),
    ),
    GoRoute(
      path: '/envelopes/reallocate',
      builder: (context, state) => const ReallocateScreen(),
    ),
    GoRoute(
      path: '/envelopes/rebalance',
      builder: (context, state) => const RebalanceScreen(),
    ),
    GoRoute(
      path: '/operations/:id/allocation',
      builder: (context, state) =>
          AlternativeScreen(transactionId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/settings/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: '/envelopes/policy',
      builder: (context, state) => const PolicyScreen(),
    ),
    GoRoute(path: '/cycle', builder: (context, state) => const CycleScreen()),
    GoRoute(
      path: '/cycle/close',
      builder: (context, state) => const CloseCycleScreen(),
    ),
    GoRoute(
      path: '/cycle/plan',
      builder: (context, state) => const PlanScreen(),
    ),
    GoRoute(
      path: '/cycle/income',
      builder: (context, state) => const IncomeScreen(),
    ),
    GoRoute(
      path: '/operations/:id/source',
      builder: (context, state) =>
          IncomeSourceScreen(transactionId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/cycle/autonomy',
      builder: (context, state) => const AutonomyScreen(),
    ),
    GoRoute(
      path: '/cycle/statistics',
      builder: (context, state) => const StatisticsScreen(),
    ),
    GoRoute(
      path: '/cycle/:start',
      builder: (context, state) =>
          ClosedCycleScreen(start: state.pathParameters['start']!),
    ),
    GoRoute(
      path: '/envelopes/:id',
      builder: (context, state) =>
          EnvelopeDetailScreen(envelopeId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/operations',
      builder: (context, state) => const HistoryScreen(),
    ),
    GoRoute(
      path: '/operations/new',
      builder: (context, state) =>
          OperationFormScreen(draft: state.uri.queryParameters),
    ),
    GoRoute(
      path: '/operations/:id',
      builder: (context, state) =>
          OperationDetailScreen(transactionId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/operations/:id/refund',
      builder: (context, state) =>
          OperationFormScreen(refundOf: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/operations/:id/refund-fees',
      builder: (context, state) =>
          OperationFormScreen(feeRefundOf: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/operations/:id/correct',
      builder: (context, state) =>
          OperationFormScreen(correctId: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/obligations',
      builder: (context, state) => const ObligationsScreen(),
    ),
    GoRoute(
      path: '/obligations/new',
      builder: (context, state) => const ObligationFormScreen(),
    ),
    GoRoute(
      path: '/obligations/:id',
      builder: (context, state) =>
          ObligationDetailScreen(obligationId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/obligations/:id/pay',
      builder: (context, state) =>
          ObligationFormScreen(obligationId: state.pathParameters['id']),
    ),
    GoRoute(path: '/goals', builder: (context, state) => const GoalsScreen()),
    GoRoute(
      path: '/goals/new',
      builder: (context, state) => GoalFormScreen(
        kind: state.uri.queryParameters['kind'] == 'emergency'
            ? GoalKind.emergency
            : GoalKind.goal,
      ),
    ),
    GoRoute(
      path: '/goals/:id',
      builder: (context, state) =>
          GoalDetailScreen(goalId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/goals/:id/edit',
      builder: (context, state) =>
          GoalFormScreen(goalId: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/goals/:id/reserve',
      builder: (context, state) =>
          GoalReserveScreen(goalId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/schedule',
      builder: (context, state) => const ScheduleScreen(),
    ),
    GoRoute(
      path: '/recurrences',
      builder: (context, state) => const RecurrencesScreen(),
    ),
    GoRoute(
      path: '/recurrences/new',
      builder: (context, state) => const RecurrenceFormScreen(),
    ),
    GoRoute(
      path: '/recurrences/:id',
      builder: (context, state) =>
          RecurrenceDetailScreen(recurrenceId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/recurrences/:id/edit',
      builder: (context, state) =>
          RecurrenceFormScreen(recurrenceId: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/recurrences/:id/due/:day',
      builder: (context, state) => OccurrenceScreen(
        recurrenceId: state.pathParameters['id']!,
        dueOn: CivilDay.parse(state.pathParameters['day']!),
      ),
    ),
    GoRoute(
      path: '/purchases',
      builder: (context, state) => const PurchasesScreen(),
    ),
    GoRoute(
      path: '/purchases/new',
      builder: (context, state) => const PurchaseFormScreen(),
    ),
    GoRoute(
      path: '/purchases/delays',
      builder: (context, state) => const ReflectionDelaysScreen(),
    ),
    GoRoute(
      path: '/purchases/:id',
      builder: (context, state) =>
          PurchaseDetailScreen(purchaseId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/purchases/:id/edit',
      builder: (context, state) =>
          PurchaseFormScreen(purchaseId: state.pathParameters['id']),
    ),
    GoRoute(path: '/habits', builder: (context, state) => const HabitsScreen()),
    GoRoute(
      path: '/habits/review/week',
      builder: (context, state) => const ReviewScreen(kind: ReviewKind.week),
    ),
    GoRoute(
      path: '/habits/review/month',
      builder: (context, state) => const ReviewScreen(kind: ReviewKind.cycle),
    ),
    GoRoute(
      path: '/cycle/derogations',
      builder: (context, state) => const DerogationsScreen(),
    ),
    GoRoute(path: '/alerts', builder: (context, state) => const AlertsScreen()),
    GoRoute(
      path: '/alerts/settings',
      builder: (context, state) => const AlertSettingsScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SecurityScreen(),
    ),
    GoRoute(
      path: '/settings/export',
      builder: (context, state) => const ExportScreen(),
    ),
    GoRoute(
      path: '/settings/audit',
      builder: (context, state) => const AuditScreen(),
    ),
    GoRoute(
      path: '/settings/recovery-key',
      builder: (context, state) => const RecoveryKeyScreen(),
    ),
    GoRoute(
      path: '/settings/recovery-copies',
      builder: (context, state) => const RecoveryCopiesScreen(),
    ),
    GoRoute(
      path: '/categories',
      builder: (context, state) => const CategoriesScreen(),
    ),
    GoRoute(
      path: '/wallets/new',
      builder: (context, state) => const CreateWalletScreen(),
    ),
    GoRoute(
      path: '/wallets/archived',
      builder: (context, state) => const ArchivedWalletsScreen(),
    ),
    GoRoute(
      path: '/wallets/:id',
      builder: (context, state) =>
          WalletDetailScreen(walletId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/wallets/:id/move',
      builder: (context, state) =>
          MoveMoneyScreen(walletId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/wallets/:id/reconcile',
      builder: (context, state) =>
          ReconcileScreen(walletId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/wallets/:id/instruments',
      builder: (context, state) =>
          InstrumentsScreen(walletId: state.pathParameters['id']!),
    ),
  ],
);
