import 'package:financial_assistant/core/commands/receipt_store.dart';
import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_error.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_ledger.dart';
import 'package:financial_assistant/features/accounting/domain/canonical_payload.dart';
import 'package:financial_assistant/features/accounting/domain/commands.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';

/// Commande budgétaire idempotente (ADR-075) : reçu par clé, même charge →
/// même résultat ; charge différente ou clé déjà prise par le registre
/// comptable → conflit. L'action et le reçu sont dans une même transaction.
Future<String> runBudgetCommand({
  required ReceiptStore receipts,
  required AccountingLedger ledger,
  required UnitOfWork unitOfWork,
  required DateTime Function() clock,
  required String ownerId,
  required String key,
  required Map<String, Object> payload,
  required Future<String> Function() action,
}) {
  if (!idempotencyKeyPattern.hasMatch(key)) {
    throw const AccountingException(AccountingErrorCode.invalidIdempotencyKey);
  }
  final hash = payloadHash(payload);
  final command = payload['command']! as String;
  return unitOfWork.run(() async {
    final existing = await receipts.receipt(ownerId, key);
    if (existing != null) {
      if (existing.hash == hash && existing.command == command) {
        return existing.resultId;
      }
      throw const BudgetException(BudgetErrorCode.idempotencyConflict);
    }
    if (await ledger.findByIdempotencyKey(ownerId, key) != null) {
      throw const BudgetException(BudgetErrorCode.idempotencyConflict);
    }
    final result = await action();
    final claimed = await receipts.claimReceipt(
      ownerId: ownerId,
      key: key,
      command: command,
      hash: hash,
      resultId: result,
      at: clock(),
    );
    if (!claimed) {
      throw const BudgetException(BudgetErrorCode.idempotencyConflict);
    }
    return result;
  });
}
