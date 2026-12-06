import 'package:financial_assistant/features/wallets/domain/wallet.dart';

/// Accès en lecture aux portefeuilles, publié pour les autres modules
/// (règle d'architecture : entre modules, domaine seulement). Implémenté
/// par le service des portefeuilles et fourni par la couche `app`.
abstract interface class WalletLookup {
  /// Portefeuille du propriétaire ; WALLET_NOT_FOUND sinon.
  Future<Wallet> wallet(String ownerId, String walletId);

  /// Portefeuilles actifs du propriétaire.
  Future<List<Wallet>> activeWallets(String ownerId);

  /// Portefeuille relié à ce compte, ou `null` (compte générique…).
  Future<Wallet?> walletOfAccount(String ownerId, String accountId);
}
