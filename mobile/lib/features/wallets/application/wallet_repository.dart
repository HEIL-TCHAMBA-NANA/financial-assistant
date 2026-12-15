import 'package:financial_assistant/features/wallets/domain/wallet.dart';

/// Données propres au module portefeuilles (tables `wallets`,
/// `access_instruments`, `reconciliations`, `wallet_status_events`,
/// `command_receipts`). Les écritures, soldes et archivages de comptes
/// restent au registre comptable.
abstract interface class WalletRepository {
  Future<void> insertWallet(Wallet wallet, DateTime createdAt);

  /// Portefeuille du propriétaire, ou `null`.
  Future<Wallet?> wallet(String ownerId, String walletId);

  Future<List<Wallet>> wallets(String ownerId);

  /// Portefeuille relié à ce compte, ou `null` (compte générique…).
  Future<Wallet?> walletByAccount(String ownerId, String accountId);

  Future<void> insertStatusEvent(
    String ownerId,
    String walletId,
    WalletStatusAction action,
    DateTime at,
  );

  Future<List<WalletStatusEvent>> statusEvents(String walletId);

  /// Trace le changement puis change le libellé (MNT-002) ; la base refuse
  /// tout changement de libellé non tracé.
  Future<void> renameWallet(
    String ownerId,
    String walletId,
    String oldLabel,
    String newLabel,
    DateTime at,
  );

  /// Historique des libellés, du plus ancien au plus récent.
  Future<List<WalletLabelChange>> labelChanges(String walletId);

  Future<void> insertInstrument(String ownerId, AccessInstrument instrument);

  Future<AccessInstrument?> instrument(String ownerId, String instrumentId);

  Future<List<AccessInstrument>> instruments(String walletId);

  Future<void> deactivateInstrument(String instrumentId, DateTime at);

  Future<void> insertReconciliation(String ownerId, Reconciliation r);

  Future<Reconciliation?> reconciliation(String ownerId, String id);

  Future<List<Reconciliation>> reconciliations(String walletId);

  Future<void> markAdjusted({
    required String reconciliationId,
    required String transactionId,
    required AdjustmentReason reason,
    required String? note,
    required DateTime at,
  });

  /// Reçu d'une commande déjà traitée : (commande, empreinte, résultat).
  Future<({String command, String hash, String resultId})?> receipt(
    String ownerId,
    String key,
  );

  /// Enregistre le reçu ; `false` si la clé existe déjà.
  Future<bool> claimReceipt({
    required String ownerId,
    required String key,
    required String command,
    required String hash,
    required String resultId,
    required DateTime at,
  });
}
