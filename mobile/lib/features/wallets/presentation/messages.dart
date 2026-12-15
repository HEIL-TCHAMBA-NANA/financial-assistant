import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_error.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/wallets/domain/wallet_error.dart';

/// Messages d'erreur clairs, sans détail technique ni valeur sensible.
String errorMessage(Object error) => switch (error) {
  WalletException(:final code) => switch (code) {
    WalletErrorCode.walletNotFound => 'Ce portefeuille est introuvable.',
    WalletErrorCode.walletArchived =>
      'Ce portefeuille est archivé. Réactivez-le pour l\'utiliser.',
    WalletErrorCode.walletNotArchived => 'Ce portefeuille est déjà actif.',
    WalletErrorCode.invalidLabel =>
      'Le libellé doit contenir de 1 à 60 caractères, sur une seule ligne.',
    WalletErrorCode.labelUnchanged => 'Ce portefeuille porte déjà ce nom.',
    WalletErrorCode.invalidNote =>
      'La note ne peut pas dépasser 280 caractères.',
    WalletErrorCode.invalidAmount =>
      'Montant invalide : saisissez un nombre entier positif de FCFA.',
    WalletErrorCode.sameWallet =>
      'Choisissez un portefeuille de destination différent.',
    WalletErrorCode.currencyMismatch =>
      'Les deux portefeuilles doivent avoir la même devise.',
    WalletErrorCode.negativeBalanceConfirmationRequired =>
      'Cette opération rendrait le solde négatif : confirmation requise.',
    WalletErrorCode.openingAlreadyExists =>
      'Ce portefeuille a déjà un solde d\'ouverture. Corrigez-le plutôt.',
    WalletErrorCode.openingNegativeForbidden =>
      'Un solde d\'ouverture ne peut pas être négatif.',
    WalletErrorCode.noActiveOpening =>
      'Ce portefeuille n\'a pas de solde d\'ouverture à corriger.',
    WalletErrorCode.balanceNotZero =>
      'Le solde doit être nul pour archiver : transférez ou rapprochez '
          'd\'abord les fonds.',
    WalletErrorCode.reconciliationNotFound => 'Contrôle introuvable.',
    WalletErrorCode.reconciliationNotAdjustable =>
      'Ce contrôle ne peut pas être ajusté.',
    WalletErrorCode.staleReconciliation =>
      'Le portefeuille a changé depuis ce contrôle. Refaites le contrôle '
          'avant d\'ajuster.',
    WalletErrorCode.causeReviewRequired =>
      'Recherchez d\'abord la cause de l\'écart, puis cochez la case.',
    WalletErrorCode.adjustmentNotConfirmed =>
      'L\'ajustement doit être confirmé.',
    WalletErrorCode.instrumentNotFound => 'Instrument introuvable.',
    WalletErrorCode.instrumentNotActive => 'Cet instrument est déjà désactivé.',
    WalletErrorCode.idempotencyConflict =>
      'Cette demande a déjà été utilisée pour une autre opération. '
          'Recommencez la saisie.',
  },
  AccountingException(:final code) => switch (code) {
    AccountingErrorCode.futureDate =>
      'Une opération réellement effectuée ne peut pas être datée du futur.',
    AccountingErrorCode.balanceOutOfRange =>
      'Le solde dépasserait la limite autorisée.',
    AccountingErrorCode.accountArchived =>
      'Un portefeuille concerné est archivé. Réactivez-le d\'abord.',
    AccountingErrorCode.idempotencyConflict =>
      'Cette demande a déjà été utilisée pour une autre opération. '
          'Recommencez la saisie.',
    _ => 'Opération refusée (${code.code}).',
  },
  BudgetException(code: BudgetErrorCode.envelopeArchived) =>
    'Cette enveloppe est archivée. Choisissez-en une autre.',
  BudgetException(code: BudgetErrorCode.envelopeNotFound) =>
    'Enveloppe introuvable.',
  BudgetException() =>
    'Le registre budgétaire a refusé l\'opération. Aucune donnée n\'a été '
        'modifiée.',
  MoneyException() => 'Montant invalide ou hors limite.',
  _ => 'Une erreur inattendue est survenue. Aucune donnée n\'a été modifiée.',
};
