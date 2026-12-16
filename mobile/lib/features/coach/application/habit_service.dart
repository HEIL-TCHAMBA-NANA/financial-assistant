import 'package:financial_assistant/core/time/civil_time_zone.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/coach/domain/habits.dart';
import 'package:financial_assistant/features/wallets/domain/text_rules.dart';

/// Chiffres d'une période, lus dans les registres.
typedef PeriodFacts = ({
  BigInt income,
  BigInt expenses,
  int withdrawals,
  BigInt withdrawn,

  /// Plafonds respectés et plafonds choisis ; cycle seulement.
  ({int kept, int total})? caps,

  /// Objectifs alimentés ; cycle seulement.
  int? fundedGoals,
  bool closed,
});

/// Faits assemblés par la couche `app`.
abstract interface class HabitFactsSource {
  Future<HabitFacts> facts(String ownerId);

  /// Dernier cycle terminé.
  Future<Cycle> previousCycle(String ownerId);

  /// [cycle] : [period] est un cycle, sinon une semaine.
  Future<PeriodFacts> period(
    String ownerId,
    Cycle period, {
    required bool cycle,
  });
}

typedef ReviewRecord = ({CivilDay start, String? note, DateTime at});

abstract interface class HabitRepository {
  /// `null` : adaptatif.
  Future<CoachLevel?> level(String ownerId);

  Future<void> setLevel(String ownerId, CoachLevel? level, DateTime at);

  /// Engagements en cours et leur date de début.
  Future<Map<HabitKind, DateTime>> commitments(String ownerId);

  Future<void> startCommitment(String ownerId, HabitKind kind, DateTime at);

  Future<void> endCommitment(String ownerId, HabitKind kind, DateTime at);

  /// Du plus récent au plus ancien.
  Future<List<ReviewRecord>> reviews(String ownerId, ReviewKind kind);

  Future<void> saveReview(
    String ownerId,
    ReviewKind kind,
    CivilDay start,
    String? note,
    DateTime at,
  );
}

/// Habitudes, engagements et bilans (V0.5 lot 3, ADR-099). N'écrit jamais
/// dans les registres comptable ou budgétaire (INV-041, AC-100-01).
final class HabitService {
  HabitService({
    required this._facts,
    required this._repo,
    DateTime Function()? clock,
  }) : _clock = clock ?? (() => DateTime.now().toUtc());

  final HabitFactsSource _facts;
  final HabitRepository _repo;
  final DateTime Function() _clock;

  CivilDay _today() =>
      CivilDay.parse(CivilTimeZone.africaDouala.dateOf(_clock()));

  Future<HabitReport> report(String ownerId) async {
    final f = await _facts.facts(ownerId);
    final indicators = evaluateHabits(f);
    final signals = evaluateSignals(f);
    final chosen = await _repo.level(ownerId);
    final applied = chosen == null
        ? adaptiveLevel(indicators, signals)
        : (level: chosen, reason: LevelReason.chosen);
    Future<Cycle?> due(ReviewKind kind, Cycle period) async {
      final first = f.firstDay;
      // Rien à revoir avant la première utilisation.
      if (first == null || first > period.end) return null;
      final done = await _repo.reviews(ownerId, kind);
      return done.any((r) => r.start == period.start) ? null : period;
    }

    return HabitReport(
      today: f.today,
      todayCovered: f.covered.contains(f.today),
      indicators: indicators,
      signals: signals,
      chosenLevel: chosen,
      level: applied.level,
      levelReason: applied.reason,
      commitments: await _repo.commitments(ownerId),
      activeGoals: f.activeGoals,
      weekDue: await due(ReviewKind.week, reviewWeek(f.today)),
      cycleDue: await due(
        ReviewKind.cycle,
        await _facts.previousCycle(ownerId),
      ),
    );
  }

