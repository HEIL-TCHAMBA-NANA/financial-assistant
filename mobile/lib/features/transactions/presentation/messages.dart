import 'package:financial_assistant/features/accounting/domain/accounting_error.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/transactions/domain/operation.dart';
import 'package:financial_assistant/features/wallets/domain/wallet_error.dart';

/// Messages clairs, sans détail technique ni valeur sensible.
String operationErrorMessage(Object error) => switch (error) {
  OperationException(:final code) => switch (code) {
    OperationErrorCode.categoryNotFound => 'Catégorie introuvable.',
    OperationErrorCode.categoryKindMismatch =>
      'Cette catégorie ne correspond pas à ce type d\'opération.',
    OperationErrorCode.categoryArchived =>
      'Cette catégorie est archivée. Choisissez-en une autre.',
    OperationErrorCode.duplicateCategory =>
      'Une catégorie active porte déjà ce nom (accents et majuscules ignorés).',
    OperationErrorCode.invalidLabel =>
      'Le nom doit contenir de 1 à 60 caractères, sur une seule ligne.',
    OperationErrorCode.invalidNote =>
      'La note ne peut pas dépasser 280 caractères.',
    OperationErrorCode.invalidAmount =>
      'Montant invalide : saisissez un nombre entier positif de FCFA.',
    OperationErrorCode.negativeBalanceConfirmationRequired =>
      'Cette opération rendrait le solde négatif : confirmation requise.',
    OperationErrorCode.operationNotFound => 'Opération introuvable.',
    OperationErrorCode.refundTargetInvalid =>
      'Seule une dépense active, ou des frais payés, se remboursent.',
    OperationErrorCode.refundExceedsRemaining =>
      'Le remboursement dépasse le montant encore remboursable.',
    OperationErrorCode.hasActiveRefunds =>
      'Cette opération a des remboursements actifs. Annulez-les d\'abord.',
    OperationErrorCode.notCorrectable =>
      'Seuls un revenu, une dépense ou un remboursement actifs se corrigent.',
    OperationErrorCode.notCancellable =>
      'Cette opération ne peut pas être annulée.',
    OperationErrorCode.refundCategoryFollowsExpense =>
      'La catégorie d\'un remboursement suit celle de la dépense : '
          'modifiez la dépense d\'origine.',
    OperationErrorCode.notEditable =>
      'Seule une opération active (revenu, dépense, remboursement) se modifie.',
    OperationErrorCode.idempotencyConflict =>
      'Cette demande a déjà servi à une autre opération. Recommencez.',
  },
  WalletException(code: WalletErrorCode.walletNotFound) =>
    'Portefeuille introuvable.',
  WalletException() => 'Opération refusée sur ce portefeuille.',
  AccountingException(:final code) => switch (code) {
    AccountingErrorCode.futureDate =>
      'Une opération réellement effectuée ne peut pas être datée du futur.',
    AccountingErrorCode.accountArchived =>
      'Le portefeuille est archivé. Réactivez-le d\'abord.',
    AccountingErrorCode.balanceOutOfRange =>
      'Le solde dépasserait la limite autorisée.',
    AccountingErrorCode.idempotencyConflict =>
      'Cette demande a déjà servi à une autre opération. Recommencez.',
    _ => 'Opération refusée (${code.code}).',
  },
  BudgetException(code: BudgetErrorCode.envelopeArchived) =>
    'Cette enveloppe est archivée. Choisissez-en une autre.',
  BudgetException(code: BudgetErrorCode.envelopeNotFound) =>
    'Enveloppe introuvable.',
  BudgetException() =>
    'Le registre budgétaire a refusé l\'opération. Aucune donnée n\'a été '
        'modifiée.',
  _ => 'Une erreur inattendue est survenue. Aucune donnée n\'a été modifiée.',
};
