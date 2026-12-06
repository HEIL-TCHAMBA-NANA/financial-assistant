import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/money/money.dart';

import 'package:financial_assistant/features/wallets/application/wallet_service.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

/// Service des portefeuilles, fourni par la couche `app` (ou un test) :
/// la présentation n'importe pas l'infrastructure d'un autre module.
final walletServiceProvider = Provider<WalletService>(
  (ref) => throw UnimplementedError('walletServiceProvider non fourni'),
);

/// Propriétaire local, créé à la première ouverture (hors ligne).
final ownerProvider = FutureProvider<String>(
  (ref) => ref.watch(walletServiceProvider).bootstrap(),
);

final activeWalletsProvider = FutureProvider<List<WalletSummary>>((ref) async {
  final owner = await ref.watch(ownerProvider.future);
  return ref.watch(walletServiceProvider).walletSummaries(owner);
});

/// Comptes hérités sans portefeuille (anciens schémas), toujours affichés.
final orphanAccountsProvider = FutureProvider<List<OrphanWalletAccount>>((
  ref,
) async {
  final owner = await ref.watch(ownerProvider.future);
  return ref.watch(walletServiceProvider).orphanWalletAccounts(owner);
});

final archivedWalletsProvider = FutureProvider<List<WalletSummary>>((
  ref,
) async {
  final owner = await ref.watch(ownerProvider.future);
  return ref
      .watch(walletServiceProvider)
      .walletSummaries(owner, archived: true);
});

final walletDetailProvider = FutureProvider.family<WalletDetail, String>((
  ref,
  walletId,
) async {
  final owner = await ref.watch(ownerProvider.future);
  final s = ref.watch(walletServiceProvider);
  final wallet = await s.wallet(owner, walletId);
  return WalletDetail(
    wallet: wallet,
    balance: await s.balance(wallet),
    history: await s.history(owner, walletId),
    hasOpening: await s.hasActiveOpening(wallet),
    instruments: await s.instruments(walletId),
    events: await s.statusEvents(walletId),
  );
});

/// À appeler après toute commande : toutes les vues se rechargent.
void refreshWallets(WidgetRef ref) {
  ref
    ..invalidate(activeWalletsProvider)
    ..invalidate(orphanAccountsProvider)
    ..invalidate(archivedWalletsProvider)
    ..invalidate(walletDetailProvider);
}

final class WalletDetail {
  const WalletDetail({
    required this.wallet,
    required this.balance,
    required this.history,
    required this.hasOpening,
    required this.instruments,
    required this.events,
  });

  final Wallet wallet;
  final Money balance;
  final List<WalletHistoryEntry> history;
  final bool hasOpening;
  final List<AccessInstrument> instruments;
  final List<WalletStatusEvent> events;
}
