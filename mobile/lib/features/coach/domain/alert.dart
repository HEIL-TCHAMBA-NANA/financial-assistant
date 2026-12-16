import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/coach/domain/habits.dart';

/// Catalogue des règles (ADR-097), de la plus à la moins importante. Le
/// code est stable : il est enregistré avec les préférences.
enum AlertRule {
  ledgerMismatch('LEDGER_MISMATCH', essential: true),
  walletNegative('WALLET_NEGATIVE', essential: true),
  envelopeDeficit('ENVELOPE_DEFICIT', essential: true),
  backupOld('BACKUP_OLD', essential: true),
  capReached('CAP_REACHED'),
  dueLate('DUE_LATE'),
  goalLate('GOAL_LATE'),
  savingsWithdrawn('SAVINGS_WITHDRAWN'),
  commitment('COMMITMENT'),
  habitSignal('HABIT_SIGNAL', from: CoachLevel.demanding),
  capNear('CAP_NEAR', from: CoachLevel.balanced),
  dueSoon('DUE_SOON'),
  purchaseReady('PURCHASE_READY'),
  cycleEnd('CYCLE_END'),
  monthlyReview('MONTHLY_REVIEW'),
  weeklyReview('WEEKLY_REVIEW', from: CoachLevel.balanced),
  titheSunday('TITHE_SUNDAY', spiritual: true),
  dailyEntry('DAILY_ENTRY', from: CoachLevel.balanced);

  const AlertRule(
    this.code, {
    this.essential = false,
    this.spiritual = false,
    this.from = CoachLevel.discreet,
  });

  /// À augmenter si une condition change.
  static const catalogVersion = 3;

  final String code;

  /// Risque pour les données ou l'argent : non désactivable (AC-110-01).
  final bool essential;

  /// Masquée sans la dimension spirituelle (DM-19).
  final bool spiritual;

  /// Premier niveau du coach qui affiche la règle (ADR-099).
  final CoachLevel from;
}

/// Alerte calculée, jamais stockée. Les champs facultatifs sont les
/// données utilisées, affichées avec la règle (AC-105-01).
final class Alert {
  const Alert({
    required this.rule,
    required this.keyParts,
    required this.route,
    this.subject,
    this.amount,
    this.limit,
    this.day,
    this.count,
    this.incoming,
  });

  final AlertRule rule;
  final List<String> keyParts;

  /// Écran où agir.
  final String route;

  /// Portefeuille, enveloppe, échéance ou objectif concerné ; code de
  /// l'engagement ou du signal.
  final String? subject;
  final BigInt? amount;
  final BigInt? limit;
  final CivilDay? day;
  final int? count;

  /// Échéance : argent à recevoir, sinon à payer.
  final bool? incoming;

  /// Identité stable : même situation, même clé (AC-106-01).
  String get key => [rule.code, ...keyParts].join('|');
}

typedef BalanceFact = ({String id, String label, BigInt balance});
typedef CapFact = ({
  String id,
  String label,
  BigInt consumed,
  int cap,
  bool reached,
});
typedef DueFact = ({
  String id,
  String label,
  bool incoming,
  CivilDay on,
  BigInt amount,
  String route,
});
typedef LateGoalFact = ({
  String id,
  String label,
  CivilDay dueOn,
  BigInt remaining,
});

typedef ReadyPurchaseFact = ({
  String id,
  String label,
  int version,
  BigInt amount,
});

/// Constats des habitudes utiles aux alertes (ADR-099).
typedef HabitAlertFacts = ({
  CoachLevel level,

  /// Engagements dont l'indicateur est à surveiller.
  List<HabitKind> slipping,
  List<HabitSignal> signals,
  Cycle? weekDue,
  Cycle? cycleDue,
});

/// Faits lus dans les registres à un instant.
final class CoachFacts {
  const CoachFacts({
    required this.today,
    required this.hour,
    required this.cycle,
    required this.hasData,
    required this.recordedToday,
    required this.mismatched,
    required this.wallets,
    required this.envelopes,
    required this.caps,
    required this.withdrawals,
    required this.tithe,
    required this.closable,
    required this.dues,
    required this.lateGoals,
    required this.readyPurchases,
    required this.habits,
    required this.backup,
  });

  final CivilDay today;

  /// Heure locale, 0 à 23.
  final int hour;
  final Cycle cycle;

  /// Au moins une opération enregistrée.
  final bool hasData;
  final bool recordedToday;

  /// Portefeuilles dont les enveloppes ne correspondent pas au solde.
  final List<({String id, String label})> mismatched;
  final List<BalanceFact> wallets;
  final List<BalanceFact> envelopes;

  /// Plafonds approchés ou atteints.
  final List<CapFact> caps;

  /// Dérogations Savings du cycle en cours.
  final ({int count, BigInt amount}) withdrawals;
  final BigInt tithe;
  final Cycle? closable;
  final List<DueFact> dues;
  final List<LateGoalFact> lateGoals;

