import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/coach/domain/alert.dart';
import 'package:financial_assistant/features/coach/domain/habits.dart';
import 'package:financial_assistant/features/coach/presentation/habit_texts.dart';

/// Textes du catalogue : nom, règle appliquée et hypothèse (AC-105-01).
typedef RuleText = ({String name, String rule, String hypothesis});

String alertDay(CivilDay d) => d.toString().split('-').reversed.join('/');

const _real = 'Seules les opérations déjà enregistrées sont comptées.';

RuleText ruleText(AlertRule r) => switch (r) {
  AlertRule.ledgerMismatch => (
    name: 'Écart entre enveloppes et soldes',
    rule:
        'Le total des enveloppes d\'un portefeuille doit être égal à son '
        'solde.',
    hypothesis:
        'Cela ne doit jamais arriver : faites une sauvegarde et '
        'signalez-le.',
  ),
  AlertRule.walletNegative => (
    name: 'Portefeuille négatif',
    rule: 'Le solde d\'un portefeuille est inférieur à zéro.',
    hypothesis: 'Il manque peut-être un revenu ou un transfert non enregistré.',
  ),
  AlertRule.envelopeDeficit => (
    name: 'Enveloppe en déficit',
    rule: 'La position d\'une enveloppe est inférieure à zéro.',
    hypothesis: _real,
  ),
  AlertRule.backupOld => (
    name: 'Sauvegarde à faire',
    rule: 'Aucune sauvegarde depuis plus de 7 jours.',
    hypothesis:
        'Seules les sauvegardes faites dans l\'application sont '
        'connues.',
  ),
  AlertRule.capReached => (
    name: 'Plafond atteint',
    rule:
        'Les dépenses du cycle atteignent le seuil haut du plafond que vous '
        'avez choisi.',
    hypothesis: _real,
  ),
  AlertRule.capNear => (
    name: 'Plafond approché',
    rule:
        'Les dépenses du cycle dépassent le premier seuil du plafond que '
        'vous avez choisi.',
    hypothesis: _real,
  ),
  AlertRule.dueLate => (
    name: 'Échéance dépassée',
    rule: 'La date prévue est passée sans opération enregistrée.',
    hypothesis: 'L\'opération a peut-être eu lieu sans être confirmée ici.',
  ),
  AlertRule.dueSoon => (
    name: 'Échéance proche',
    rule: 'La date prévue est dans les $dueSoonDays jours.',
    hypothesis: 'Le montant prévu peut changer.',
  ),
  AlertRule.goalLate => (
    name: 'Objectif en retard',
    rule:
        'L\'échéance de l\'objectif est passée et la cible n\'est pas '
        'atteinte.',
    hypothesis: 'Seul l\'argent de la sous-enveloppe est compté.',
  ),
  AlertRule.savingsWithdrawn => (
    name: 'Retrait de Savings',
    rule:
        'De l\'argent protégé a été utilisé pendant ce cycle, avec votre '
        'motif.',
    hypothesis: 'C\'est un constat : le retrait peut être justifié.',
  ),
  AlertRule.commitment => (
    name: 'Engagement à surveiller',
    rule:
        'L\'indicateur d\'un engagement que vous avez pris n\'est pas tenu. '
        'Au plus un rappel par semaine et par engagement.',
    hypothesis: 'Vous pouvez arrêter un engagement à tout moment.',
  ),
  AlertRule.habitSignal => (
    name: 'Signal potentiel',
    rule:
        'Un même fait observé au moins deux fois, hors dépenses essentielles.',
    hypothesis:
        'Ce n\'est pas un diagnostic : l\'application ne connaît pas les '
        'raisons.',
  ),
  AlertRule.monthlyReview => (
    name: 'Bilan du mois',
    rule: 'Le dernier cycle terminé n\'a pas encore été revu.',
    hypothesis: 'Ce bilan ne clôture rien et ne déplace pas d\'argent.',
  ),
  AlertRule.weeklyReview => (
    name: 'Bilan de la semaine',
    rule: 'La semaine finie dimanche n\'a pas encore été revue.',
    hypothesis: _real,
  ),
  AlertRule.purchaseReady => (
    name: 'Achat à décider',
    rule:
        'Le délai de réflexion est terminé, ou la date de report est '
        'atteinte.',
    hypothesis: 'Rien ne vous oblige à acheter.',
  ),
  AlertRule.cycleEnd => (
    name: 'Fin de cycle',
    rule:
        'Rappel le dernier jour du cycle, puis tant qu\'il n\'est pas '
        'clôturé.',
    hypothesis: 'Le jour de début du cycle est celui de vos réglages.',
  ),
  AlertRule.titheSunday => (
    name: 'Dîme à verser',
    rule: 'Rappel le dimanche, s\'il reste de la dîme réservée.',
    hypothesis: 'Un versement non enregistré n\'est pas connu.',
  ),
  AlertRule.dailyEntry => (
    name: 'Saisie du jour',
    rule:
        'Aucune opération datée d\'aujourd\'hui et journée non confirmée, à '
        'partir de $dailyEntryHour h.',
    hypothesis: 'Il est possible que rien ne se soit passé aujourd\'hui.',
  ),
};

