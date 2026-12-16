import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/features/coach/domain/habits.dart';

/// Nom et règle d'un indicateur (INV-044).
typedef HabitText = ({String name, String rule});

HabitText habitText(HabitKind k) => switch (k) {
  HabitKind.entry => (
    name: 'Saisie régulière',
    rule:
        'Jours avec au moins une opération, ou confirmés sans opération, sur '
        'les $habitDays derniers jours. Tenu à partir de 8 jours sur 10.',
  ),
  HabitKind.reconciliation => (
    name: 'Soldes vérifiés',
    rule:
        'Semaines où chaque portefeuille actif a été rapproché, sur les 4 '
        'dernières. Tenu à partir de 3 sur 4.',
  ),
  HabitKind.caps => (
    name: 'Plafonds respectés',
    rule:
        'Plafonds de ce cycle non dépassés. Les dépenses essentielles ne '
        'comptent pas contre vous.',
  ),
  HabitKind.savings => (
    name: 'Savings préservée',
    rule:
        'Retraits justifiés de ce cycle. Les dépenses essentielles et les '
        'opérations annulées ne comptent pas.',
  ),
  HabitKind.goals => (
    name: 'Objectifs alimentés',
    rule:
        'Objectifs en cours ayant reçu de l\'argent pendant ce cycle. Tenu '
        'dès un objectif. Sans revenu, rien n\'est attendu.',
  ),
  HabitKind.purchases => (
    name: 'Délais de réflexion',
    rule:
        'Achats décidés après la fin du délai conseillé, depuis '
        '$purchaseDays jours. Les urgences n\'ont pas de délai.',
  ),
};

String habitStateText(HabitState s) => switch (s) {
  HabitState.kept => 'Tenu',
  HabitState.watch => 'À surveiller',
  HabitState.unknown => 'Pas encore mesurable',
};

/// Données utilisées.
String habitFinding(HabitIndicator i) {
  final base = switch (i.kind) {
    HabitKind.entry => '${i.done} jour(s) couvert(s) sur ${i.total}',
    HabitKind.reconciliation =>
      '${i.done} semaine(s) vérifiée(s) sur ${i.total}',
    HabitKind.caps =>
      i.total == 0
          ? 'Aucun plafond choisi pour ce cycle'
          : '${i.done} plafond(s) respecté(s) sur ${i.total}',
    HabitKind.savings =>
      i.done == 0
          ? 'Aucun retrait à signaler pendant ce cycle'
          : '${i.done} retrait(s) : ${formatXaf(i.amount ?? BigInt.zero)}',
    HabitKind.goals =>
      i.total == 0
          ? 'Aucun objectif en cours'
          : '${i.done} objectif(s) alimenté(s) sur ${i.total}',
    HabitKind.purchases =>
      i.total == 0
          ? 'Aucun achat avec délai'
          : '${i.done} délai(s) respecté(s) sur ${i.total}',
  };
  return i.exempted == 0
      ? '$base.'
      : '$base. ${i.exempted} cas essentiel(s) mis à part.';
}

String signalName(HabitSignalKind k) => switch (k) {
  HabitSignalKind.hastyPurchases => 'Achats peut-être impulsifs',
  HabitSignalKind.repeatedOverruns => 'Dépassements répétés',
  HabitSignalKind.repeatedWithdrawals => 'Retraits répétés de Savings',
};

/// Constat seul : l'application ne connaît pas les raisons (AC-098-01).
String signalFinding(HabitSignalKind k, int count) => switch (k) {
  HabitSignalKind.hastyPurchases =>
    '$count achats décidés avant la fin du délai, depuis $signalDays jours.',
  HabitSignalKind.repeatedOverruns =>
    count == 1
        ? '1 plafond dépassé pendant au moins 2 des 3 derniers cycles.'
        : '$count plafonds dépassés pendant au moins 2 des 3 derniers cycles.',
  HabitSignalKind.repeatedWithdrawals =>
    '$count retraits non essentiels depuis $signalDays jours.',
};

String levelName(CoachLevel? l) => switch (l) {
  null => 'Adaptatif',
  CoachLevel.discreet => 'Discret',
  CoachLevel.balanced => 'Équilibré',
  CoachLevel.demanding => 'Exigeant',
};

String levelDetail(CoachLevel? l) => switch (l) {
  null => 'S\'ajuste à vos habitudes répétées, et dit pourquoi.',
  CoachLevel.discreet =>
    'Sans rappel de saisie, de bilan de la semaine ni de plafond approché.',
  CoachLevel.balanced => 'Tous les rappels, sans les signaux potentiels.',
  CoachLevel.demanding => 'Tous les rappels et les signaux potentiels.',
};

String levelReasonText(LevelReason r) => switch (r) {
  LevelReason.chosen => 'Vous avez choisi ce niveau.',
  LevelReason.signals =>
    'Un même fait s\'est répété : voir les signaux potentiels.',
  LevelReason.regular =>
    'Depuis $habitDays jours, vos saisies et vos vérifications sont '
        'régulières.',
  LevelReason.standard => 'Aucun comportement répété ne demande de changement.',
};
