import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_ledger.dart';
import 'package:financial_assistant/features/accounting/domain/canonical_payload.dart';
import 'package:financial_assistant/features/budget/application/budget_command.dart';
import 'package:financial_assistant/features/budget/application/budget_repository.dart';
import 'package:financial_assistant/features/budget/application/budget_service.dart';
import 'package:financial_assistant/features/budget/application/cycle_service.dart';
import 'package:financial_assistant/features/budget/application/goal_repository.dart';
import 'package:financial_assistant/features/budget/application/statistics_service.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/budget/domain/goal.dart';
import 'package:financial_assistant/features/budget/domain/income_outlook.dart';

/// Objectifs et fonds d'urgence (V0.4 lot 3, ADR-095). L'argent réservé est
/// toujours lu dans le registre budgétaire ; seul [reserve] en déplace.
final class GoalService {
  GoalService({
    required this._goals,
    required this._budget,
    required this._envelopes,
    required this._stats,
    required this._incomes,
    required this._ledger,
    required UnitOfWork unitOfWork,
    DateTime Function()? clock,
  }) : _uow = unitOfWork,
       _clock = clock ?? (() => DateTime.now().toUtc());

  final GoalRepository _goals;
  final BudgetRepository _budget;
  final BudgetService _envelopes;
  final StatisticsService _stats;
  final IncomeOutlookSource _incomes;
  final AccountingLedger _ledger;
  final UnitOfWork _uow;
  final DateTime Function() _clock;

  static const maxYearsAhead = 30;

  CivilDay _today() => CivilDay.parse(CycleService.zone.dateOf(_clock()));

  static Never _refuse(BudgetErrorCode code) => throw BudgetException(code);

  Future<GoalReport> report(String ownerId) async {
    final today = _today();
    final goals = await _goals.goals(ownerId);
    final reserved = await _reserved(ownerId);
    final envelopes = await _budget.envelopes(ownerId);
    final labels = {for (final e in envelopes) e.id: e.label};
    final observed = MonthlyNeeds.observed(
      (await _stats.report(ownerId)).cycles,
    );
    CivilDay? dueOf(Goal g) {
      final due = g.status == GoalStatus.active ? g.settings.dueOn : null;
      return due == null || due < today ? null : due;
    }

    final outlook = await _incomes.outlook(
      ownerId,
      to: goals.map(dueOf).nonNulls.fold(today, (max, d) => d > max ? d : max),
    );
    GoalView view(Goal g) {
      final s = g.settings;
      final needs = g.kind == GoalKind.goal
          ? null
          : s.monthlyMinor == null
          ? observed
          : MonthlyNeeds.chosen(BigInt.from(s.monthlyMinor!));
      final target = g.kind == GoalKind.goal
          ? (s.targetMinor == null ? null : BigInt.from(s.targetMinor!))
          : needs == null
          ? null
          : needs.minor * BigInt.from(s.months!);
      final money = g.isOpen
          ? reserved[g.envelopeId] ?? BigInt.zero
          : g.current.reserved;
      final due = g.status == GoalStatus.active ? s.dueOn : null;
      final left = switch (dueOf(g)) {
        final d? => outlook.until(d),
        null => null,
      };
      return GoalView(
        goal: g,
        label: g.isOpen ? labels[g.envelopeId]! : s.label,
        reserved: money,
        target: target,
        needs: needs,
        late: due != null && due < today && target != null && money < target,
        cyclesLeft: left?.length,
        fundingCycles: left?.where((c) => c.signal != IncomeSignal.none).length,
      );
    }

    int due(GoalView a, GoalView b) {
      final (x, y) = (a.goal.settings.dueOn, b.goal.settings.dueOn);
      if (x == null || y == null) {
        return (x == null ? 1 : 0) - (y == null ? 1 : 0);
      }
      return x.compareTo(y);
    }

    final taken = {
      for (final g in goals)
        if (g.isOpen) g.envelopeId,
    };
    return GoalReport(
      today: today,
      goals: [for (final g in goals) view(g)]
        ..sort((a, b) {
          for (final c in [
            a.goal.status.index - b.goal.status.index,
            b.goal.kind.index - a.goal.kind.index,
            a.goal.settings.priority.rank - b.goal.settings.priority.rank,
            due(a, b),
            a.label.compareTo(b.label),
          ]) {
            if (c != 0) return c;
          }
          return a.goal.id.compareTo(b.goal.id);
        }),
      observedNeeds: observed,
      freeEnvelopes: [
        for (final e in envelopes)
          if (!e.isMain && !e.archived && !taken.contains(e.id)) e,
      ],
    );
  }

