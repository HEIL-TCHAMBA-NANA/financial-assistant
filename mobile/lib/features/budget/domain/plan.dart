import 'package:financial_assistant/features/budget/domain/cycle.dart';

/// Ligne d'un plan de cycle (DM-02) : cible de dépense d'une enveloppe, ou
/// d'une catégorie dans cette enveloppe ([categoryId]). Un plan ne déplace
/// jamais d'argent (INV-007, AC-053-01).
final class PlanLine {
  const PlanLine({
    required this.envelopeId,
    required this.plannedMinor,
    this.categoryId,
    this.capMinor,
  });

  final String envelopeId;

  /// `null` : ligne de l'enveloppe entière.
  final String? categoryId;
  final int plannedMinor;

  /// Plafond facultatif ; l'atteindre alerte, sans jamais bloquer
  /// (INV-042, AC-109-01).
  final int? capMinor;
}

/// Version d'un plan de cycle ; la plus récente fait foi.
final class CyclePlan {
  const CyclePlan({
    required this.cycleStart,
    required this.version,
    required this.lines,
  });

  final CivilDay cycleStart;
  final int version;
  final List<PlanLine> lines;
}

/// Seuils d'alerte des plafonds, en pour cent (DM-03).
final class AlertThresholds {
  const AlertThresholds({required this.warning, required this.limit});

  static const standard = AlertThresholds(warning: 80, limit: 100);

  final int warning;
  final int limit;

  bool get valid => warning >= 1 && warning < limit && limit <= 100;

  AlertLevel levelOf(BigInt consumed, int capMinor) {
    final scaled = consumed * BigInt.from(100);
    final cap = BigInt.from(capMinor);
    if (scaled >= cap * BigInt.from(limit)) return AlertLevel.limit;
    if (scaled >= cap * BigInt.from(warning)) return AlertLevel.warning;
    return AlertLevel.none;
  }
}

enum AlertLevel { none, warning, limit }

/// Catégorie de dépense vue par la planification.
final class PlanCategory {
  const PlanCategory({
    required this.id,
    required this.label,
    required this.essential,
    required this.archived,
  });

  final String id;
  final String label;
  final bool essential;
  final bool archived;
}

/// Suivi d'une ligne : prévu, plafond et consommé.
final class PlanProgress {
  const PlanProgress({
    required this.envelopeId,
    required this.categoryId,
    required this.consumed,
    required this.plannedMinor,
    required this.capMinor,
    required this.level,
  });

  final String envelopeId;
  final String? categoryId;

  /// Dépenses et frais nets des remboursements et annulations ; peut être
  /// négatif si un remboursement concerne une dépense d'un cycle précédent.
  final BigInt consumed;

  /// `null` : dépense sans ligne prévue.
  final int? plannedMinor;
  final int? capMinor;
  final AlertLevel level;

  /// Reste à dépenser sur le prévu (négatif : dépassement).
  BigInt? get remaining =>
      plannedMinor == null ? null : BigInt.from(plannedMinor!) - consumed;
}
