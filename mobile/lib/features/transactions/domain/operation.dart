import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/accounting/domain/transaction_kind.dart';

/// Erreurs du module des opérations (codes stables, sans valeur).
enum OperationErrorCode {
  categoryNotFound('CATEGORY_NOT_FOUND'),
  categoryKindMismatch('CATEGORY_KIND_MISMATCH'),
  categoryArchived('CATEGORY_ARCHIVED'),
  duplicateCategory('DUPLICATE_CATEGORY'),
  invalidLabel('INVALID_LABEL'),
  invalidNote('INVALID_NOTE'),
  invalidAmount('INVALID_AMOUNT'),
  negativeBalanceConfirmationRequired('NEGATIVE_BALANCE_CONFIRMATION_REQUIRED'),
  operationNotFound('OPERATION_NOT_FOUND'),
  refundTargetInvalid('REFUND_TARGET_INVALID'),
  refundExceedsRemaining('REFUND_EXCEEDS_REMAINING'),
  hasActiveRefunds('HAS_ACTIVE_REFUNDS'),
  notCorrectable('NOT_CORRECTABLE'),
  notCancellable('NOT_CANCELLABLE'),
  refundCategoryFollowsExpense('REFUND_CATEGORY_FOLLOWS_EXPENSE'),
  notEditable('NOT_EDITABLE'),
  idempotencyConflict('IDEMPOTENCY_CONFLICT');

  const OperationErrorCode(this.code);

  final String code;
}

final class OperationException implements Exception {
  const OperationException(this.code);

  final OperationErrorCode code;

  @override
  String toString() => 'OperationException(${code.code})';
}

/// Les trois opérations ordinaires du lot 4.
enum OperationKind {
  income(TransactionKind.income),
  expense(TransactionKind.expense),
  expenseRefund(TransactionKind.expenseRefund);

  const OperationKind(this.transactionKind);

  final TransactionKind transactionKind;
}

/// Mouvement d'un portefeuille dans une transaction (+ entrée, − sortie).
final class WalletMovement {
  const WalletMovement(this.walletId, this.walletLabel, this.amount);

  final String walletId;
  final String walletLabel;
  final Money amount;
}

/// Ligne d'historique : une transaction du registre et ses métadonnées.
final class HistoryItem {
  const HistoryItem({
    required this.transactionId,
    required this.kind,
    required this.status,
    required this.occurredAt,
    required this.recordedAt,
    required this.postedAt,
    required this.occurredOn,
    required this.movements,
    this.categoryId,
    this.categoryLabel,
    this.note,
    this.refundOf,
    this.corrects,
    this.reversalOf,
    this.reversedBy,
    this.correctedBy,
    this.walletBalanceAfter,
  });

  final String transactionId;
  final TransactionKind kind;
  final String status;
  final DateTime occurredAt;
  final DateTime recordedAt;
  final DateTime postedAt;
  final String? occurredOn;
  final List<WalletMovement> movements;
  final String? categoryId;
  final String? categoryLabel;
  final String? note;
  final String? refundOf;
  final String? corrects;
  final String? reversalOf;
  final String? reversedBy;
  final String? correctedBy;

  /// Solde du portefeuille filtré après cette opération (filtre portefeuille).
  final MoneyAggregate? walletBalanceAfter;

  bool get isCancelled => status == 'REVERSED';
}

/// Filtres de l'historique (US-038). Périodes sur la date civile réelle.
final class HistoryFilter {
  const HistoryFilter({
    this.from,
    this.to,
    this.walletId,
    this.kinds,
    this.categoryId,
    this.uncategorizedOnly = false,
    this.text,
  });

  /// Bornes incluses, AAAA-MM-JJ.
  final String? from;
  final String? to;
  final String? walletId;
  final Set<TransactionKind>? kinds;
  final String? categoryId;
  final bool uncategorizedOnly;
  final String? text;
}

/// Curseur de pagination : position de la dernière ligne lue dans l'ordre
/// (date réelle, date de saisie, identifiant), tous décroissants.
final class HistoryCursor {
  const HistoryCursor(this.occurredAtMs, this.recordedAtMs, this.transactionId);

  final int occurredAtMs;
  final int recordedAtMs;
  final String transactionId;
}

final class HistoryPage {
  const HistoryPage(this.items, this.next);

  final List<HistoryItem> items;

  /// `null` si la dernière page est atteinte.
  final HistoryCursor? next;
}

/// Détail d'une opération, avec ses remboursements liés.
final class OperationDetail {
  const OperationDetail(
    this.item,
    this.refunds,
    this.refundable,
    this.refunded, {
    this.fees,
    this.feesRefunded,
    this.feeRefunds = const [],
  });

  final HistoryItem item;
  final List<HistoryItem> refunds;

  /// Montant remboursable d'une dépense (ligne de charge, hors frais).
  final Money? refundable;

  /// Somme des remboursements actifs.
  final Money? refunded;

  /// Frais de l'opération et somme de leurs remboursements actifs ; `null`
  /// si elle n'a pas de frais remboursables (ADR-101).
  final Money? fees;
  final Money? feesRefunded;
  final List<HistoryItem> feeRefunds;

  Money? get feesRemaining =>
      fees == null || feesRefunded == null ? null : fees! - feesRefunded!;

  Money? get remaining =>
      refundable == null || refunded == null ? null : refundable! - refunded!;
}

/// Trace d'une modification de métadonnée (catégorie ou note), sans effet
/// comptable (ADR-079).
final class MetadataChange {
  const MetadataChange(
    this.field,
    this.oldValue,
    this.newValue,
    this.changedAt,
  );

  /// `CATEGORY` ou `NOTE`. Pour une catégorie, les valeurs sont des
  /// identifiants (libellés résolus par l'interface).
  final String field;
  final String? oldValue;
  final String? newValue;
  final DateTime changedAt;
}
