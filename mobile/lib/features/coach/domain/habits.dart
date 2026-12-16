import 'package:financial_assistant/features/budget/domain/cycle.dart';

/// Habitudes observées (V0.5 lot 3, ADR-099) : des constats séparés, sans
/// score global (DM-18) et sans effet sur l'argent (INV-041).
enum HabitKind {
  entry('ENTRY'),
  reconciliation('RECONCILIATION'),
  caps('CAPS'),
  savings('SAVINGS'),
  goals('GOALS'),
  purchases('PURCHASES');

  const HabitKind(this.code);

  final String code;

  static HabitKind fromCode(String c) => values.firstWhere((k) => k.code == c);
}

enum HabitState { kept, watch, unknown }

/// [done] sur [total], selon l'indicateur ; pour Savings, [done] est le
/// nombre de retraits.
final class HabitIndicator {
  const HabitIndicator({
    required this.kind,
    required this.state,
    required this.done,
    required this.total,
    this.exempted = 0,
    this.amount,
  });

  final HabitKind kind;
  final HabitState state;
  final int done;
  final int total;

  /// Cas écartés parce qu'essentiels : jamais comptés contre le
  /// propriétaire.
  final int exempted;
  final BigInt? amount;
}

/// Fait répété. Un signal est potentiel, jamais un diagnostic (AC-098-01).
enum HabitSignalKind {
  hastyPurchases('HASTY_PURCHASES'),
  repeatedOverruns('REPEATED_OVERRUNS'),
  repeatedWithdrawals('REPEATED_WITHDRAWALS');

  const HabitSignalKind(this.code);

  final String code;

  static HabitSignalKind fromCode(String c) =>
      values.firstWhere((k) => k.code == c);
}

final class HabitSignal {
  const HabitSignal(
    this.kind,
    this.count, {
    this.amount,
    this.labels = const [],
  });

  final HabitSignalKind kind;
  final int count;
  final BigInt? amount;

  /// Plafonds concernés.
  final List<String> labels;
}

/// Du plus léger au plus présent. Ne change que les alertes affichées.
enum CoachLevel {
  discreet('DISCREET'),
  balanced('BALANCED'),
  demanding('DEMANDING');

  const CoachLevel(this.code);

  final String code;
}

/// Raison du niveau appliqué, affichée (AC-104-01, INV-044).
enum LevelReason { chosen, signals, regular, standard }

typedef WalletChecks = ({
  String id,
  String label,

  /// Jour de création.
  CivilDay since,
  Set<CivilDay> checkedOn,
});

typedef CapUse = ({
  Cycle cycle,
  String id,
  String label,
  int cap,
  BigInt consumed,

  /// Part de [consumed] en catégories essentielles.
  BigInt essential,
});

typedef WithdrawalFact = ({CivilDay on, BigInt amount, bool essential});

/// Achat décidé qui avait un délai conseillé.
typedef DecisionFact = ({CivilDay on, bool waited});

/// Faits lus dans les registres à un instant.
final class HabitFacts {
  const HabitFacts({
    required this.today,
    required this.cycle,
    required this.covered,
    required this.wallets,
    required this.caps,
    required this.withdrawals,
    required this.activeGoals,
    required this.fundedGoals,
    required this.cycleIncome,
    required this.decisions,
  });

  final CivilDay today;
  final Cycle cycle;

  /// Jours avec une opération, ou confirmés sans opération.
  final Set<CivilDay> covered;

  /// Portefeuilles actifs.
  final List<WalletChecks> wallets;

  /// Plafonds du cycle en cours et des deux précédents.
  final List<CapUse> caps;

  /// Dérogations non annulées.
  final List<WithdrawalFact> withdrawals;
  final List<String> activeGoals;
  final int fundedGoals;
  final bool cycleIncome;
  final List<DecisionFact> decisions;

  /// Premier jour d'utilisation ; `null` : aucun portefeuille.
  CivilDay? get firstDay => wallets.isEmpty
      ? null
      : wallets.map((w) => w.since).reduce((a, b) => a < b ? a : b);
}

const habitDays = 28;
const habitMinDays = 7;
const signalDays = 30;
const purchaseDays = 90;

/// Un fait isolé n'est jamais un signal.
const signalRepeats = 2;

int _daysBetween(CivilDay a, CivilDay b) => DateTime.utc(
  b.year,
  b.month,
  b.day,
).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

/// Dépassement hors dépenses essentielles.
bool exceeded(CapUse c) => c.consumed - c.essential > BigInt.from(c.cap);

/// Vérifié pendant les 7 jours finissant à [end].
bool _checked(WalletChecks w, CivilDay end) =>
    w.checkedOn.any((d) => d <= end && d > end.addDays(-7));

/// Tous les indicateurs, dans l'ordre. Fonction pure.
List<HabitIndicator> evaluateHabits(HabitFacts f) => [
  _entry(f),
  _reconciliation(f),
  _caps(f),
  _savings(f),
  _goals(f),
  _purchases(f),
];

HabitIndicator _of(
  HabitKind kind,
  int done,
  int total, {
  required bool measurable,
  required bool kept,
  int exempted = 0,
  BigInt? amount,
}) => HabitIndicator(
  kind: kind,
  state: !measurable
      ? HabitState.unknown
      : kept
      ? HabitState.kept
      : HabitState.watch,
  done: done,
  total: total,
  exempted: exempted,
  amount: amount,
);

