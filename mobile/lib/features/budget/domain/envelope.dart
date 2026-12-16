import 'package:financial_assistant/core/money/money.dart';

/// Enveloppes principales de la méthode de référence (FINANCIAL_METHODOLOGY),
/// dans l'ordre stable de répartition des restes (ADR-011).
enum EnvelopeCode {
  savings('SAVINGS', 'Savings', 4000),
  personalUsage('PERSONAL_USAGE', 'Personal Usage', 3000),
  personalHelp('PERSONAL_HELP', 'Personal Help', 1000),
  help('HELP', 'Help', 1000),
  tithe('TITHE', 'Tithe', 1000),

  /// Sous-enveloppe de Savings (RM-018).
  savingsSub('SAVINGS_SUB', 'Sous-enveloppe', 0);

  const EnvelopeCode(this.code, this.defaultLabel, this.defaultBasisPoints);

  final String code;
  final String defaultLabel;
  final int defaultBasisPoints;

  static const main = [savings, personalUsage, personalHelp, help, tithe];

  static EnvelopeCode fromCode(String code) =>
      values.firstWhere((c) => c.code == code);
}

/// Enveloppes du disponible courant (RM-022).
const availableEnvelopes = {
  EnvelopeCode.personalUsage,
  EnvelopeCode.personalHelp,
  EnvelopeCode.help,
};

/// Réserves prévues pour les périodes sans revenu (ADR-096).
const transitionEnvelopeLabel = 'Transition';
const emergencyEnvelopeLabel = 'Urgence';

/// Sous-enveloppes de Savings proposées par défaut (FINANCIAL_METHODOLOGY).
const defaultSavingsSubEnvelopes = [
  transitionEnvelopeLabel,
  emergencyEnvelopeLabel,
  'Certifications',
  'Investissement',
  'Autres',
];

final class Envelope {
  const Envelope({
    required this.id,
    required this.code,
    required this.label,
    required this.sortOrder,
    this.parentId,
    this.archived = false,
  });

  final String id;
  final EnvelopeCode code;
  final String label;
  final int sortOrder;
  final String? parentId;
  final bool archived;

  bool get isMain => code != EnvelopeCode.savingsSub;
}

/// Règle d'une politique : part en points de base d'une enveloppe.
final class AllocationRule {
  const AllocationRule(this.envelope, this.basisPoints);

  final Envelope envelope;
  final int basisPoints;
}

enum RoundingMode {
  largestRemainder('LARGEST_REMAINDER'),

  /// Compensation cumulative (US-144), expérimentale.
  carryRemainders('CARRY_REMAINDERS');

  const RoundingMode(this.code);

  final String code;

  static RoundingMode fromCode(String c) =>
      values.firstWhere((m) => m.code == c);
}

/// Version de politique de répartition (RM-020, INV-019).
final class AllocationPolicy {
  const AllocationPolicy({
    required this.id,
    required this.version,
    required this.rounding,
    required this.rules,
    required this.createdAt,
  });

  final String id;
  final int version;
  final RoundingMode rounding;

  /// Dans l'ordre stable de répartition.
  final List<AllocationRule> rules;
  final DateTime createdAt;
}

/// Position d'une enveloppe (ou non affectée si [envelopeId] est nul) dans
/// un portefeuille : projection des lignes budgétaires.
final class BudgetPosition {
  const BudgetPosition({
    required this.walletId,
    required this.envelopeId,
    required this.amount,
  });

  final String walletId;
  final String? envelopeId;
  final MoneyAggregate amount;
}