  Future<Map<String, BigInt>> _reserved(String ownerId) async {
    final out = <String, BigInt>{};
    for (final p in await _budget.positions(ownerId)) {
      final id = p.envelopeId;
      if (id != null) out[id] = (out[id] ?? BigInt.zero) + p.minor;
    }
    return out;
  }

  /// Crée un objectif dans une nouvelle sous-enveloppe, ou dans
  /// [envelopeId], qui prend alors le nom choisi.
  Future<String> create({
    required String ownerId,
    required String idempotencyKey,
    required GoalKind kind,
    required GoalSettings settings,
    String? envelopeId,
  }) => _run(
    ownerId,
    idempotencyKey,
    'create_goal',
    {'kind': kind.code, 'envelope_id': envelopeId ?? '', ..._payload(settings)},
    () async {
      _check(kind, settings, null);
      final open = (await _goals.goals(ownerId)).where((g) => g.isOpen);
      if (kind == GoalKind.emergency &&
          open.any((g) => g.kind == GoalKind.emergency)) {
        _refuse(BudgetErrorCode.emergencyGoalExists);
      }
      final String envelope;
      if (envelopeId == null) {
        envelope = await _envelopes.addSavingsSubEnvelope(
          ownerId: ownerId,
          idempotencyKey: 'goal:$idempotencyKey:env',
          label: settings.label,
        );
      } else {
        final e = await _budget.envelope(ownerId, envelopeId);
        if (e == null || e.isMain || e.archived) {
          _refuse(BudgetErrorCode.envelopeNotFound);
        }
        if (open.any((g) => g.envelopeId == envelopeId)) {
          _refuse(BudgetErrorCode.goalEnvelopeTaken);
        }
        await _rename(ownerId, idempotencyKey, e, settings.label);
        envelope = envelopeId;
      }
      final id = await _goals.insertGoal(
        ownerId: ownerId,
        kind: kind,
        envelopeId: envelope,
        at: _clock(),
      );
      await _version(ownerId, id, envelope, 1, GoalStatus.active, settings);
      return id;
    },
  );

  /// Nouvelle version ; l'historique garde les précédentes (AC-067-01).
  Future<void> update({
    required String ownerId,
    required String idempotencyKey,
    required String goalId,
    required GoalSettings settings,
  }) => _run(
    ownerId,
    idempotencyKey,
    'update_goal',
    {'goal_id': goalId, ..._payload(settings)},
    () async {
      final g = await _open(ownerId, goalId);
      _check(g.kind, settings, g.settings.dueOn);
      final e = (await _budget.envelope(ownerId, g.envelopeId))!;
      await _rename(ownerId, idempotencyKey, e, settings.label);
      await _next(ownerId, g, g.status, settings);
      return goalId;
    },
  );

  /// Suspend, reprend ou clôture. Aucun argent ne bouge (AC-068-01).
  Future<void> setStatus({
    required String ownerId,
    required String idempotencyKey,
    required String goalId,
    required GoalStatus status,
  }) => _run(
    ownerId,
    idempotencyKey,
    'set_goal_status',
    {'goal_id': goalId, 'status': status.code},
    () async {
      final g = await _open(ownerId, goalId);
      if (g.status == status) return goalId;
      final e = (await _budget.envelope(ownerId, g.envelopeId))!;
      final s = g.settings;
      await _next(
        ownerId,
        g,
        status,
        GoalSettings(
          label: e.label,
          targetMinor: s.targetMinor,
          months: s.months,
          monthlyMinor: s.monthlyMinor,
          dueOn: s.dueOn,
          priority: s.priority,
        ),
      );
      return goalId;
    },
  );

  /// Réserve de l'argent déjà présent dans [walletId], depuis une position
  /// qui en contient assez : jamais deux fois le même (AC-064-01).
  Future<void> reserve({
    required String ownerId,
    required String idempotencyKey,
    required String goalId,
    required String walletId,
    required String? fromEnvelopeId,
    required Money amount,
  }) => _run(
    ownerId,
    idempotencyKey,
    'reserve_for_goal',
    {
      'goal_id': goalId,
      'wallet_id': walletId,
      'from': fromEnvelopeId ?? '',
      'amount': amount.toDecimalString(),
    },
    () async {
      final g = await _open(ownerId, goalId);
      final available = (await _budget.positions(ownerId))
          .where(
            (p) => p.walletId == walletId && p.envelopeId == fromEnvelopeId,
          )
          .fold(BigInt.zero, (t, p) => t + p.minor);
      if (BigInt.from(amount.minor) > available) {
        _refuse(BudgetErrorCode.sourceInsufficient);
      }
      await _envelopes.reallocate(
        ownerId: ownerId,
        idempotencyKey: 'goal:$idempotencyKey:move',
        walletId: walletId,
        fromEnvelopeId: fromEnvelopeId,
        toEnvelopeId: g.envelopeId,
        amount: amount,
      );
      return goalId;
    },
  );

