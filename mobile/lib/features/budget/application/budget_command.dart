import 'package:financial_assistant/core/commands/idempotent_command.dart';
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
  return runWithReceipt(
    receipts: receipts,
    unitOfWork: unitOfWork,
    clock: clock,
    ownerId: ownerId,
    key: key,
    command: payload['command']! as String,
    hash: payloadHash(payload),
    keyTaken: () async =>
        await ledger.findByIdempotencyKey(ownerId, key) != null,
    conflict: const BudgetException(BudgetErrorCode.idempotencyConflict),
    action: action,
  );
}
