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
