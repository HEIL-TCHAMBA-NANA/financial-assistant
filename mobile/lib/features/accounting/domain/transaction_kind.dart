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
  expenseRefund('EXPENSE_REFUND'),
  // Schéma v12 : dettes et créances (ADR-093).
  borrowing('BORROWING'),
  debtRepayment('DEBT_REPAYMENT'),
  lending('LENDING'),
  loanCollection('LOAN_COLLECTION'),
  receivableWriteOff('RECEIVABLE_WRITE_OFF'),
  obligationOpening('OBLIGATION_OPENING'),
  // Schéma v18 : remboursement de frais (ADR-101).
  feeRefund('FEE_REFUND');

  const TransactionKind(this.code);

  final String code;

  /// Opération d'une dette ou créance : se gère dans « Dettes et prêts ».
  bool get isObligation => const {
    borrowing,
    debtRepayment,
    lending,
    loanCollection,
    receivableWriteOff,
    obligationOpening,
  }.contains(this);

  static TransactionKind fromCode(String code) =>
      values.firstWhere((k) => k.code == code);
}
