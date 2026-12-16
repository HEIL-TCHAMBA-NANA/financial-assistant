import 'package:financial_assistant/features/budget/domain/cycle.dart';

/// Effet net d'une opération sur la trésorerie, tous portefeuilles
/// confondus. Une annulation porte le type de l'opération annulée et le
/// montant opposé ; un transfert ne laisse que ses frais.
final class CashFact {
  const CashFact({
    required this.kind,
    required this.minor,
    required this.date,
    required this.recordedAt,
    this.categoryId,
  });

  final CashKind kind;
  final int minor;
  final CivilDay date;
  final DateTime recordedAt;
  final String? categoryId;
}

enum CashKind {
  income,

  /// Dépenses, remboursements de dépense et frais.
  expense,

  /// Frais de transfert et frais isolés (dépense sans catégorie).
  fee,

  /// Ajustement de rapprochement : ni revenu, ni dépense.
  adjustment,

  /// Ouverture d'un portefeuille : ni revenu, ni dépense (AC-084-01).
  opening,

  /// Principal d'une dette ou d'un prêt : ni revenu, ni dépense (ADR-093).
  obligation,
}

/// Argent entré dans Savings ou sorti de Savings.
final class SavingsFact {
  const SavingsFact({
    required this.origin,
    required this.minor,
    required this.date,
    required this.recordedAt,
    this.sweepOf,
  });

  final SavingsOrigin origin;
  final int minor;
  final CivilDay date;
  final DateTime recordedAt;

  /// Cycle clôturé dont ce montant est le report.
  final CivilDay? sweepOf;
}

enum SavingsOrigin {
  /// Répartition d'un revenu, répartition alternative comprise.
  income,

  /// Dépense, remboursement ou frais payés par Savings.
  spending,

  /// Report du reste d'un cycle clôturé : argent ancien.
  carry,
}

/// Clé d'une ligne de dépense par catégorie.
sealed class SpendingKey {
  const SpendingKey();
}

final class CategorySpending extends SpendingKey {
  const CategorySpending(this.categoryId);

  final String categoryId;

  @override
  bool operator ==(Object other) =>
      other is CategorySpending && other.categoryId == categoryId;

  @override
  int get hashCode => categoryId.hashCode;
}

/// Dépense sans catégorie.
final class UnclassifiedSpending extends SpendingKey {
  const UnclassifiedSpending();
}

final class FeeSpending extends SpendingKey {
  const FeeSpending();
}

/// Statistiques d'un cycle, entièrement calculées depuis les registres.
/// Nettes des annulations et des remboursements.
final class CycleStats {
  const CycleStats({
    required this.cycle,
    required this.complete,
    required this.closed,
    required this.income,
    required this.byCategory,
    required this.adjustments,
    required this.openings,
    required this.obligations,
    required this.savingsFromIncome,
    required this.savingsSpending,
    required this.savingsCarry,
    required this.essential,
    required this.policyVersions,
    required this.planVersion,
  });

  final Cycle cycle;

  /// Terminé. Sinon : en cours, donc non comparable à un cycle entier.
  final bool complete;
  final bool closed;
  final BigInt income;
  final Map<SpendingKey, BigInt> byCategory;
  final BigInt adjustments;
  final BigInt openings;

  /// Principal emprunté, prêté et remboursé, net.
  final BigInt obligations;
  final BigInt savingsFromIncome;

  /// Entrées moins sorties externes de Savings, hors revenus (négatif :
  /// Savings a payé des dépenses).
  final BigInt savingsSpending;
  final BigInt savingsCarry;

  /// Part des dépenses en catégories essentielles.
  final BigInt essential;

  /// Versions de la politique appliquées aux revenus du cycle (AC-088-01).
  final List<int> policyVersions;
  final int? planVersion;

  /// Somme des catégories, par construction (AC-083-01).
  BigInt get expenses => byCategory.values.fold(BigInt.zero, (t, v) => t + v);

  /// Épargne économique : revenus moins dépenses.
  BigInt get result => income - expenses;

  /// Variation de trésorerie du cycle.
  BigInt get treasuryChange => result + adjustments + openings + obligations;

  /// Part des revenus affectée à Savings.
  Rate? get savingsAllocationRate => Rate.of(savingsFromIncome, income);

  /// Taux net de Savings : après ce que Savings a payé, hors reports.
  Rate? get savingsNetRate =>
      Rate.of(savingsFromIncome + savingsSpending, income);

  Rate? get economicRate => Rate.of(result, income);
}

/// Taux en dixièmes de pour cent, tronqué vers zéro. Jamais de flottant.
final class Rate {
  const Rate._(this.permille);

  /// `null` : indéterminé, sans revenu (AC-085-01).
  static Rate? of(BigInt part, BigInt whole) =>
      whole <= BigInt.zero ? null : Rate._(part * BigInt.from(1000) ~/ whole);

  final BigInt permille;
}
