import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/statistics.dart';

/// Objectifs et fonds d'urgence (US-061 à US-068, ADR-095).
enum GoalKind {
  goal('GOAL'),
  emergency('EMERGENCY');

  const GoalKind(this.code);

  final String code;

  static GoalKind fromCode(String c) => values.firstWhere((k) => k.code == c);
}

enum GoalStatus {
  active('ACTIVE'),
  suspended('SUSPENDED'),
  closed('CLOSED');

  const GoalStatus(this.code);

  final String code;

  static GoalStatus fromCode(String c) => values.firstWhere((s) => s.code == c);
}

enum GoalPriority {
  high(1),
  normal(2),
  low(3);

  const GoalPriority(this.rank);

  final int rank;

  static GoalPriority fromRank(int r) => values.firstWhere((p) => p.rank == r);
}

/// Ce que le propriétaire choisit. Objectif : [targetMinor] facultatif.
/// Fonds d'urgence : [months], et [monthlyMinor] s'il préfère son propre
/// montant à la moyenne calculée.
final class GoalSettings {
  const GoalSettings({
    required this.label,
    this.targetMinor,
    this.months,
    this.monthlyMinor,
    this.dueOn,
    this.priority = GoalPriority.normal,
  });

  static const defaultMonths = 3;
  static const maxMonths = 24;

  final String label;
  final int? targetMinor;
  final int? months;
  final int? monthlyMinor;
  final CivilDay? dueOn;
  final GoalPriority priority;
}

/// État enregistré d'un objectif à un instant.
final class GoalVersion {
  const GoalVersion({
    required this.version,
    required this.status,
    required this.settings,
    required this.reserved,
    required this.at,
  });

  final int version;
  final GoalStatus status;
  final GoalSettings settings;

  /// Argent réservé constaté ce jour-là (historique seulement).
  final BigInt reserved;
  final DateTime at;
}

final class Goal {
  const Goal({
    required this.id,
    required this.kind,
    required this.envelopeId,
    required this.versions,
  });

  final String id;
  final GoalKind kind;
  final String envelopeId;

  /// De la première à la dernière ; jamais vide.
  final List<GoalVersion> versions;

  GoalVersion get current => versions.last;
  GoalSettings get settings => current.settings;
  GoalStatus get status => current.status;
  bool get isOpen => status != GoalStatus.closed;
}

/// Dépenses essentielles d'un mois, et leur origine.
final class MonthlyNeeds {
  const MonthlyNeeds._(this.minor, this.cycles);

  const MonthlyNeeds.chosen(BigInt minor) : this._(minor, 0);

  static const maxCycles = 3;

  /// Moyenne, arrondie au franc supérieur, des derniers cycles terminés qui
  /// ont des dépenses essentielles. Le premier cycle enregistré, souvent
  /// incomplet, est écarté. `null` : données insuffisantes.
  static MonthlyNeeds? observed(List<CycleStats> history) {
    final used = history
        .skip(1)
        .where((c) => c.complete && c.essential > BigInt.zero)
        .toList()
        .reversed
        .take(maxCycles)
        .toList();
    if (used.isEmpty) return null;
    final total = used.fold(BigInt.zero, (t, c) => t + c.essential);
    return MonthlyNeeds._(
      ceilDiv(total, BigInt.from(used.length)),
      used.length,
    );
  }

  final BigInt minor;

  /// Cycles de la moyenne ; 0 : montant choisi par le propriétaire.
  final int cycles;
}

/// Division de positifs, arrondie à l'entier supérieur.
BigInt ceilDiv(BigInt a, BigInt b) => (a + b - BigInt.one) ~/ b;

/// Objectif et ses valeurs calculées ; rien n'est stocké.
final class GoalView {
  const GoalView({
    required this.goal,
    required this.label,
    required this.reserved,
    required this.target,
    required this.needs,
    required this.late,
    required this.cyclesLeft,
    required this.fundingCycles,
  });

  final Goal goal;

  /// Nom actuel de la sous-enveloppe ; nom à la clôture sinon.
  final String label;

  /// Position de la sous-enveloppe ; à la clôture pour un objectif clos.
  final BigInt reserved;

  /// `null` : inconnue, donc progression indéterminée.
  final BigInt? target;

  /// Fonds d'urgence : base de la cible, si elle est connue.
  final MonthlyNeeds? needs;

  /// Échéance passée sans atteindre la cible (EF-064).
  final bool late;

  /// Cycles jusqu'à l'échéance, celui en cours compris ; `null` sans objet.
  final int? cyclesLeft;

  /// Les mêmes, sans les cycles connus sans revenu (AC-066-01).
  final int? fundingCycles;

  Rate? get progress => target == null
      ? null
      : Rate.of(reserved.isNegative ? BigInt.zero : reserved, target!);

  bool get reached => target != null && reserved >= target!;

  BigInt? get remaining => target == null
      ? null
      : reached
      ? BigInt.zero
      : target! - reserved;

  /// Il manque de l'argent et aucun revenu n'est prévu avant l'échéance.
  bool get noIncomeBeforeDue =>
      fundingCycles == 0 && (remaining ?? BigInt.zero) > BigInt.zero;

  /// À réserver à chaque cycle avec revenu pour tenir l'échéance.
  BigInt? get perCycle {
    final left = fundingCycles;
    final rest = remaining;
    return left == null || left == 0 || rest == null || rest == BigInt.zero
        ? null
        : ceilDiv(rest, BigInt.from(left));
  }
}
