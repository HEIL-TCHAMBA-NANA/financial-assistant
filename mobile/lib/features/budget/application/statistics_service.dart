import 'package:financial_assistant/features/budget/application/cycle_repository.dart';
import 'package:financial_assistant/features/budget/application/cycle_service.dart';
import 'package:financial_assistant/features/budget/application/plan_repository.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/cycle_ledger.dart';
import 'package:financial_assistant/features/budget/domain/plan.dart';
import 'package:financial_assistant/features/budget/domain/statistics.dart';

typedef PolicyFact = ({CivilDay date, DateTime recordedAt, int version});

abstract interface class StatisticsRepository {
  Future<List<CashFact>> cashFacts(String ownerId);

  Future<List<SavingsFact>> savingsFacts(String ownerId);

  /// Politique appliquée à chaque revenu réparti.
  Future<List<PolicyFact>> policyFacts(String ownerId);
}

/// Statistiques et rapports par cycle (V0.3 lot 3, ADR-092). Lecture seule :
/// rien n'est stocké, tout se recalcule depuis les registres.
final class StatisticsService {
  StatisticsService({
    required this._stats,
    required this._cycles,
    required this._plans,
    DateTime Function()? clock,
  }) : _clock = clock ?? (() => DateTime.now().toUtc());

  final StatisticsRepository _stats;
  final CycleRepository _cycles;
  final PlanRepository _plans;
  final DateTime Function() _clock;

  /// Revenus et dépenses datés de [period], frais compris.
  Future<({BigInt income, BigInt expenses})> between(
    String ownerId,
    Cycle period,
  ) async {
    var income = BigInt.zero;
    var expenses = BigInt.zero;
    for (final f in await _stats.cashFacts(ownerId)) {
      if (!period.contains(f.date)) continue;
      switch (f.kind) {
        case CashKind.income:
          income += BigInt.from(f.minor);
        case CashKind.expense || CashKind.fee:
          expenses -= BigInt.from(f.minor);
        case CashKind.adjustment || CashKind.opening || CashKind.obligation:
          break;
      }
    }
    return (income: income, expenses: expenses);
  }

  /// Cycles du premier mouvement au cycle en cours, dans l'ordre.
  Future<StatisticsReport> report(String ownerId) async {
    final settings = await _cycles.settings(ownerId);
    final calendar = CycleCalendar(
      settings.isEmpty ? [CycleCalendar.defaultSetting] : settings,
    );
    final closures = await _cycles.closures(ownerId);
    final ledger = CycleLedger(calendar, closures, const []);
    // Même rattachement que le bilan de cycle (D-3).
    Cycle cycleOf(CivilDay date, DateTime recordedAt, [CivilDay? sweepOf]) =>
        ledger.attributed(
          LineFact(
            movementId: '',
            kind: '',
            walletId: '',
            envelopeId: null,
            minor: 0,
            date: date,
            recordedAt: recordedAt,
            sweepOf: sweepOf,
          ),
        );
    final today = CivilDay.parse(CycleService.zone.dateOf(_clock()));
    final current = calendar.cycleOf(today);
    final categories = await _plans.expenseCategories(ownerId);
    final essentials = {
      for (final c in categories)
        if (c.essential) c.id,
    };

    final cash = <Cycle, List<CashFact>>{};
    for (final f in await _stats.cashFacts(ownerId)) {
      (cash[cycleOf(f.date, f.recordedAt)] ??= []).add(f);
    }
    final savings = <Cycle, List<SavingsFact>>{};
    for (final f in await _stats.savingsFacts(ownerId)) {
      (savings[cycleOf(f.date, f.recordedAt, f.sweepOf)] ??= []).add(f);
    }
    final versions = <Cycle, Set<int>>{};
    for (final f in await _stats.policyFacts(ownerId)) {
      (versions[cycleOf(f.date, f.recordedAt)] ??= {}).add(f.version);
    }

    var first = current;
    var last = current;
    for (final c in [...cash.keys, ...savings.keys]) {
      if (c.start < first.start) first = c;
      if (c.start > last.start) last = c;
    }
    final planVersions = await _plans.planVersions(ownerId);
    final out = <CycleStats>[];
    for (var c = first; c.start <= last.start; c = calendar.next(c)) {
      BigInt total(Iterable<int> l) =>
          l.fold(BigInt.zero, (t, v) => t + BigInt.from(v));
      final facts = cash[c] ?? const <CashFact>[];
      BigInt ofKind(CashKind k) =>
          total(facts.where((f) => f.kind == k).map((f) => f.minor));
      BigInt saved(SavingsOrigin o) => total(
        (savings[c] ?? const <SavingsFact>[])
            .where((f) => f.origin == o)
            .map((f) => f.minor),
      );
      final byCategory = <SpendingKey, BigInt>{};
      for (final f in facts) {
        final SpendingKey key;
        switch (f.kind) {
          case CashKind.expense:
            key = f.categoryId == null
                ? const UnclassifiedSpending()
                : CategorySpending(f.categoryId!);
          case CashKind.fee:
            key = const FeeSpending();
          case CashKind.income ||
              CashKind.adjustment ||
              CashKind.opening ||
              CashKind.obligation:
            continue;
        }
        byCategory[key] =
            (byCategory[key] ?? BigInt.zero) - BigInt.from(f.minor);
      }
      byCategory.removeWhere((_, v) => v == BigInt.zero);
      out.add(
        CycleStats(
          cycle: c,
          complete: c.end < today,
          closed: closures.any((k) => k.cycle == c),
          income: ofKind(CashKind.income),
          byCategory: byCategory,
          adjustments: ofKind(CashKind.adjustment),
          openings: ofKind(CashKind.opening),
          obligations: ofKind(CashKind.obligation),
          savingsFromIncome: saved(SavingsOrigin.income),
          savingsSpending: saved(SavingsOrigin.spending),
          savingsCarry: saved(SavingsOrigin.carry),
          essential: [
            for (final MapEntry(:key, :value) in byCategory.entries)
              if (key is CategorySpending &&
                  essentials.contains(key.categoryId))
                value,
          ].fold(BigInt.zero, (t, v) => t + v),
          policyVersions: [...?versions[c]]..sort(),
          planVersion: planVersions[c.start],
        ),
      );
    }
    return StatisticsReport(
      cycles: out,
      current: current,
      categories: categories,
    );
  }
}

final class StatisticsReport {
  const StatisticsReport({
    required this.cycles,
    required this.current,
    required this.categories,
  });

  /// Du plus ancien au plus récent ; jamais vide.
  final List<CycleStats> cycles;
  final Cycle current;
  final List<PlanCategory> categories;

  int indexOf(Cycle c) => cycles.indexWhere((s) => s.cycle == c);
}
