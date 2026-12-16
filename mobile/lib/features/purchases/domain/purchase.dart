import 'package:financial_assistant/features/budget/domain/cycle.dart';

/// Achats envisagés (US-090 à US-095, ADR-098) : des intentions, sans aucun
/// effet sur l'argent (INV-023).
enum PurchaseStatus {
  open('OPEN'),
  postponed('POSTPONED'),
  confirmed('CONFIRMED'),
  abandoned('ABANDONED');

  const PurchaseStatus(this.code);

  final String code;

  static PurchaseStatus fromCode(String c) =>
      values.firstWhere((s) => s.code == c);

  bool get isFinal => this == confirmed || this == abandoned;
}

enum PurchasePriority {
  high(1),
  normal(2),
  low(3);

  const PurchasePriority(this.rank);

  final int rank;

  static PurchasePriority fromRank(int r) =>
      values.firstWhere((p) => p.rank == r);
}

/// Ce que le propriétaire saisit.
final class PurchaseDetails {
  const PurchaseDetails({
    required this.label,
    required this.amountMinor,
    required this.envelopeId,
    this.categoryId,
    this.priority = PurchasePriority.normal,
    this.urgent = false,
  });

  final String label;
  final int amountMinor;
  final String envelopeId;
  final String? categoryId;
  final PurchasePriority priority;
  final bool urgent;
}

final class PurchaseVersion {
  const PurchaseVersion({
    required this.version,
    required this.status,
    required this.details,
    required this.at,
    this.waitUntil,
    this.remindOn,
  });

  final int version;
  final PurchaseStatus status;
  final PurchaseDetails details;
  final DateTime at;

  /// Fin du délai conseillé à cet instant ; `null` : aucun délai.
  final DateTime? waitUntil;

  /// Date choisie pour un report.
  final CivilDay? remindOn;
}

final class Purchase {
  const Purchase({
    required this.id,
    required this.createdAt,
    required this.versions,
  });

  final String id;
  final DateTime createdAt;

  /// De la première à la dernière ; jamais vide.
  final List<PurchaseVersion> versions;

  PurchaseVersion get current => versions.last;
  PurchaseDetails get details => current.details;
  PurchaseStatus get status => current.status;
  bool get isOpen => !status.isFinal;
}

/// Palier : à partir de [from] FCFA, attendre [hours] heures.
typedef DelayTier = ({int from, int hours});

/// Délais de réflexion (DM-17), réglables.
final class ReflectionDelays {
  const ReflectionDelays(this.small, this.medium, this.large);

  static const standard = ReflectionDelays(
    (from: 1000, hours: 12),
    (from: 5001, hours: 24),
    (from: 15001, hours: 72),
  );

  static const maxHours = 720;

  final DelayTier small;
  final DelayTier medium;
  final DelayTier large;

  List<DelayTier> get tiers => [small, medium, large];

  /// Montants croissants, durées jamais décroissantes.
  bool get valid =>
      small.from >= 1 &&
      medium.from > small.from &&
      large.from > medium.from &&
      small.hours >= 0 &&
      medium.hours >= small.hours &&
      large.hours >= medium.hours &&
      large.hours <= maxHours;

  int hoursFor(int amountMinor) => tiers.reversed
      .firstWhere(
        (t) => amountMinor >= t.from,
        orElse: () => (from: 0, hours: 0),
      )
      .hours;

  /// Fin du délai d'un achat saisi à [since] ; `null` : aucun délai.
  DateTime? waitUntil(
    DateTime since,
    PurchaseDetails d, {
    required bool essential,
  }) {
    if (d.urgent || essential) return null;
    final hours = hoursFor(d.amountMinor);
    return hours == 0 ? null : since.add(Duration(hours: hours));
  }
}

/// Situation de l'enveloppe choisie.
typedef PurchaseEnvelope = ({
  String id,
  String label,
  BigInt balance,

  /// Reste du budget prévu du cycle ; `null` : aucun budget prévu.
  BigInt? plannedRemaining,
});

typedef PurchaseCategory = ({String id, String label, bool essential});

enum PurchaseAdvice { notCovered, wait, overPlan, covered }

/// Évaluation d'un achat : règle fixe, jamais un blocage (AC-093-01).
final class PurchaseEvaluation {
  const PurchaseEvaluation({
    required this.details,
    required this.envelope,
    required this.essential,
    required this.waitUntil,
    required this.now,
  });

  final PurchaseDetails details;
  final PurchaseEnvelope envelope;

  /// Catégorie essentielle (DM-04).
  final bool essential;
  final DateTime? waitUntil;
  final DateTime now;

  BigInt get amount => BigInt.from(details.amountMinor);

  /// Part de l'enveloppe utilisée, au pour cent supérieur ; `null` :
  /// enveloppe vide (AC-091-01).
  BigInt? get capacityPercent => envelope.balance > BigInt.zero
      ? (amount * BigInt.from(100) + envelope.balance - BigInt.one) ~/
            envelope.balance
      : null;

  BigInt get remainingAfter => envelope.balance - amount;

  bool get waiting => waitUntil != null && now.isBefore(waitUntil!);

  /// Dépassement du budget prévu ; `null` : aucun budget, ou respecté.
  BigInt? get overPlanBy {
    final left = envelope.plannedRemaining;
    return left == null || amount <= left ? null : amount - left;
  }

  PurchaseAdvice get advice => remainingAfter.isNegative
      ? PurchaseAdvice.notCovered
      : waiting
      ? PurchaseAdvice.wait
      : overPlanBy != null
      ? PurchaseAdvice.overPlan
      : PurchaseAdvice.covered;
}

enum PurchaseErrorCode {
  notFound,
  closed,
  invalidLabel,
  invalidAmount,
  envelopeNotFound,
  categoryNotFound,
  invalidDate,
  invalidDelays,
  idempotencyConflict,
}

final class PurchaseException implements Exception {
  const PurchaseException(this.code);

  final PurchaseErrorCode code;

  @override
  String toString() => 'PurchaseException(${code.name})';
}
