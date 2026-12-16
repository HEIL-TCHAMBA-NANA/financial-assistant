import 'package:financial_assistant/features/accounting/domain/accounting_error.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';

/// Messages clairs pour les erreurs budgétaires, sans détail technique.
String budgetErrorText(BudgetErrorCode code) => switch (code) {
  BudgetErrorCode.envelopeNotFound => 'Enveloppe introuvable.',
  BudgetErrorCode.envelopeArchived =>
    'Cette enveloppe est archivée ou ne peut pas l\'être.',
  BudgetErrorCode.ruleMismatch =>
    'Cette opération a déjà été affectée autrement. Recommencez.',
  BudgetErrorCode.noActivePolicy =>
    'Aucune politique de répartition active : vérifiez les réglages.',
  BudgetErrorCode.invalidPolicy =>
    'La répartition doit couvrir les 5 enveloppes et totaliser 100 %.',
  BudgetErrorCode.invalidAmount =>
    'Montant invalide : saisissez un nombre entier positif de FCFA.',
  BudgetErrorCode.sameEnvelope =>
    'Choisissez une position de destination différente.',
  BudgetErrorCode.envelopeNotEmpty =>
    'Cette sous-enveloppe contient encore de l\'argent : réaffectez-le '
        'd\'abord.',
  BudgetErrorCode.invalidLabel =>
    'Le nom doit contenir de 1 à 60 caractères, sur une seule ligne.',
  BudgetErrorCode.idempotencyConflict =>
    'Cette demande a déjà servi à une autre commande. Recommencez.',
  BudgetErrorCode.derogationRequired =>
    'Cette sortie de Savings demande une justification.',
  BudgetErrorCode.invalidReason =>
    'La justification doit contenir de 1 à 280 caractères.',
  BudgetErrorCode.cycleNotClosable =>
    'Ce cycle ne peut pas encore être clôturé : il n\'est pas terminé ou un '
        'cycle précédent n\'est pas clôturé.',
  BudgetErrorCode.invalidClosure =>
    'Montants de clôture invalides : un versement ne peut pas dépasser le '
        'reste positif de l\'enveloppe.',
  BudgetErrorCode.invalidStartDay =>
    'Le jour de début doit être compris entre 1 et 28.',
  BudgetErrorCode.cycleChangePending =>
    'Un changement de jour de début est déjà prévu pour le prochain cycle.',
  BudgetErrorCode.invalidPlan =>
    'Plan invalide : prévoyez d\'abord un montant pour l\'enveloppe, puis '
        'pour ses catégories actives.',
  BudgetErrorCode.planBreakdownExceeds =>
    'Le total prévu par catégorie dépasse le montant prévu pour '
        'l\'enveloppe.',
  BudgetErrorCode.planCycleNotOpen =>
    'Seuls le cycle en cours et le suivant peuvent être planifiés.',
  BudgetErrorCode.planChanged =>
    'Le plan a changé entre-temps. Relisez-le, puis recommencez.',
  BudgetErrorCode.invalidThresholds =>
    'Les seuils doivent être compris entre 1 et 100 %, le premier plus petit '
        'que le second.',
  BudgetErrorCode.proposalChanged =>
    'Les enveloppes ont changé entre-temps. Relisez la nouvelle proposition.',
  BudgetErrorCode.alternativeUnavailable =>
    'Ce revenu ne peut pas être réparti autrement : il est annulé, déjà '
        'réparti autrement, ou n\'a pas suivi la politique.',
  BudgetErrorCode.alternativeUnchanged =>
    'Cette répartition est identique à celle déjà appliquée.',
  BudgetErrorCode.incomeSourceNotFound =>
    'Cette source de revenus est introuvable ou archivée.',
  BudgetErrorCode.incomeSourceDuplicate =>
    'Une autre source active porte déjà ce nom.',
  BudgetErrorCode.incomeSourceInUse =>
    'Un revenu est encore attendu de cette source : annulez d\'abord cette '
        'attente.',
  BudgetErrorCode.invalidSeason =>
    'Choisissez le premier et le dernier mois de la saison.',
  BudgetErrorCode.invalidExpectedDate =>
    'La date prévue doit être aujourd\'hui ou plus tard, dans les deux ans.',
  BudgetErrorCode.expectedIncomeClosed =>
    'Ce revenu attendu a déjà été reçu, annulé ou modifié.',
  BudgetErrorCode.incomeNotEligible =>
    'Ce revenu est annulé ou déjà relié à une autre attente.',
  BudgetErrorCode.goalNotFound => 'Objectif introuvable.',
  BudgetErrorCode.goalClosed => 'Cet objectif est déjà clôturé.',
  BudgetErrorCode.goalOpen =>
    'Un objectif utilise cette sous-enveloppe : clôturez-le d\'abord.',
  BudgetErrorCode.goalEnvelopeTaken =>
    'Cette sous-enveloppe sert déjà à un autre objectif.',
  BudgetErrorCode.emergencyGoalExists =>
    'Un fonds d\'urgence est déjà en cours.',
  BudgetErrorCode.invalidGoal => 'Choisissez de 1 à 24 mois.',
  BudgetErrorCode.invalidGoalDate =>
    'L\'échéance doit être aujourd\'hui ou plus tard, dans les 30 ans.',
  BudgetErrorCode.sourceInsufficient =>
    'Il n\'y a pas assez d\'argent à cet endroit dans ce portefeuille.',
  BudgetErrorCode.inconsistent =>
    'Le registre budgétaire a refusé l\'opération. Aucune donnée n\'a été '
        'modifiée.',
};

String budgetErrorMessage(Object error) => switch (error) {
  BudgetException(:final code) => budgetErrorText(code),
  AccountingException(code: AccountingErrorCode.accountArchived) =>
    'Le portefeuille est archivé. Réactivez-le d\'abord.',
  AccountingException(code: AccountingErrorCode.invalidIdempotencyKey) =>
    'Demande invalide. Recommencez.',
  _ => 'Une erreur inattendue est survenue. Aucune donnée n\'a été modifiée.',
};
