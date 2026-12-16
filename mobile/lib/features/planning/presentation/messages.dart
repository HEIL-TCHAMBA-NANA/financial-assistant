import 'package:financial_assistant/features/accounting/domain/accounting_error.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/planning/domain/recurrence.dart';
import 'package:financial_assistant/features/transactions/domain/operation.dart';
import 'package:financial_assistant/features/wallets/domain/wallet_error.dart';

/// Date courte JJ/MM/AAAA.
String shortDay(CivilDay d) => d.toString().split('-').reversed.join('/');

String rhythmText(RecurrenceRule r) => switch ((r.unit, r.every)) {
  (RecurrenceUnit.week, 1) => 'Chaque semaine',
  (RecurrenceUnit.week, final n) => 'Toutes les $n semaines',
  (RecurrenceUnit.month, 1) => 'Chaque mois',
  (RecurrenceUnit.month, 12) => 'Chaque année',
  (RecurrenceUnit.month, final n) => 'Tous les $n mois',
};

/// Messages clairs, sans détail technique.
String planningErrorMessage(Object error) => switch (error) {
  RecurrenceException(:final code) => switch (code) {
    RecurrenceErrorCode.notFound => 'Récurrence introuvable.',
    RecurrenceErrorCode.invalidAmount =>
      'Montant invalide : saisissez un nombre entier positif de FCFA.',
    RecurrenceErrorCode.invalidRule => 'Choisissez un rythme de 1 à 12.',
    RecurrenceErrorCode.invalidFirstDate =>
      'La première échéance doit être aujourd\'hui ou plus tard, dans les '
          'deux ans.',
    RecurrenceErrorCode.invalidEndDate =>
      'La fin ne peut pas être passée, ni précéder la première échéance.',
    RecurrenceErrorCode.invalidChoice =>
      'Un des choix n\'est plus disponible. Vérifiez le formulaire.',
    RecurrenceErrorCode.ended =>
      'Cette récurrence est terminée. Créez-en une nouvelle.',
    RecurrenceErrorCode.occurrenceClosed =>
      'Cette échéance n\'est plus à traiter.',
    RecurrenceErrorCode.operationNotEligible =>
      'Cette opération ne peut pas être reliée ici.',
    RecurrenceErrorCode.idempotencyConflict =>
      'Cette demande a déjà servi à une autre opération. Recommencez.',
  },
  WalletException(code: WalletErrorCode.invalidLabel) =>
    'Le nom doit contenir de 1 à 60 caractères, sur une seule ligne.',
  WalletException(code: WalletErrorCode.walletNotFound) =>
    'Portefeuille introuvable.',
  OperationException(code: OperationErrorCode.invalidNote) =>
    'La note ne peut pas dépasser 280 caractères.',
  OperationException(code: OperationErrorCode.categoryArchived) =>
    'La catégorie de cette récurrence est archivée. Modifiez la récurrence.',
  AccountingException(code: AccountingErrorCode.futureDate) =>
    'Une opération réellement effectuée ne peut pas être datée du futur.',
  AccountingException(code: AccountingErrorCode.accountArchived) =>
    'Le portefeuille est archivé. Choisissez-en un autre.',
  AccountingException(code: AccountingErrorCode.balanceOutOfRange) =>
    'Le solde dépasserait la limite autorisée.',
  BudgetException(code: BudgetErrorCode.envelopeArchived) =>
    'L\'enveloppe de cette récurrence est archivée. Modifiez la récurrence.',
  BudgetException(code: BudgetErrorCode.invalidReason) =>
    'La justification doit contenir de 1 à 280 caractères.',
  _ => 'Opération refusée. Aucune donnée n\'a été modifiée.',
};
