import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/transactions/domain/category.dart';

/// Saisie d'un revenu ou d'une dépense réels, publiée pour les autres
/// modules. Mêmes règles que la saisie manuelle ; utilisable **dans l'unité
/// de travail** de l'appelant, dont l'échec annule aussi l'opération.
abstract interface class OperationRecorder {
  Future<void> ensureDefaultCategories(String ownerId);

  Future<List<Category>> categories(String ownerId);

  Future<String> recordIncome({
    required String ownerId,
    required String idempotencyKey,
    required String walletId,
    required Money amount,
    required DateTime occurredAt,
    String? categoryId,
    String? note,
    String? earmarkedEnvelopeId,
  });

  Future<String> recordExpense({
    required String ownerId,
    required String idempotencyKey,
    required String walletId,
    required Money amount,
    required DateTime occurredAt,
    String? categoryId,
    String? note,
    Money? fee,
    bool confirmNegativeBalance,
    String? envelopeId,
    String? derogationReason,
  });
}
