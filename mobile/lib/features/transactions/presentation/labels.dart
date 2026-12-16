import 'package:financial_assistant/features/accounting/domain/transaction_kind.dart';
import 'package:financial_assistant/features/transactions/domain/operation.dart';

String kindLabel(TransactionKind k) => switch (k) {
  TransactionKind.income => 'Revenu',
  TransactionKind.expense => 'Dépense',
  TransactionKind.expenseRefund => 'Remboursement de dépense',
  TransactionKind.transfer => 'Transfert',
  TransactionKind.fee => 'Frais',
  TransactionKind.feeRefund => 'Remboursement de frais',
  TransactionKind.openingBalance => 'Solde d\'ouverture',
  TransactionKind.reconciliationAdjustment => 'Ajustement de rapprochement',
  TransactionKind.reversal => 'Annulation (contre-passation)',
  TransactionKind.journalEntry => 'Écriture',
  TransactionKind.borrowing => 'Emprunt reçu',
  TransactionKind.debtRepayment => 'Remboursement de ma dette',
  TransactionKind.lending => 'Prêt accordé',
  TransactionKind.loanCollection => 'Remboursement reçu d\'un prêt',
  TransactionKind.receivableWriteOff => 'Prêt passé en perte',
  TransactionKind.obligationOpening => 'Dette ou prêt déjà existant',
};

/// Effet net sur les portefeuilles (somme des mouvements).
BigInt netMovement(HistoryItem i) =>
    i.movements.fold(BigInt.zero, (t, m) => t + BigInt.from(m.amount.minor));

/// Portefeuilles concernés, de la source (sortie) vers la destination
/// (entrée) : l'ordre de lecture en base n'est pas garanti (défaut R-1 de
/// la recette V0.2.1, où un transfert s'affichait à l'envers).
String movementsText(HistoryItem i) {
  final ordered = [...i.movements]
    ..sort((a, b) => a.amount.minor.compareTo(b.amount.minor));
  return ordered.map((m) => m.walletLabel).toSet().join(' → ');
}

/// Date civile JJ/MM/AAAA (date réelle de l'opération).
String civilDate(String? isoDay) {
  if (isoDay == null) return '';
  final p = isoDay.split('-');
  return '${p[2]}/${p[1]}/${p[0]}';
}
