import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/accounting/domain/account.dart';
import 'package:financial_assistant/features/accounting/domain/transaction_kind.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';

/// Dettes et créances (US-069 à US-074, ADR-093).
enum ObligationKind {
  /// Je dois cet argent.
  debt('DEBT', AccountFunction.debt),

  /// On me doit cet argent.
  receivable('RECEIVABLE', AccountFunction.receivable);

  const ObligationKind(this.code, this.function);

  final String code;
  final AccountFunction function;

  static ObligationKind fromCode(String c) =>
      values.firstWhere((k) => k.code == c);
}

enum ObligationRole {
  origin('ORIGIN'),
  payment('PAYMENT'),
  writeOff('WRITE_OFF');

  const ObligationRole(this.code);

  final String code;

  static ObligationRole fromCode(String c) =>
      values.firstWhere((r) => r.code == c);
}

final class Counterparty {
  const Counterparty({required this.id, required this.label});

  final String id;
  final String label;
}

/// Opération d'une dette ou créance, lue dans le registre.
final class ObligationOperation {
  const ObligationOperation({
    required this.transactionId,
    required this.kind,
    required this.role,
    required this.principal,
    required this.charges,
    required this.date,
    required this.cancelled,
  });

  final String transactionId;
  final TransactionKind kind;
  final ObligationRole role;

  /// Montant emprunté, prêté, remboursé ou perdu (positif).
  final Money principal;

  /// Intérêts et frais payés en plus du principal.
  final Money charges;
  final CivilDay date;
  final bool cancelled;
}

enum ObligationStatus { open, settled, writtenOff, cancelled }

final class Obligation {
  const Obligation({
    required this.id,
    required this.kind,
    required this.counterparty,
    required this.accountId,
    required this.operations,
    required this.remaining,
    this.note,
    this.dueOn,
  });

  final String id;
  final ObligationKind kind;
  final Counterparty counterparty;
  final String accountId;
  final String? note;
  final CivilDay? dueOn;

  /// De la plus ancienne à la plus récente, annulées comprises.
  final List<ObligationOperation> operations;

  /// Solde du compte (AC-074-01).
  final Money remaining;

  ObligationOperation get origin =>
      operations.firstWhere((o) => o.role == ObligationRole.origin);

  Money get initial => origin.principal;

  Iterable<ObligationOperation> _active(ObligationRole role) =>
      operations.where((o) => o.role == role && !o.cancelled);

  bool get hasActiveFollowUp =>
      _active(ObligationRole.payment).isNotEmpty ||
      _active(ObligationRole.writeOff).isNotEmpty;

  BigInt get repaid =>
      _active(ObligationRole.payment)
          .fold(BigInt.zero, (t, o) => t + BigInt.from(o.principal.minor));

  /// Dérivé des opérations, jamais stocké.
  ObligationStatus get status => origin.cancelled
      ? ObligationStatus.cancelled
      : remaining.isPositive
      ? ObligationStatus.open
      : _active(ObligationRole.writeOff).isNotEmpty
      ? ObligationStatus.writtenOff
      : ObligationStatus.settled;

  bool get isOpen => status == ObligationStatus.open;

  DueState dueState(CivilDay today) {
    final due = dueOn;
    if (!isOpen || due == null) return DueState.none;
    if (due < today) return DueState.late;
    return due <= today.addDays(reminderDays) ? DueState.soon : DueState.later;
  }

  /// Rappel dans l'application (AC-071-01).
  static const reminderDays = 7;
}

enum DueState { none, later, soon, late }

final class ObligationReport {
  const ObligationReport({required this.items, required this.today});

  final List<Obligation> items;
  final CivilDay today;

  Iterable<Obligation> open(ObligationKind kind) =>
      items.where((o) => o.kind == kind && o.isOpen);

  BigInt total(ObligationKind kind) =>
      open(kind)
          .fold(BigInt.zero, (t, o) => t + BigInt.from(o.remaining.minor));

  int count(DueState state) =>
      items.where((o) => o.dueState(today) == state).length;
}

enum ObligationErrorCode {
  notFound('OBLIGATION_NOT_FOUND'),
  invalidAmount('INVALID_AMOUNT'),
  invalidDueDate('INVALID_DUE_DATE'),
  beforeOrigin('BEFORE_ORIGIN'),
  exceedsRemaining('OBLIGATION_OVERPAID'),
  closed('OBLIGATION_CLOSED'),
  hasPayments('OBLIGATION_HAS_PAYMENTS'),
  operationNotActive('OBLIGATION_OPERATION_NOT_ACTIVE'),
  notReceivable('NOT_RECEIVABLE'),
  duplicateCounterparty('DUPLICATE_COUNTERPARTY'),
  negativeBalanceConfirmationRequired('NEGATIVE_BALANCE_CONFIRMATION_REQUIRED'),
  idempotencyConflict('IDEMPOTENCY_CONFLICT');

  const ObligationErrorCode(this.code);

  final String code;
}

final class ObligationException implements Exception {
  const ObligationException(this.code);

  final ObligationErrorCode code;

  @override
  String toString() => 'ObligationException(${code.code})';
}
