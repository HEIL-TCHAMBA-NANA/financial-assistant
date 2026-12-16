import 'package:financial_assistant/core/commands/receipt_store.dart';
import 'package:financial_assistant/features/transactions/domain/category.dart';
import 'package:financial_assistant/features/transactions/domain/operation.dart';

/// Données propres au module des opérations (catégories, détails,
/// historique). Les écritures et soldes restent au registre.
abstract interface class OperationsRepository implements ReceiptStore {
  Future<List<Category>> categories(String ownerId);

  Future<Category?> category(String ownerId, String id);

  Future<void> insertCategory(String ownerId, Category c, String labelSearch);

  Future<void> renameCategory(String id, String label, String labelSearch);

  Future<void> setCategoryEssential(
    String ownerId,
    String id,
    bool essential,
    DateTime at,
  );

  Future<void> archiveCategory(String id, DateTime at);

  /// Libellé normalisé déjà pris par une catégorie active de même nature.
  Future<bool> activeLabelExists(
    String ownerId,
    CategoryKind kind,
    String labelSearch, {
    String? exceptId,
  });

  Future<void> insertDetails({
    required String transactionId,
    required String ownerId,
    String? categoryId,
    CategoryKind? categoryKind,
    String? note,
    String? noteSearch,
    String? refundOf,
    String? corrects,
  });

  /// Modifie catégorie et note (la trace est écrite par trigger).
  Future<void> updateMetadata({
    required String transactionId,
    required String? categoryId,
    required CategoryKind? categoryKind,
    required String? note,
    required String? noteSearch,
  });

  Future<List<MetadataChange>> metadataChanges(String transactionId);

  /// Page d'historique (ordre et curseur déterministes).
  Future<HistoryPage> history(
    String ownerId,
    HistoryFilter filter,
    HistoryCursor? after,
    int limit,
  );

  Future<HistoryItem?> item(String ownerId, String transactionId);

  /// Remboursements (actifs ou annulés) liés à une dépense.
  Future<List<HistoryItem>> refundsOf(String ownerId, String expenseId);

  /// Montant remboursable (ligne GENERAL_EXPENSE, hors frais) et somme des
  /// remboursements actifs, en unités minimales.
  Future<({int refundable, int refunded})> refundTotals(String expenseId);

  /// Remboursements de frais (actifs ou annulés) liés à une opération.
  Future<List<HistoryItem>> feeRefundsOf(String ownerId, String transactionId);

  /// Frais de l'opération et somme de leurs remboursements actifs.
  Future<({int refundable, int refunded})> feeRefundTotals(
    String transactionId,
  );

  Future<void> insertFeeRefund({
    required String transactionId,
    required String ownerId,
    required String refundOf,
  });
}
