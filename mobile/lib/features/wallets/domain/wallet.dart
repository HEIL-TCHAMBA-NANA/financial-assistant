import 'package:financial_assistant/core/money/money.dart';

/// Types de portefeuilles validés le 6 décembre 2026 (ADR-072).
enum WalletType {
  cash('CASH', 'Espèces'),
  mobileMoney('MOBILE_MONEY', 'Mobile Money'),
  prepaidCard('PREPAID_CARD', 'Carte prépayée (solde propre)'),
  bankAccount('BANK_ACCOUNT', 'Compte bancaire'),
  other('OTHER', 'Autre');

  const WalletType(this.code, this.label);

  final String code;
  final String label;

  static WalletType fromCode(String code) =>
      values.firstWhere((t) => t.code == code);
}

/// Politique de solde. V0.1 : NON_NEGATIVE pour tous les types ; aucun
/// découvert géré (ADR-072).
enum BalancePolicy {
  nonNegative('NON_NEGATIVE');

  const BalancePolicy(this.code);

  final String code;

  static BalancePolicy fromCode(String code) =>
      values.firstWhere((p) => p.code == code);
}

/// Emplacement réel d'argent, relié 1–1 à un compte WALLET du registre.
/// Aucun solde n'est porté ici : il est toujours lu dans le registre.
final class Wallet {
  const Wallet({
    required this.id,
    required this.ownerId,
    required this.accountId,
    required this.label,
    required this.type,
    required this.currency,
    this.policy = BalancePolicy.nonNegative,
    this.archived = false,
  });

  final String id;
  final String ownerId;
  final String accountId;
  final String label;
  final WalletType type;
  final Currency currency;
  final BalancePolicy policy;

  /// État lu sur le compte (source unique : `accounts.archived_at`).
  final bool archived;
}

/// Instrument d'accès au solde d'un portefeuille existant : ni compte, ni
/// solde, aucun numéro, CVV, PIN ni secret (ADR-073).
enum InstrumentKind {
  debitCard('DEBIT_CARD', 'Carte de débit'),
  prepaidLinkedCard('PREPAID_LINKED_CARD', 'Carte prépayée liée'),
  virtualCard('VIRTUAL_CARD', 'Carte virtuelle'),
  other('OTHER', 'Autre');

  const InstrumentKind(this.code, this.label);

  final String code;
  final String label;

  static InstrumentKind fromCode(String code) =>
      values.firstWhere((k) => k.code == code);
}

final class AccessInstrument {
  const AccessInstrument({
    required this.id,
    required this.walletId,
    required this.kind,
    required this.label,
    required this.active,
    required this.createdAt,
  });

  final String id;
  final String walletId;
  final InstrumentKind kind;
  final String label;
  final bool active;
  final DateTime createdAt;
}

enum ReconciliationStatus {
  matched('MATCHED'),
  difference('DIFFERENCE'),
  adjusted('ADJUSTED');

  const ReconciliationStatus(this.code);

  final String code;

  static ReconciliationStatus fromCode(String code) =>
      values.firstWhere((s) => s.code == code);
}

/// Motif obligatoire d'un ajustement (US-030).
enum AdjustmentReason {
  unidentifiedOmission(
    'UNIDENTIFIED_OMISSION',
    'Opération oubliée non retrouvée',
  ),
  countingError('COUNTING_ERROR', 'Erreur de comptage'),
  undetailedFees('UNDETAILED_FEES', 'Frais non détaillés'),
  other('OTHER', 'Autre motif');

  const AdjustmentReason(this.code, this.label);

  final String code;
  final String label;

  static AdjustmentReason fromCode(String code) =>
      values.firstWhere((r) => r.code == code);
}

final class Reconciliation {
  const Reconciliation({
    required this.id,
    required this.walletId,
    required this.observed,
    required this.expected,
    required this.ledgerMarker,
    required this.checkedAt,
    required this.status,
    this.reason,
    this.note,
    this.adjustmentTransactionId,
  });

  final String id;
  final String walletId;
  final Money observed;
  final Money expected;
  final int ledgerMarker;
  final DateTime checkedAt;
  final ReconciliationStatus status;
  final AdjustmentReason? reason;
  final String? note;
  final String? adjustmentTransactionId;

  /// Écart observé − attendu (|écart| ≤ 2·10^15 : agrégat exact).
  MoneyAggregate get difference =>
      MoneyAggregate.of(observed) - MoneyAggregate.of(expected);
}

/// Mode de prise en charge des frais d'un transfert (ADR-074).
enum TransferFeeMode {
  /// La source paie montant + frais ; la destination reçoit le montant.
  addedAtSource('ADDED_AT_SOURCE'),

  /// La source paie le montant ; la destination reçoit montant − frais.
  deductedAtDestination('DEDUCTED_AT_DESTINATION');

  const TransferFeeMode(this.code);

  final String code;
}

enum WalletStatusAction { archived, reactivated }

final class WalletStatusEvent {
  const WalletStatusEvent(this.action, this.occurredAt);

  final WalletStatusAction action;
  final DateTime occurredAt;
}

/// Changement de libellé (MNT-002) : sans effet comptable, tracé et
/// inaltérable.
final class WalletLabelChange {
  const WalletLabelChange(this.oldLabel, this.newLabel, this.changedAt);

  final String oldLabel;
  final String newLabel;
  final DateTime changedAt;
}
