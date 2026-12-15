/// Codes d'erreur du module portefeuilles (stables, sans valeur).
enum WalletErrorCode {
  walletNotFound('WALLET_NOT_FOUND'),
  walletArchived('WALLET_ARCHIVED'),
  walletNotArchived('WALLET_NOT_ARCHIVED'),
  invalidLabel('INVALID_LABEL'),
  labelUnchanged('LABEL_UNCHANGED'),
  invalidNote('INVALID_NOTE'),
  invalidAmount('INVALID_AMOUNT'),
  sameWallet('SAME_WALLET'),
  currencyMismatch('CURRENCY_MISMATCH'),
  negativeBalanceConfirmationRequired('NEGATIVE_BALANCE_CONFIRMATION_REQUIRED'),
  openingAlreadyExists('OPENING_ALREADY_EXISTS'),
  openingNegativeForbidden('OPENING_NEGATIVE_FORBIDDEN'),
  noActiveOpening('NO_ACTIVE_OPENING'),
  balanceNotZero('BALANCE_NOT_ZERO'),
  reconciliationNotFound('RECONCILIATION_NOT_FOUND'),
  reconciliationNotAdjustable('RECONCILIATION_NOT_ADJUSTABLE'),
  staleReconciliation('STALE_RECONCILIATION'),
  causeReviewRequired('CAUSE_REVIEW_REQUIRED'),
  adjustmentNotConfirmed('ADJUSTMENT_NOT_CONFIRMED'),
  instrumentNotFound('INSTRUMENT_NOT_FOUND'),
  instrumentNotActive('INSTRUMENT_NOT_ACTIVE'),
  idempotencyConflict('IDEMPOTENCY_CONFLICT');

  const WalletErrorCode(this.code);

  final String code;
}

final class WalletException implements Exception {
  const WalletException(this.code);

  final WalletErrorCode code;

  @override
  String toString() => 'WalletException(${code.code})';
}
