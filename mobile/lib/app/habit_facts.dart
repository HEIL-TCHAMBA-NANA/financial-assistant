import 'package:financial_assistant/features/budget/application/cycle_repository.dart';
import 'package:financial_assistant/features/budget/application/cycle_service.dart';
import 'package:financial_assistant/features/budget/application/goal_service.dart';
import 'package:financial_assistant/features/budget/application/plan_service.dart';
import 'package:financial_assistant/features/budget/application/statistics_service.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/goal.dart';
import 'package:financial_assistant/features/budget/domain/plan.dart';
import 'package:financial_assistant/features/coach/application/habit_service.dart';
import 'package:financial_assistant/features/coach/domain/habits.dart';
import 'package:financial_assistant/features/coach/infrastructure/sqlite_habit_store.dart';
import 'package:financial_assistant/features/purchases/application/purchase_service.dart';
import 'package:financial_assistant/features/purchases/domain/purchase.dart';

/// Faits des habitudes, lus dans les services de chaque module (ADR-099).
/// N'écrit rien.
final class AppHabitFacts implements HabitFactsSource {
  AppHabitFacts({
    required this._store,
    required this._cycles,
    required this._plans,
    required this._goals,
    required this._statistics,
    required this._purchases,
  });

  final SqliteHabitStore _store;
  final CycleService _cycles;
  final PlanService _plans;
  final GoalService _goals;
  final StatisticsService _statistics;
  final PurchaseService _purchases;

  Future<List<CapUse>> _caps(String ownerId, Cycle cycle) async {
    final r = await _plans.report(ownerId, cycle: cycle);
    final names = {for (final e in r.envelopes) e.id: e.label};
    final categories = {for (final c in r.categories) c.id: c};
    bool essential(PlanProgress p) =>
        categories[p.categoryId]?.essential ?? false;
    return [
      for (final p in r.progress)
        if (p.capMinor case final int cap)
          (
            cycle: cycle,
            id: '${p.envelopeId}:${p.categoryId ?? ''}',
            label: [
              names[p.envelopeId] ?? 'Enveloppe',
              if (p.categoryId != null)
                categories[p.categoryId]?.label ?? 'Catégorie',
            ].join(' › '),
            cap: cap,
            consumed: p.consumed,
            essential: p.categoryId != null
                ? (essential(p) ? p.consumed : BigInt.zero)
                : r.progress
                      .where(
                        (q) => q.envelopeId == p.envelopeId && essential(q),
                      )
                      .fold(BigInt.zero, (t, q) => t + q.consumed),
          ),
    ];
  }

  Future<List<DerogationRecord>> _withdrawals(String ownerId) async => [
    for (final d in await _cycles.derogations(ownerId))
      if (!d.cancelled) d,
  ];

  Future<int> _funded(String ownerId, Cycle cycle, GoalReport goals) async {
    final funded = await _store.fundedEnvelopes(ownerId, cycle);
    return goals.goals
        .where(
          (g) =>
              g.goal.status == GoalStatus.active &&
              funded.contains(g.goal.envelopeId),
        )
        .length;
  }

  @override
  Future<HabitFacts> facts(String ownerId) async {
    final calendar = await _cycles.calendar(ownerId);
    final today = _cycles.today();
    final cycle = calendar.cycleOf(today);
    final previous = calendar.previous(cycle);
    final stats = await _statistics.report(ownerId);
    final goals = await _goals.report(ownerId);
    return HabitFacts(
      today: today,
      cycle: cycle,
      covered: await _store.coveredDays(ownerId),
      wallets: await _store.walletChecks(ownerId),
      caps: [
        for (final c in [cycle, previous, calendar.previous(previous)])
          ...await _caps(ownerId, c),
      ],
      withdrawals: [
        for (final d in await _withdrawals(ownerId))
          (
            on: d.date,
            amount: BigInt.from(d.amountMinor),
            essential: d.essential,
          ),
      ],
      activeGoals: [
        for (final g in goals.goals)
          if (g.goal.status == GoalStatus.active) g.label,
      ],
      fundedGoals: await _funded(ownerId, cycle, goals),
      cycleIncome: stats.cycles.any(
        (c) => c.cycle == cycle && c.income > BigInt.zero,
      ),
      decisions: [
        for (final p in (await _purchases.report(ownerId)).decided)
          if (p.status == PurchaseStatus.confirmed)
            if (p.current.waitUntil case final DateTime end)
              (
                on: CivilDay.parse(CycleService.zone.dateOf(p.current.at)),
                waited: !p.current.at.isBefore(end),
              ),
      ],
    );
  }

  @override
  Future<Cycle> previousCycle(String ownerId) async {
    final calendar = await _cycles.calendar(ownerId);
    return calendar.previous(calendar.cycleOf(_cycles.today()));
  }

  @override
  Future<PeriodFacts> period(
    String ownerId,
    Cycle period, {
    required bool cycle,
  }) async {
    final out = [
      for (final d in await _withdrawals(ownerId))
        if (period.contains(d.date)) d,
    ];
    final withdrawn = out.fold(
      BigInt.zero,
      (t, d) => t + BigInt.from(d.amountMinor),
    );
    if (!cycle) {
      final t = await _statistics.between(ownerId, period);
      return (
        income: t.income,
        expenses: t.expenses,
        withdrawals: out.length,
        withdrawn: withdrawn,
        caps: null,
        fundedGoals: null,
        closed: false,
      );
    }
    // Mêmes chiffres que l'écran Statistiques (AC-082-01).
    final stats = (await _statistics.report(ownerId)).cycles
        .where((c) => c.cycle == period)
        .firstOrNull;
    final caps = await _caps(ownerId, period);
    return (
      income: stats?.income ?? BigInt.zero,
      expenses: stats?.expenses ?? BigInt.zero,
      withdrawals: out.length,
      withdrawn: withdrawn,
      caps: (kept: caps.where((c) => !exceeded(c)).length, total: caps.length),
      fundedGoals: await _funded(ownerId, period, await _goals.report(ownerId)),
      closed: stats?.closed ?? false,
    );
  }
}