  // --- Outils internes -----------------------------------------------------

  Future<Goal> _open(String ownerId, String id) async {
    final g = (await _goals.goals(ownerId))
        .where((g) => g.id == id)
        .firstOrNull;
    if (g == null) _refuse(BudgetErrorCode.goalNotFound);
    if (!g.isOpen) _refuse(BudgetErrorCode.goalClosed);
    return g;
  }

  Future<void> _rename(
    String ownerId,
    String key,
    Envelope e,
    String label,
  ) async {
    if (e.label == label) return;
    await _envelopes.renameEnvelope(
      ownerId: ownerId,
      idempotencyKey: 'goal:$key:name',
      envelopeId: e.id,
      label: label,
    );
  }

  Future<void> _next(
    String ownerId,
    Goal g,
    GoalStatus status,
    GoalSettings settings,
  ) => _version(
    ownerId,
    g.id,
    g.envelopeId,
    g.current.version + 1,
    status,
    settings,
  );

  Future<void> _version(
    String ownerId,
    String goalId,
    String envelopeId,
    int version,
    GoalStatus status,
    GoalSettings settings,
  ) async => _goals.insertVersion(
    ownerId: ownerId,
    goalId: goalId,
    version: GoalVersion(
      version: version,
      status: status,
      settings: settings,
      reserved: (await _reserved(ownerId))[envelopeId] ?? BigInt.zero,
      at: _clock(),
    ),
  );

  void _check(GoalKind kind, GoalSettings s, CivilDay? oldDue) {
    final label = s.label;
    if (label.trim().isEmpty ||
        label.runes.length > BudgetService.maxLabelChars ||
        label.contains('\n')) {
      _refuse(BudgetErrorCode.invalidLabel);
    }
    bool valid(int? v) => v == null || (v >= 1 && v <= Money.maxAbsMinor);
    if (!valid(s.targetMinor) || !valid(s.monthlyMinor)) {
      _refuse(BudgetErrorCode.invalidAmount);
    }
    final months = s.months;
    final ok = kind == GoalKind.emergency
        ? s.targetMinor == null &&
              months != null &&
              months >= 1 &&
              months <= GoalSettings.maxMonths
        : months == null && s.monthlyMinor == null;
    if (!ok) _refuse(BudgetErrorCode.invalidGoal);
    // Une échéance déjà passée reste telle quelle si elle ne change pas.
    final today = _today();
    if (s.dueOn case final due?
        when due != oldDue &&
            (due < today || due.year > today.year + maxYearsAhead)) {
      _refuse(BudgetErrorCode.invalidGoalDate);
    }
  }

  static Map<String, Object> _payload(GoalSettings s) => {
    'label': CanonicalText(s.label),
    'target': '${s.targetMinor ?? ''}',
    'months': '${s.months ?? ''}',
    'monthly': '${s.monthlyMinor ?? ''}',
    'due_on': '${s.dueOn ?? ''}',
    'priority': '${s.priority.rank}',
  };

  Future<String> _run(
    String ownerId,
    String key,
    String command,
    Map<String, Object> payload,
    Future<String> Function() action,
  ) => runBudgetCommand(
    receipts: _budget,
    ledger: _ledger,
    unitOfWork: _uow,
    clock: _clock,
    ownerId: ownerId,
    key: key,
    payload: {
      'command': command,
      'version': '1',
      'owner_id': ownerId,
      ...payload,
    },
    action: action,
  );
}

final class GoalReport {
  const GoalReport({
    required this.today,
    required this.goals,
    required this.observedNeeds,
    required this.freeEnvelopes,
  });

  final CivilDay today;

  /// En cours, suspendus puis clôturés ; fonds d'urgence d'abord, puis
  /// priorité et échéance.
  final List<GoalView> goals;

  /// Dépenses essentielles moyennes d'un mois ; `null` : inconnues.
  final MonthlyNeeds? observedNeeds;

  /// Sous-enveloppes utilisables pour un nouvel objectif.
  final List<Envelope> freeEnvelopes;

  Iterable<GoalView> withStatus(GoalStatus s) =>
      goals.where((g) => g.goal.status == s);

  GoalView? get emergency => goals
      .where((g) => g.goal.isOpen && g.goal.kind == GoalKind.emergency)
      .firstOrNull;

  /// Réservé par les objectifs non clôturés.
  BigInt get reserved => goals
      .where((g) => g.goal.isOpen)
      .fold(BigInt.zero, (t, g) => t + g.reserved);
}
