import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/transactions/application/operations_service.dart';
import 'package:financial_assistant/features/transactions/domain/category.dart';
import 'package:financial_assistant/features/transactions/domain/operation.dart';
import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/data_revision.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

/// Service des opérations, fourni par la couche `app` (ou un test).
final operationsServiceProvider = Provider<OperationsService>(
  (ref) => throw UnimplementedError('operationsServiceProvider non fourni'),
);

/// Propriétaire et catégories par défaut prêts (première ouverture).
final operationsOwnerProvider = FutureProvider<String>((ref) async {
  final owner = await ref.watch(ownerProvider.future);
  await ref.watch(operationsServiceProvider).ensureDefaultCategories(owner);
  return owner;
});

/// Portefeuilles actifs proposés à la saisie.
final walletChoicesProvider = FutureProvider<List<Wallet>>((ref) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(operationsOwnerProvider.future);
  return ref.watch(operationsServiceProvider).activeWallets(owner);
});

/// Enveloppes actives proposées à la saisie (V0.2 lot 1).
final envelopeChoicesProvider = FutureProvider<List<Envelope>>((ref) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(operationsOwnerProvider.future);
  return [
    for (final e in await ref.watch(operationsServiceProvider).envelopes(owner))
      if (!e.archived) e,
  ];
});

final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(operationsOwnerProvider.future);
  return ref.watch(operationsServiceProvider).categories(owner);
});

final operationDetailProvider = FutureProvider.family<OperationDetail, String>((
  ref,
  id,
) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(operationsOwnerProvider.future);
  return ref.watch(operationsServiceProvider).detail(owner, id);
});

/// Après une commande : toutes les vues (de tous les modules) se rechargent.
void refreshAll(WidgetRef ref) =>
    ref.read(dataRevisionProvider.notifier).bump();

final metadataChangesProvider =
    FutureProvider.family<List<MetadataChange>, String>((ref, id) {
      ref.watch(dataRevisionProvider);
      return ref.watch(operationsServiceProvider).metadataChanges(id);
    });
