import 'package:financial_assistant/core/commands/receipt_store.dart';
import 'package:financial_assistant/core/database/unit_of_work.dart';

/// Commande idempotente (ADR-075) : reçu par clé, même charge → même
/// résultat ; charge différente, ou clé déjà prise par une autre écriture
/// ([keyTaken]) → [conflict]. Action et reçu dans une même transaction.
Future<String> runWithReceipt({
  required ReceiptStore receipts,
  required UnitOfWork unitOfWork,
  required DateTime Function() clock,
  required String ownerId,
  required String key,
  required String command,
  required String hash,
  required Future<bool> Function() keyTaken,
  required Exception conflict,
  required Future<String> Function() action,
}) => unitOfWork.run(() async {
  final existing = await receipts.receipt(ownerId, key);
  if (existing != null) {
    if (existing.hash == hash && existing.command == command) {
      return existing.resultId;
    }
    throw conflict;
  }
  if (await keyTaken()) throw conflict;
  final result = await action();
  final claimed = await receipts.claimReceipt(
    ownerId: ownerId,
    key: key,
    command: command,
    hash: hash,
    resultId: result,
    at: clock(),
  );
  if (!claimed) throw conflict;
  return result;
});
