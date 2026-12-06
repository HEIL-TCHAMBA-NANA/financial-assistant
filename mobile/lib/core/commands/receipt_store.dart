/// Stockage des reçus de commandes (`command_receipts`, ADR-075).
abstract interface class ReceiptStore {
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