  /// Bilan de la dernière semaine, ou du dernier cycle terminé.
  Future<ReviewReport> review(String ownerId, ReviewKind kind) async {
    final period = await _period(ownerId, kind);
    final f = await _facts.facts(ownerId);
    final records = await _repo.reviews(ownerId, kind);
    var days = 0;
    var covered = 0;
    for (var d = period.start; d <= period.end; d = d.addDays(1)) {
      days++;
      if (f.covered.contains(d)) covered++;
    }
    return ReviewReport(
      kind: kind,
      period: period,
      days: days,
      coveredDays: covered,
      facts: await _facts.period(
        ownerId,
        period,
        cycle: kind == ReviewKind.cycle,
      ),
      wallets: [
        for (final w in f.wallets)
          (
            id: w.id,
            label: w.label,
            // Une vérification faite depuis, avant le bilan, compte aussi.
            checked: w.checkedOn.any((d) => d >= period.start),
          ),
      ],
      done: records.where((r) => r.start == period.start).firstOrNull,
      previous: [
        for (final r in records)
          if (r.start != period.start) r,
      ],
    );
  }

  Future<Cycle> _period(String ownerId, ReviewKind kind) async =>
      switch (kind) {
        ReviewKind.day => Cycle(_today(), _today()),
        ReviewKind.week => reviewWeek(_today()),
        ReviewKind.cycle => await _facts.previousCycle(ownerId),
      };

  /// Enregistre le bilan de [start] ; le refaire ne change rien.
  Future<void> confirmReview(
    String ownerId,
    ReviewKind kind,
    CivilDay start, {
    String? note,
  }) async {
    if (start != (await _period(ownerId, kind)).start) {
      throw ArgumentError.value(start, 'start');
    }
    final text = note == null || note.trim().isEmpty ? null : note;
    checkNote(text);
    await _repo.saveReview(ownerId, kind, start, text, _clock());
  }

  /// « Rien d'autre à noter aujourd'hui » : une vérification, aucune
  /// opération (AC-100-01).
  Future<void> confirmToday(String ownerId) =>
      confirmReview(ownerId, ReviewKind.day, _today());

  /// [level] `null` : adaptatif (AC-020-01).
  Future<void> setLevel(String ownerId, CoachLevel? level) =>
      _repo.setLevel(ownerId, level, _clock());

  Future<CoachLevel?> chosenLevel(String ownerId) => _repo.level(ownerId);

  Future<void> commit(String ownerId, HabitKind kind, {required bool on}) => on
      ? _repo.startCommitment(ownerId, kind, _clock())
      : _repo.endCommitment(ownerId, kind, _clock());
}

final class HabitReport {
  const HabitReport({
    required this.today,
    required this.todayCovered,
    required this.indicators,
    required this.signals,
    required this.chosenLevel,
    required this.level,
    required this.levelReason,
    required this.commitments,
    required this.activeGoals,
    required this.weekDue,
    required this.cycleDue,
  });

  final CivilDay today;
  final bool todayCovered;
  final List<HabitIndicator> indicators;
  final List<HabitSignal> signals;

  /// `null` : adaptatif.
  final CoachLevel? chosenLevel;
  final CoachLevel level;
  final LevelReason levelReason;
  final Map<HabitKind, DateTime> commitments;
  final List<String> activeGoals;

  /// Bilans à faire ; `null` : déjà fait, ou rien à revoir.
  final Cycle? weekDue;
  final Cycle? cycleDue;

  HabitIndicator indicator(HabitKind k) =>
      indicators.firstWhere((i) => i.kind == k);
}

final class ReviewReport {
  const ReviewReport({
    required this.kind,
    required this.period,
    required this.days,
    required this.coveredDays,
    required this.facts,
    required this.wallets,
    required this.done,
    required this.previous,
  });

  final ReviewKind kind;
  final Cycle period;
  final int days;
  final int coveredDays;
  final PeriodFacts facts;
  final List<({String id, String label, bool checked})> wallets;
  final ReviewRecord? done;
  final List<ReviewRecord> previous;
}