HabitIndicator _entry(HabitFacts f) {
  var done = 0;
  var total = 0;
  final first = f.firstDay;
  if (first != null) {
    // La journée en cours ne compte que si elle est déjà couverte.
    final end = f.covered.contains(f.today) ? f.today : f.today.addDays(-1);
    for (var d = end; d >= first && total < habitDays; d = d.addDays(-1)) {
      total++;
      if (f.covered.contains(d)) done++;
    }
  }
  return _of(
    HabitKind.entry,
    done,
    total,
    measurable: total >= habitMinDays,
    kept: done * 5 >= total * 4,
  );
}

HabitIndicator _reconciliation(HabitFacts f) {
  var done = 0;
  var total = 0;
  for (var w = 0; w < habitDays ~/ 7; w++) {
    final end = f.today.addDays(-7 * w);
    final start = end.addDays(-6);
    final wallets = f.wallets.where((x) => x.since <= start);
    if (wallets.isEmpty) break;
    total++;
    if (wallets.every((x) => _checked(x, end))) done++;
  }
  return _of(
    HabitKind.reconciliation,
    done,
    total,
    measurable: total > 0,
    kept: done * 4 >= total * 3,
  );
}

HabitIndicator _caps(HabitFacts f) {
  final caps = f.caps.where((c) => c.cycle == f.cycle).toList();
  final done = caps.where((c) => !exceeded(c)).length;
  return _of(
    HabitKind.caps,
    done,
    caps.length,
    measurable: caps.isNotEmpty,
    kept: done == caps.length,
    exempted: caps
        .where((c) => !exceeded(c) && c.consumed > BigInt.from(c.cap))
        .length,
  );
}

HabitIndicator _savings(HabitFacts f) {
  final all = f.withdrawals.where((w) => f.cycle.contains(w.on));
  final counted = all.where((w) => !w.essential).toList();
  return _of(
    HabitKind.savings,
    counted.length,
    all.length,
    measurable: f.firstDay != null,
    kept: counted.isEmpty,
    exempted: all.length - counted.length,
    amount: _sum(counted),
  );
}

HabitIndicator _goals(HabitFacts f) => _of(
  HabitKind.goals,
  f.fundedGoals,
  f.activeGoals.length,
  measurable: f.activeGoals.isNotEmpty && (f.fundedGoals > 0 || f.cycleIncome),
  kept: f.fundedGoals > 0,
);

HabitIndicator _purchases(HabitFacts f) {
  final since = f.today.addDays(-purchaseDays);
  final all = f.decisions.where((p) => p.on > since).toList();
  final done = all.where((p) => p.waited).length;
  return _of(
    HabitKind.purchases,
    done,
    all.length,
    measurable: all.isNotEmpty,
    kept: done == all.length,
  );
}

BigInt _sum(Iterable<WithdrawalFact> l) =>
    l.fold(BigInt.zero, (t, w) => t + w.amount);

/// Faits répétés (US-098). Fonction pure.
List<HabitSignal> evaluateSignals(HabitFacts f) {
  final since = f.today.addDays(-signalDays);
  final hasty = f.decisions.where((p) => p.on > since && !p.waited).length;
  final overruns = <String, List<CapUse>>{};
  for (final c in f.caps) {
    if (exceeded(c)) (overruns[c.id] ??= []).add(c);
  }
  overruns.removeWhere((_, l) => l.length < signalRepeats);
  final out = f.withdrawals.where((w) => w.on > since && !w.essential).toList();
  return [
    if (hasty >= signalRepeats)
      HabitSignal(HabitSignalKind.hastyPurchases, hasty),
    if (overruns.isNotEmpty)
      HabitSignal(
        HabitSignalKind.repeatedOverruns,
        overruns.length,
        labels: [for (final l in overruns.values) l.first.label],
      ),
    if (out.length >= signalRepeats)
      HabitSignal(
        HabitSignalKind.repeatedWithdrawals,
        out.length,
        amount: _sum(out),
      ),
  ];
}

/// Niveau adaptatif (US-104) : ne change que sur un comportement répété.
({CoachLevel level, LevelReason reason}) adaptiveLevel(
  List<HabitIndicator> indicators,
  List<HabitSignal> signals,
) {
  if (signals.isNotEmpty) {
    return (level: CoachLevel.demanding, reason: LevelReason.signals);
  }
  HabitIndicator of(HabitKind k) => indicators.firstWhere((i) => i.kind == k);
  final entry = of(HabitKind.entry);
  final checks = of(HabitKind.reconciliation);
  final regular =
      entry.state == HabitState.kept &&
      entry.total >= habitDays &&
      checks.state == HabitState.kept &&
      checks.total >= habitDays ~/ 7;
  return regular
      ? (level: CoachLevel.discreet, reason: LevelReason.regular)
      : (level: CoachLevel.balanced, reason: LevelReason.standard);
}

enum ReviewKind {
  day('DAY'),
  week('WEEK'),
  cycle('CYCLE');

  const ReviewKind(this.code);

  final String code;
}

/// Semaine à revoir : elle se termine le dernier dimanche, aujourd'hui
/// compris.
Cycle reviewWeek(CivilDay today) {
  final weekday = DateTime.utc(today.year, today.month, today.day).weekday;
  final end = today.addDays(-(weekday % 7));
  return Cycle(end.addDays(-6), end);
}

/// Numéro de semaine civile, commun aux rappels hebdomadaires et au verset.
int weekNumber(CivilDay d) =>
    _daysBetween(CivilDay(1970, 1, 1), reviewWeek(d).start) ~/ 7;