/// Constat, avec les données utilisées.
String alertFinding(Alert a) {
  String money(BigInt? v) => formatXaf(v ?? BigInt.zero);
  return switch (a.rule) {
    AlertRule.ledgerMismatch =>
      '« ${a.subject} » : le solde et les enveloppes diffèrent.',
    AlertRule.walletNegative ||
    AlertRule.envelopeDeficit => '« ${a.subject} » est à ${money(a.amount)}.',
    AlertRule.backupOld =>
      a.count == null
          ? 'Aucune sauvegarde n\'a encore été faite.'
          : 'La dernière sauvegarde date de ${a.count} jours.',
    AlertRule.capReached || AlertRule.capNear =>
      '« ${a.subject} » : ${money(a.amount)} dépensés pour un plafond de '
          '${money(a.limit)} '
          '(${a.amount! * BigInt.from(100) ~/ a.limit!} %).',
    AlertRule.dueLate || AlertRule.dueSoon =>
      '« ${a.subject} » : ${money(a.amount)} à '
          '${a.incoming! ? 'recevoir' : 'payer'}, prévu le ${alertDay(a.day!)}.',
    AlertRule.goalLate =>
      '« ${a.subject} » : il manque ${money(a.amount)}, échéance le '
          '${alertDay(a.day!)}.',
    AlertRule.savingsWithdrawn =>
      a.count == 1
          ? '1 retrait pendant ce cycle : ${money(a.amount)}.'
          : '${a.count} retraits pendant ce cycle : ${money(a.amount)}.',
    AlertRule.commitment =>
      '${habitText(HabitKind.fromCode(a.subject!)).name} : à surveiller.',
    AlertRule.habitSignal => () {
      final k = HabitSignalKind.fromCode(a.subject!);
      return '${signalName(k)} : ${signalFinding(k, a.count!)}';
    }(),
    AlertRule.monthlyReview =>
      'Le cycle terminé le ${alertDay(a.day!)} est à revoir.',
    AlertRule.weeklyReview =>
      'La semaine terminée le ${alertDay(a.day!)} est à revoir.',
    AlertRule.purchaseReady =>
      '« ${a.subject} » : ${money(a.amount)}. Acheter, reporter ou '
          'abandonner ?',
    AlertRule.cycleEnd =>
      // Vrai le dernier jour du cycle comme bien après.
      'Cycle jusqu\'au ${alertDay(a.day!)} : vérifiez vos soldes, puis '
          'clôturez-le.',
    AlertRule.titheSunday => '${money(a.amount)} de dîme réservée.',
    AlertRule.dailyEntry =>
      'Rien n\'est enregistré pour aujourd\'hui. Si rien ne s\'est '
          'passé, confirmez la journée dans « Habitudes et bilans ».',
  };
}