  /// Achats envisagés dont le délai est terminé.
  final List<ReadyPurchaseFact> readyPurchases;

  final HabitAlertFacts habits;

  /// [days] : âge de la dernière sauvegarde ; `null` : aucune.
  final ({bool due, int? days}) backup;
}

const dueSoonDays = 7;
const dailyEntryHour = 18;

/// Applique toutes les règles. Fonction pure : mêmes faits, mêmes alertes.
List<Alert> evaluateAlerts(CoachFacts f) {
  final cycle = '${f.cycle.start}';
  final noon = DateTime.utc(f.today.year, f.today.month, f.today.day);
  final h = f.habits;
  final week = noon.difference(DateTime.utc(1970)).inDays ~/ 7;
  final closing = f.closable ?? (f.today == f.cycle.end ? f.cycle : null);
  final out = [
    for (final w in f.mismatched)
      Alert(
        rule: AlertRule.ledgerMismatch,
        keyParts: [w.id],
        route: '/envelopes',
        subject: w.label,
      ),
    for (final w in f.wallets)
      if (w.balance.isNegative)
        Alert(
          rule: AlertRule.walletNegative,
          keyParts: [cycle, w.id],
          route: '/wallets/${w.id}',
          subject: w.label,
          amount: w.balance,
        ),
    for (final e in f.envelopes)
      if (e.balance.isNegative)
        Alert(
          rule: AlertRule.envelopeDeficit,
          keyParts: [cycle, e.id],
          route: '/envelopes/${e.id}',
          subject: e.label,
          amount: e.balance,
        ),
    if (f.hasData && f.backup.due)
      Alert(
        rule: AlertRule.backupOld,
        keyParts: ['${f.today.year}-W$week'],
        route: '/settings',
        count: f.backup.days,
      ),
    for (final c in f.caps)
      Alert(
        rule: c.reached ? AlertRule.capReached : AlertRule.capNear,
        keyParts: [cycle, c.id],
        route: '/cycle/plan',
        subject: c.label,
        amount: c.consumed,
        limit: BigInt.from(c.cap),
      ),
    for (final d in f.dues)
      if (d.on <= f.today.addDays(dueSoonDays))
        Alert(
          rule: d.on < f.today ? AlertRule.dueLate : AlertRule.dueSoon,
          keyParts: [d.id, '${d.on}'],
          route: d.route,
          subject: d.label,
          amount: d.amount,
          day: d.on,
          incoming: d.incoming,
        ),
    for (final g in f.lateGoals)
      Alert(
        rule: AlertRule.goalLate,
        keyParts: [g.id, '${g.dueOn}'],
        route: '/goals/${g.id}',
        subject: g.label,
        amount: g.remaining,
        day: g.dueOn,
      ),
    if (f.withdrawals.count > 0)
      Alert(
        rule: AlertRule.savingsWithdrawn,
        keyParts: [cycle, '${f.withdrawals.count}'],
        route: '/cycle',
        amount: f.withdrawals.amount,
        count: f.withdrawals.count,
      ),
    for (final k in h.slipping)
      Alert(
        rule: AlertRule.commitment,
        keyParts: [k.code, '${weekNumber(f.today)}'],
        route: '/habits',
        subject: k.code,
      ),
    for (final s in h.signals)
      Alert(
        rule: AlertRule.habitSignal,
        keyParts: [s.kind.code, cycle],
        route: '/habits',
        subject: s.kind.code,
        count: s.count,
      ),
    if (h.cycleDue case final Cycle c)
      Alert(
        rule: AlertRule.monthlyReview,
        keyParts: ['${c.start}'],
        route: '/habits/review/month',
        day: c.end,
      ),
    if (h.weekDue case final Cycle w)
      Alert(
        rule: AlertRule.weeklyReview,
        keyParts: ['${w.start}'],
        route: '/habits/review/week',
        day: w.end,
      ),
    for (final p in f.readyPurchases)
      Alert(
        rule: AlertRule.purchaseReady,
        keyParts: [p.id, '${p.version}'],
        route: '/purchases/${p.id}',
        subject: p.label,
        amount: p.amount,
      ),
    if (closing != null)
      Alert(
        rule: AlertRule.cycleEnd,
        keyParts: ['${closing.start}'],
        route: '/cycle',
        day: closing.end,
      ),
    if (noon.weekday == DateTime.sunday && f.tithe > BigInt.zero)
      Alert(
        rule: AlertRule.titheSunday,
        keyParts: ['${f.today}'],
        route: '/cycle',
        amount: f.tithe,
      ),
    if (f.hasData && !f.recordedToday && f.hour >= dailyEntryHour)
      Alert(
        rule: AlertRule.dailyEntry,
        keyParts: ['${f.today}'],
        route: '/operations',
        day: f.today,
      ),
  ];
  return [
    for (final rule in AlertRule.values)
      if (h.level.index >= rule.from.index) ...out.where((a) => a.rule == rule),
  ];
}
