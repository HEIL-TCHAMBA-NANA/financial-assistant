import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_ledger.dart';
import 'package:financial_assistant/features/budget/application/budget_command.dart';
import 'package:financial_assistant/features/budget/application/budget_repository.dart';
import 'package:financial_assistant/features/budget/application/cycle_repository.dart';
import 'package:financial_assistant/features/budget/application/plan_repository.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/cycle_ledger.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/budget/domain/plan.dart';
import 'package:financial_assistant/features/budget/application/cycle_service.dart';

/// Plans de cycle, plafonds, suivi et alertes (V0.3 lot 1, ADR-089).
///
/// Rien ici n'écrit dans le registre comptable ou budgétaire : un plan ne
/// change aucun solde (AC-053-01) et une alerte ne bloque aucune dépense
/// (AC-109-01).
final class PlanService {
  PlanService({
    required this._plans,
    required this._cycles,
    required this._budget,
    required this._ledger,
    required UnitOfWork unitOfWork,
    DateTime Function()? clock,
  }) : _uow = unitOfWork,
       _clock = clock ?? (() => DateTime.now().toUtc());

  final PlanRepository _plans;
  final CycleRepository _cycles;
  final BudgetRepository _budget;
  final AccountingLedger _ledger;
  final UnitOfWork _uow;
  final DateTime Function() _clock;

  CivilDay _today() => CivilDay.parse(CycleService.zone.dateOf(_clock()));

  Future<CycleCalendar> _calendar(String ownerId) async {
    final s = await _cycles.settings(ownerId);
    return CycleCalendar(s.isEmpty ? [CycleCalendar.defaultSetting] : s);
  }

  /// Suivi du cycle en cours, du suivant si [next], ou de [cycle].
  Future<PlanReport> report(
    String ownerId, {
    bool next = false,
    Cycle? cycle,
  }) async {
    final calendar = await _calendar(ownerId);
    final today = _today();
    final current = calendar.cycleOf(today);
    final period = cycle ?? (next ? calendar.next(current) : current);
    final plan = await _plans.plan(ownerId, period.start);
    final thresholds =
        await _plans.thresholds(ownerId) ?? AlertThresholds.standard;

    // Même rattachement que le bilan de cycle (opérations tardives, D-3).
    final ledger = CycleLedger(
      calendar,
      await _cycles.closures(ownerId),
      const [],
    );
    final byEnvelope = <String, BigInt>{};
    final byCategory = <(String, String), BigInt>{};
    for (final f in await _plans.spendingFacts(ownerId)) {
      final envelope = f.line.envelopeId;
      if (envelope == null || ledger.attributed(f.line) != period) continue;
      final v = -BigInt.from(f.line.minor);
      byEnvelope[envelope] = (byEnvelope[envelope] ?? BigInt.zero) + v;
      if (f.categoryId case final String c) {
        byCategory[(envelope, c)] =
            (byCategory[(envelope, c)] ?? BigInt.zero) + v;
      }
    }

    final lines = <(String, String?), PlanLine>{
      for (final l in plan?.lines ?? const <PlanLine>[])
        (l.envelopeId, l.categoryId): l,
    };
    final keys = <(String, String?)>{
      ...lines.keys,
      for (final MapEntry(:key, :value) in byEnvelope.entries)
        if (value != BigInt.zero) (key, null),
      for (final MapEntry(:key, :value) in byCategory.entries)
        if (value != BigInt.zero) (key.$1, key.$2),
    };
    return PlanReport(
      cycle: period,
      current: period == current,
      elapsedPercent: _elapsed(period, today),
      plan: plan,
      previousPlan: plan == null
          ? await _plans.planBefore(ownerId, period.start)
          : null,
      thresholds: thresholds,
      envelopes: await _budget.envelopes(ownerId),
      categories: await _plans.expenseCategories(ownerId),
      progress: [
        for (final k in keys)
          _progress(
            k,
            lines[k],
            k.$2 == null
                ? byEnvelope[k.$1] ?? BigInt.zero
                : byCategory[(k.$1, k.$2!)] ?? BigInt.zero,
            thresholds,
          ),
      ],
    );
  }

  static int _elapsed(Cycle c, CivilDay today) {
    var total = 0;
    var done = 0;
    for (var d = c.start; d <= c.end; d = d.addDays(1)) {
      total++;
      if (d <= today) done++;
    }
    return done * 100 ~/ total;
  }

  static PlanProgress _progress(
    (String, String?) key,
    PlanLine? line,
    BigInt consumed,
    AlertThresholds thresholds,
  ) => PlanProgress(
    envelopeId: key.$1,
    categoryId: key.$2,
    consumed: consumed,
    plannedMinor: line?.plannedMinor,
    capMinor: line?.capMinor,
    level: line?.capMinor == null
        ? AlertLevel.none
        : thresholds.levelOf(consumed, line!.capMinor!),
  );

