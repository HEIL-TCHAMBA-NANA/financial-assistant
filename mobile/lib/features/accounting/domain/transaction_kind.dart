/// Types de transaction (table de référence `transaction_kinds`).
///
/// V0.1 lot 2 : JOURNAL_ENTRY, REVERSAL. Lot 3 (schéma v3) : ouverture,
/// transfert, frais, ajustement de rapprochement.
enum TransactionKind {
  journalEntry('JOURNAL_ENTRY'),
  reversal('REVERSAL'),
  openingBalance('OPENING_BALANCE'),
  transfer('TRANSFER'),
  fee('FEE'),
  reconciliationAdjustment('RECONCILIATION_ADJUSTMENT'),
  // Lot 4 (schéma v4) : opérations ordinaires.
  income('INCOME'),
  expense('EXPENSE'),
  expenseRefund('EXPENSE_REFUND');

  const TransactionKind(this.code);

  final String code;

  static TransactionKind fromCode(String code) =>
      values.firstWhere((k) => k.code == code);
}
