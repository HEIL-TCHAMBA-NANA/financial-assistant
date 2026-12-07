import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/data_revision.dart';
import 'package:financial_assistant/features/budget/application/budget_service.dart';
import 'package:financial_assistant/features/budget/application/cycle_repository.dart';
import 'package:financial_assistant/features/budget/application/cycle_service.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/cycle_ledger.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';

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

/// Après une commande : toutes les vues se rechargent.
void refreshBudget(WidgetRef ref) =>
    ref.read(dataRevisionProvider.notifier).bump();