  /// Enregistre une nouvelle version du plan (US-053). Seuls le cycle en
  /// cours et le suivant sont planifiables : le passé n'est pas réécrit.
  /// [expectedVersion] : version affichée (0 sans plan) ; si elle a changé
  /// entre-temps, rien n'est écrasé.
  Future<String> savePlan({
    required String ownerId,
    required String idempotencyKey,
    required CivilDay cycleStart,
    required int expectedVersion,
    required List<PlanLine> lines,
  }) async {
    _checkLines(lines);
    String id(PlanLine l) => '${l.envelopeId}/${l.categoryId ?? ''}';
    final ordered = [...lines]..sort((a, b) => id(a).compareTo(id(b)));
    return runBudgetCommand(
      receipts: _budget,
      ledger: _ledger,
      unitOfWork: _uow,
      clock: _clock,
      ownerId: ownerId,
      key: idempotencyKey,
      payload: {
        'command': 'save_cycle_plan',
        'version': '1',
        'owner_id': ownerId,
        'cycle_start': '$cycleStart',
        'expected_version': '$expectedVersion',
        'lines': [
          for (final l in ordered)
            '${id(l)}=${l.plannedMinor}:${l.capMinor ?? ''}',
        ].join(','),
      },
      action: () async {
        final calendar = await _calendar(ownerId);
        final current = calendar.cycleOf(_today());
        if (cycleStart != current.start &&
            cycleStart != calendar.next(current).start) {
          throw const BudgetException(BudgetErrorCode.planCycleNotOpen);
        }
        final existing = await _plans.plan(ownerId, cycleStart);
        if ((existing?.version ?? 0) != expectedVersion) {
          throw const BudgetException(BudgetErrorCode.planChanged);
        }
        final envelopes = {
          for (final e in await _budget.envelopes(ownerId)) e.id: e,
        };
        final categories = {
          for (final c in await _plans.expenseCategories(ownerId)) c.id: c,
        };
        final kept = {
          for (final l in existing?.lines ?? const <PlanLine>[])
            (l.envelopeId, l.categoryId),
        };
        for (final l in ordered) {
          final e = envelopes[l.envelopeId];
          if (e == null) {
            throw const BudgetException(BudgetErrorCode.envelopeNotFound);
          }
          final c = l.categoryId == null ? null : categories[l.categoryId];
          if (l.categoryId != null && c == null) {
            throw const BudgetException(BudgetErrorCode.invalidPlan);
          }
          // Archivée depuis : la ligne existante reste, pas de nouvelle.
          if ((e.archived || (c?.archived ?? false)) &&
              !kept.contains((l.envelopeId, l.categoryId))) {
            throw const BudgetException(BudgetErrorCode.invalidPlan);
          }
        }
        return _plans.insertPlan(
          ownerId: ownerId,
          cycleStart: cycleStart,
          version: expectedVersion + 1,
          lines: ordered,
          at: _clock(),
        );
      },
    );
  }

  /// Chaque catégorie appartient à une enveloppe prévue, et leur somme ne
  /// dépasse pas le montant prévu de l'enveloppe.
  static void _checkLines(List<PlanLine> lines) {
    Never refuse() => throw const BudgetException(BudgetErrorCode.invalidPlan);
    final planned = <String, int>{};
    final detailed = <String, BigInt>{};
    final seen = <(String, String?)>{};
    for (final l in lines) {
      if (l.plannedMinor < 0 ||
          l.plannedMinor > Money.maxAbsMinor ||
          (l.capMinor != null &&
              (l.capMinor! < 1 || l.capMinor! > Money.maxAbsMinor)) ||
          !seen.add((l.envelopeId, l.categoryId))) {
        refuse();
      }
      if (l.categoryId == null) {
        planned[l.envelopeId] = l.plannedMinor;
      } else {
        detailed[l.envelopeId] =
            (detailed[l.envelopeId] ?? BigInt.zero) +
            BigInt.from(l.plannedMinor);
      }
    }
    for (final MapEntry(:key, :value) in detailed.entries) {
      final total = planned[key];
      if (total == null) refuse();
      if (value > BigInt.from(total)) {
        throw const BudgetException(BudgetErrorCode.planBreakdownExceeds);
      }
    }
  }

  /// Seuils d'alerte communs à tous les plafonds (DM-03).
  Future<void> changeThresholds({
    required String ownerId,
    required String idempotencyKey,
    required AlertThresholds thresholds,
  }) async {
    if (!thresholds.valid) {
      throw const BudgetException(BudgetErrorCode.invalidThresholds);
    }
    await runBudgetCommand(
      receipts: _budget,
      ledger: _ledger,
      unitOfWork: _uow,
      clock: _clock,
      ownerId: ownerId,
      key: idempotencyKey,
      payload: {
        'command': 'change_alert_thresholds',
        'version': '1',
        'owner_id': ownerId,
        'warning': '${thresholds.warning}',
        'limit': '${thresholds.limit}',
      },
      action: () async {
        await _plans.insertThresholds(ownerId, thresholds, _clock());
        return '${thresholds.warning}-${thresholds.limit}';
      },
    );
  }
}

final class PlanReport {
  const PlanReport({
    required this.cycle,
    required this.current,
    required this.elapsedPercent,
    required this.plan,
    required this.previousPlan,
    required this.thresholds,
    required this.envelopes,
    required this.categories,
    required this.progress,
  });

  final Cycle cycle;

  /// Cycle en cours (sinon : le suivant).
  final bool current;
  final int elapsedPercent;
  final CyclePlan? plan;

  /// Dernier plan antérieur, proposé comme modèle si [plan] est absent.
  final CyclePlan? previousPlan;
  final AlertThresholds thresholds;
  final List<Envelope> envelopes;
  final List<PlanCategory> categories;
  final List<PlanProgress> progress;

  int get version => plan?.version ?? 0;

  PlanProgress? of(String envelopeId, [String? categoryId]) => progress
      .where((p) => p.envelopeId == envelopeId && p.categoryId == categoryId)
      .firstOrNull;

  /// Plafonds approchés ou atteints, les atteints d'abord.
  List<PlanProgress> get alerts => [
    for (final level in [AlertLevel.limit, AlertLevel.warning])
      for (final p in progress)
        if (p.level == level) p,
  ];
}
