import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/goal.dart';
import 'package:financial_assistant/features/budget/domain/income_outlook.dart';

/// Dettes et créances ouvertes, fournies par leur module.
typedef ObligationTotals = ({
  BigInt debts,
  BigInt receivables,

  /// Part des créances dont l'échéance est passée.
  BigInt lateReceivables,
});

abstract interface class ObligationTotalsLookup {
  Future<ObligationTotals> totals(String ownerId);
}

/// Patrimoine net simple (US-086) : ni biens ni investissements.
final class NetWorth {
  const NetWorth({required this.treasury, required this.obligations});

  final BigInt treasury;
  final ObligationTotals obligations;

  BigInt get total => treasury + obligations.receivables - obligations.debts;
}

/// Position des enveloppes, triée par usage possible sans revenu.
final class Reserves {
  const Reserves({
    required this.available,
    required this.transition,
    required this.emergency,
    required this.otherSavings,
    required this.tithe,
    required this.unassigned,
  });

  /// Disponible courant (RM-022).
  final BigInt available;

  /// Sous-enveloppes protégées mobilisables ; `null` : introuvable.
  final BigInt? transition;
  final BigInt? emergency;

  /// Exclus de [mobilizable].
  final BigInt otherSavings;
  final BigInt tithe;
  final BigInt unassigned;

  BigInt get mobilizable =>
      available + (transition ?? BigInt.zero) + (emergency ?? BigInt.zero);
}

enum ScenarioKind { normal, late, stop }

/// Résultat d'un scénario. [runsOutIn] `null` : l'argent suffit sur tout
/// l'horizon.
typedef Scenario = ({ScenarioKind kind, Cycle? runsOutIn, BigInt missing});

/// Fonds de transition (FINANCIAL_ALGORITHMS §6).
final class TransitionPlan {
  const TransitionPlan({
    required this.months,
    required this.target,
    required this.missing,
    required this.fundingCycles,
  });

  /// Cycles sans revenu ; `null` : inconnus.
  final int? months;
  final BigInt? target;
  final BigInt? missing;

  /// Cycles avec revenu avant la période ; `null` : début inconnu.
  final int? fundingCycles;

  /// Plus aucun revenu pour combler le manque.
  bool get alert =>
      fundingCycles == 0 && missing != null && missing! > BigInt.zero;

  BigInt? get perCycle {
    final (rest, cycles) = (missing, fundingCycles);
    if (rest == null) return null;
    if (rest == BigInt.zero) return rest;
    return cycles == null || cycles == 0
        ? null
        : ceilDiv(rest, BigInt.from(cycles));
  }
}

/// Autonomie, période sans revenu, scénarios et patrimoine (ADR-096).
/// Calculs seulement : rien n'est stocké.
final class AutonomyReport {
  const AutonomyReport({
    required this.today,
    required this.needs,
    required this.reserves,
    required this.outlook,
    required this.incomeBasisPoints,
    required this.netWorth,
  });

  static const horizon = 24;
  static const maxMonths = 12;
  static const maxDelay = 6;

  final CivilDay today;

  /// Dépenses essentielles d'un mois ; `null` : inconnues.
  final MonthlyNeeds? needs;
  final Reserves reserves;

  /// Les [horizon] prochains cycles, celui en cours d'abord.
  final List<CycleOutlook> outlook;

  /// Part d'un revenu qui rejoint le disponible courant.
  final int incomeBasisPoints;
  final NetWorth netWorth;

  /// Autonomie en dixièmes de mois ; `null` : indéterminée.
  BigInt? get tenthsOfMonth => needs == null
      ? null
      : reserves.mobilizable.isNegative
      ? BigInt.zero
      : reserves.mobilizable * BigInt.from(10) ~/ needs!.minor;

  /// Première période sans revenu : rang dans [outlook] et durée.
  ({int start, int length})? get gap {
    final start = outlook.indexWhere((c) => c.signal == IncomeSignal.none);
    if (start < 0) return null;
    return (
      start: start,
      length: outlook
          .skip(start)
          .takeWhile((c) => c.signal == IncomeSignal.none)
          .length,
    );
  }

  /// Des revenus sans montant enregistré comptent pour zéro.
  bool get hasUnknownIncome => outlook.any(
    (c) =>
        c.upcoming == BigInt.zero &&
        (c.signal == IncomeSignal.possible || c.signal == IncomeSignal.unknown),
  );

  /// [months] : durée choisie, sinon celle de [gap].
  TransitionPlan transition({int? months}) {
    final g = gap;
    final n = months ?? g?.length;
    final target = n == null || needs == null
        ? null
        : needs!.minor * BigInt.from(n);
    final rest = target == null
        ? null
        : target - (reserves.transition ?? BigInt.zero);
    return TransitionPlan(
      months: n,
      target: target,
      missing: rest == null || !rest.isNegative ? rest : BigInt.zero,
      fundingCycles: g == null
          ? null
          : outlook.take(g.start).where((c) => c.mayBringIncome).length,
    );
  }

  /// `null` : dépenses essentielles inconnues. [delay] : cycles de retard
  /// de la reprise tardive.
  Scenario? scenario(ScenarioKind kind, {int delay = 1}) {
    if (needs == null) return null;
    final g = gap;
    final resume = g == null ? 1 : g.start + g.length;
    var balance = reserves.mobilizable;
    for (final (i, c) in outlook.indexed) {
      final arrives = switch (kind) {
        ScenarioKind.normal => true,
        ScenarioKind.late => i < resume || i >= resume + delay,
        ScenarioKind.stop => false,
      };
      if (arrives) {
        balance +=
            c.upcoming * BigInt.from(incomeBasisPoints) ~/ BigInt.from(10000);
      }
      balance -= i == 0 ? _restOfCycle(c.cycle) : needs!.minor;
      if (balance.isNegative) {
        return (kind: kind, runsOutIn: c.cycle, missing: -balance);
      }
    }
    return (kind: kind, runsOutIn: null, missing: BigInt.zero);
  }

  BigInt _restOfCycle(Cycle c) {
    var total = 0;
    var left = 0;
    for (var d = c.start; d <= c.end; d = d.addDays(1)) {
      total++;
      if (d >= today) left++;
    }
    return ceilDiv(needs!.minor * BigInt.from(left), BigInt.from(total));
  }
}
