import 'package:financial_assistant/features/accounting/domain/accounting_error.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/obligations/domain/obligation.dart';
import 'package:financial_assistant/features/wallets/domain/wallet_error.dart';

/// Messages clairs, sans détail technique ni nom de personne.
String obligationErrorMessage(Object error) => switch (error) {
  ObligationException(:final code) => switch (code) {
    ObligationErrorCode.notFound => 'Dette ou prêt introuvable.',
    ObligationErrorCode.invalidAmount =>
      'Montant invalide : saisissez un nombre entier positif de FCFA.',
    ObligationErrorCode.invalidDueDate =>
      'L\'échéance ne peut pas précéder la date de l\'opération.',
    ObligationErrorCode.beforeOrigin =>
      'Cette date précède celle de la dette ou du prêt.',
    ObligationErrorCode.exceedsRemaining =>
      'Le montant dépasse ce qui reste dû.',
    ObligationErrorCode.closed => 'Il ne reste plus rien à payer ici.',
    ObligationErrorCode.hasPayments =>
      'Annulez d\'abord les remboursements ou la perte enregistrés.',
    ObligationErrorCode.operationNotActive =>
      'Cette opération est déjà annulée.',
    ObligationErrorCode.notReceivable =>
      'Seul un prêt accordé peut être passé en perte.',
    ObligationErrorCode.duplicateCounterparty => 'Ce nom existe déjà.',
    ObligationErrorCode.negativeBalanceConfirmationRequired =>
      'Cette opération rendrait le solde négatif : confirmation requise.',
    ObligationErrorCode.idempotencyConflict =>
      'Cette demande a déjà servi à une autre opération. Recommencez.',
  },
  WalletException(code: WalletErrorCode.invalidLabel) =>
    'Le nom doit contenir de 1 à 60 caractères, sur une seule ligne.',
  WalletException(code: WalletErrorCode.invalidNote) =>
    'La note ne peut pas dépasser 280 caractères.',
  WalletException(code: WalletErrorCode.walletNotFound) =>
    'Portefeuille introuvable.',
  AccountingException(code: AccountingErrorCode.futureDate) =>
    'Une opération réellement effectuée ne peut pas être datée du futur.',
  AccountingException(code: AccountingErrorCode.accountArchived) =>
    'Le portefeuille est archivé. Réactivez-le d\'abord.',
  AccountingException(code: AccountingErrorCode.balanceOutOfRange) =>
    'Le solde dépasserait la limite autorisée.',
  BudgetException(code: BudgetErrorCode.envelopeArchived) =>
    'Cette enveloppe est archivée. Choisissez-en une autre.',
  BudgetException(code: BudgetErrorCode.derogationRequired) =>
    'Cette sortie de Savings demande une justification.',
  BudgetException(code: BudgetErrorCode.invalidReason) =>
    'La justification doit contenir de 1 à 280 caractères.',
  _ => 'Opération refusée. Aucune donnée n\'a été modifiée.',
};
