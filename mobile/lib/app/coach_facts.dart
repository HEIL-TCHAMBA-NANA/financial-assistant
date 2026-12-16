import 'package:financial_assistant/core/backup/backup_reminder.dart';
import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/features/budget/application/budget_service.dart';
import 'package:financial_assistant/features/budget/application/cycle_service.dart';
import 'package:financial_assistant/features/budget/application/goal_service.dart';
import 'package:financial_assistant/features/budget/application/plan_service.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/plan.dart';
import 'package:financial_assistant/features/coach/application/alert_service.dart';
import 'package:financial_assistant/features/coach/application/habit_service.dart';
import 'package:financial_assistant/features/coach/domain/alert.dart';
import 'package:financial_assistant/features/coach/domain/habits.dart';
import 'package:financial_assistant/features/planning/application/schedule_service.dart';
import 'package:financial_assistant/features/purchases/application/purchase_service.dart';
import 'package:financial_assistant/features/transactions/application/operations_service.dart';
import 'package:financial_assistant/features/transactions/domain/operation.dart';

/// Faits du coach, lus dans les services de chaque module (ADR-097). Placé
/// dans `app`, seule couche qui connaît tous les modules. N'écrit rien.
final class AppCoachFacts implements CoachFactsSource {
  AppCoachFacts({
    required this._db,
    required this._budget,
    required this._cycles,
    required this._plans,
    required this._goals,
    required this._schedule,
    required this._operations,
    required this._purchases,
    required this._habits,
    DateTime Function()? clock,
  }) : _clock = clock ?? (() => DateTime.now().toUtc());

  final AppDatabase _db;
  final BudgetService _budget;
  final CycleService _cycles;
  final PlanService _plans;
  final GoalService _goals;
  final ScheduleService _schedule;
  final OperationsService _operations;
  final PurchaseService _purchases;
  final HabitService _habits;
  final DateTime Function() _clock;

  @override
  Future<CoachFacts> facts(String ownerId) async {
    final now = _clock();
    final today = CivilDay.parse(CycleService.zone.dateOf(now));
    final o = await _budget.overview(ownerId);
    final plan = await _plans.report(ownerId);
    final cycle = plan.cycle;
    final schedule = await _schedule.report(ownerId, days: dueSoonDays);
    final withdrawals = (await _cycles.derogations(ownerId))
        .where((d) => !d.cancelled && cycle.contains(d.date))
        .toList();
    final purchases = await _purchases.report(ownerId);
    final habits = await _habits.report(ownerId);
    final lastBackup = await lastBackupAt(_db);
    Future<bool> any(HistoryFilter filter) async => (await _operations.history(
      ownerId,
      filter: filter,
      limit: 1,
    )).items.isNotEmpty;
    final names = {for (final e in plan.envelopes) e.id: e.label};
    final categories = {for (final c in plan.categories) c.id: c.label};
    String label(PlanProgress p) => [
      names[p.envelopeId] ?? 'Enveloppe',
      if (p.categoryId != null) categories[p.categoryId] ?? 'Catégorie',
    ].join(' › ');
    return CoachFacts(
      today: today,
      hour: now.toUtc().add(CycleService.zone.offset).hour,
      cycle: cycle,
      hasData: await any(const HistoryFilter()),
      // Une opération aujourd'hui, ou la journée confirmée sans opération.
      recordedToday: habits.todayCovered,
      mismatched: [
        for (final id in o.inconsistentWallets)
          (id: id, label: o.wallets[id]!.label),
      ],
      wallets: [
        for (final MapEntry(:key, :value) in o.balances.entries)
          (id: key, label: o.wallets[key]!.label, balance: value.minor),
      ],
      envelopes: [
        for (final e in o.envelopes)
          (id: e.envelope.id, label: e.envelope.label, balance: e.total.minor),
      ],
      caps: [
        for (final p in plan.alerts)
          (
            id: '${p.envelopeId}:${p.categoryId ?? ''}',
            label: label(p),
            consumed: p.consumed,
            cap: p.capMinor!,
            reached: p.level == AlertLevel.limit,
          ),
      ],
      withdrawals: (
        count: withdrawals.length,
        amount: withdrawals.fold(
          BigInt.zero,
          (t, d) => t + BigInt.from(d.amountMinor).abs(),
        ),
      ),
      tithe: o.tithe.minor,
      closable: await _cycles.closableCycle(ownerId),
      dues: [
        for (final i in [...schedule.late, ...schedule.upcoming])
          (
            id: '${i.origin.name}:${i.route}:${i.label}:${i.expectedMinor}',
            label: i.label,
            incoming: i.incoming,
            on: i.dueOn!,
            amount: BigInt.from(i.expectedMinor!),
            route: i.route,
          ),
      ],
      lateGoals: [
        for (final g in (await _goals.report(ownerId)).goals)
          if (g.late)
            (
              id: g.goal.id,
              label: g.label,
              dueOn: g.goal.settings.dueOn!,
              remaining: g.remaining!,
            ),
      ],
      readyPurchases: [
        for (final p in purchases.open)
          if (purchases.ready(p))
            (
              id: p.id,
              label: p.details.label,
              version: p.current.version,
              amount: BigInt.from(p.details.amountMinor),
            ),
      ],
      habits: (
        level: habits.level,
        slipping: [
          for (final k in habits.commitments.keys)
            if (habits.indicator(k).state == HabitState.watch) k,
        ],
        signals: habits.signals,
        weekDue: habits.weekDue,
        cycleDue: habits.cycleDue,
      ),
      backup: (
        due: backupReminderDue(lastBackup, now),
        days: lastBackup == null
            ? null
            : now.toUtc().difference(lastBackup).inDays,
      ),
    );
  }
}
