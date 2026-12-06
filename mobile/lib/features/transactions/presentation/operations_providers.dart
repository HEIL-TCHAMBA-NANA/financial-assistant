import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/features/transactions/application/operations_service.dart';
import 'package:financial_assistant/features/transactions/domain/category.dart';
import 'package:financial_assistant/features/transactions/domain/operation.dart';
import 'package:financial_assistant/features/wallets/presentation/wallet_providers.dart'
    show ownerProvider;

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

final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  final owner = await ref.watch(operationsOwnerProvider.future);
  return ref.watch(operationsServiceProvider).categories(owner);
});

final operationDetailProvider = FutureProvider.family<OperationDetail, String>((
  ref,
  id,
) async {
  final owner = await ref.watch(operationsOwnerProvider.future);
  return ref.watch(operationsServiceProvider).detail(owner, id);
});
