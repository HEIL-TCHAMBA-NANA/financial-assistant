import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/data_revision.dart';
import 'package:financial_assistant/features/budget/application/adjustment_service.dart';
import 'package:financial_assistant/features/budget/application/autonomy_service.dart';
import 'package:financial_assistant/features/budget/application/budget_service.dart';
import 'package:financial_assistant/features/budget/application/cycle_repository.dart';
import 'package:financial_assistant/features/budget/application/cycle_service.dart';
import 'package:financial_assistant/features/budget/application/goal_service.dart';
import 'package:financial_assistant/features/budget/application/income_service.dart';
import 'package:financial_assistant/features/budget/application/plan_service.dart';
import 'package:financial_assistant/features/budget/application/statistics_service.dart';
import 'package:financial_assistant/features/budget/domain/adjustment.dart';
import 'package:financial_assistant/features/budget/domain/autonomy.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/cycle_ledger.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/budget/domain/income.dart';

/// Service budgétaire, fourni par la couche `app` (ou un test).
final budgetServiceProvider = Provider<BudgetService>(
  (ref) => throw UnimplementedError('budgetServiceProvider non fourni'),
);

/// Positions par enveloppe et par portefeuille (US-045).
final budgetOverviewProvider = FutureProvider<BudgetOverview>((ref) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(ownerProvider.future);
  return ref.watch(budgetServiceProvider).overview(owner);
});

/// Versions de la politique de répartition, la plus récente d'abord.
final policiesProvider = FutureProvider<List<AllocationPolicy>>((ref) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(ownerProvider.future);
  final list = await ref.watch(budgetServiceProvider).policies(owner);
  return [...list]..sort((a, b) => b.version.compareTo(a.version));
});

/// Service du cycle financier, fourni par la couche `app` (ou un test).
final cycleServiceProvider = Provider<CycleService>(
  (ref) => throw UnimplementedError('cycleServiceProvider non fourni'),
);

/// Bilan d'un cycle ; `null` : cycle en cours.
final cycleReportProvider = FutureProvider.family<CycleReport, Cycle?>((
  ref,
  cycle,
) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(ownerProvider.future);
  return ref.watch(cycleServiceProvider).report(owner, cycle: cycle);
});

/// Proposition de clôture du premier cycle terminé non clôturé, s'il y en a.
final closureProposalProvider = FutureProvider<ClosureProposal?>((ref) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(ownerProvider.future);
  return ref.watch(cycleServiceProvider).proposal(owner);
});

final closuresProvider = FutureProvider<List<ClosureRecord>>((ref) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(ownerProvider.future);
  final list = await ref.watch(cycleServiceProvider).closures(owner);
  return [...list]..sort((a, b) => b.cycle.start.compareTo(a.cycle.start));
});

final derogationsProvider = FutureProvider<List<DerogationRecord>>((ref) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(ownerProvider.future);
  return ref.watch(cycleServiceProvider).derogations(owner);
});

/// Service de planification, fourni par la couche `app` (ou un test).
final planServiceProvider = Provider<PlanService>(
  (ref) => throw UnimplementedError('planServiceProvider non fourni'),
);

/// Préparation des données d'autres modules dont la planification a besoin
/// (catégories par défaut d'une base neuve) ; fournie par la couche `app`.
final planSetupProvider = Provider<Future<void> Function(String ownerId)>(
  (ref) => (_) async {},
);

/// Suivi du plan ; argument : cycle suivant plutôt que cycle en cours.
final planReportProvider = FutureProvider.family<PlanReport, bool>((
  ref,
  next,
) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(ownerProvider.future);
  await ref.watch(planSetupProvider)(owner);
  return ref.watch(planServiceProvider).report(owner, next: next);
});

/// Rééquilibrage et répartition alternative, fournis par la couche `app`.
final adjustmentServiceProvider = Provider<AdjustmentService>(
  (ref) => throw UnimplementedError('adjustmentServiceProvider non fourni'),
);

final rebalanceProvider = FutureProvider<RebalanceProposal>((ref) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(ownerProvider.future);
  return ref.watch(adjustmentServiceProvider).rebalanceProposal(owner);
});

final incomeAllocationProvider =
    FutureProvider.family<IncomeAllocation?, String>((ref, id) async {
      ref.watch(dataRevisionProvider);
      final owner = await ref.watch(ownerProvider.future);
      return ref.watch(adjustmentServiceProvider).incomeAllocation(owner, id);
    });

/// Sources, revenus attendus et estimation, fournis par la couche `app`.
final incomeServiceProvider = Provider<IncomeService>(
  (ref) => throw UnimplementedError('incomeServiceProvider non fourni'),
);

final incomeReportProvider = FutureProvider<IncomeReport>((ref) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(ownerProvider.future);
  return ref.watch(incomeServiceProvider).report(owner);
});

typedef IncomeSourceChoice = ({
  ({RealIncome income, String? sourceId})? income,
  List<IncomeSource> sources,
});

final incomeSourceProvider = FutureProvider.family<IncomeSourceChoice, String>((
  ref,
  id,
) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(ownerProvider.future);
  final service = ref.watch(incomeServiceProvider);
  return (
    income: await service.incomeSource(owner, id),
    sources: await service.sources(owner),
  );
});

/// Statistiques, fournies par la couche `app` (ou un test).
final statisticsServiceProvider = Provider<StatisticsService>(
  (ref) => throw UnimplementedError('statisticsServiceProvider non fourni'),
);

final statisticsProvider = FutureProvider<StatisticsReport>((ref) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(ownerProvider.future);
  return ref.watch(statisticsServiceProvider).report(owner);
});

/// Objectifs, fournis par la couche `app` (ou un test).
final goalServiceProvider = Provider<GoalService>(
  (ref) => throw UnimplementedError('goalServiceProvider non fourni'),
);

final goalReportProvider = FutureProvider<GoalReport>((ref) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(ownerProvider.future);
  return ref.watch(goalServiceProvider).report(owner);
});

/// Autonomie et patrimoine net, fournis par la couche `app` (ou un test).
final autonomyServiceProvider = Provider<AutonomyService>(
  (ref) => throw UnimplementedError('autonomyServiceProvider non fourni'),
);

final autonomyReportProvider = FutureProvider<AutonomyReport>((ref) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(ownerProvider.future);
  return ref.watch(autonomyServiceProvider).report(owner);
});

/// Après une commande : toutes les vues se rechargent.
void refreshBudget(WidgetRef ref) =>
    ref.read(dataRevisionProvider.notifier).bump();
