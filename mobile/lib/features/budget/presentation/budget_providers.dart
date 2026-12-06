import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/data_revision.dart';
import 'package:financial_assistant/features/budget/application/budget_service.dart';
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

/// Après une commande : toutes les vues se rechargent.
void refreshBudget(WidgetRef ref) =>
    ref.read(dataRevisionProvider.notifier).bump();
