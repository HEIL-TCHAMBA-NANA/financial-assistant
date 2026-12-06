/// Codes d'erreur comptables stables, partagés avec les scénarios JSON
/// (ADR-057) et, pour les contrôles doublés en SQL, avec les messages des
/// triggers (`RAISE(ABORT, 'CODE')`).
enum AccountingErrorCode {
  ownerNotFound('OWNER_NOT_FOUND'),
  accountNotFound('ACCOUNT_NOT_FOUND'),
  accountArchived('ACCOUNT_ARCHIVED'),
  ownerMismatch('OWNER_MISMATCH'),
  currencyMismatch('CURRENCY_MISMATCH'),
  invalidPostingAmount('INVALID_POSTING_AMOUNT'),
  tooFewPostings('ENTRY_TOO_FEW_POSTINGS'),
  tooManyPostings('ENTRY_TOO_MANY_POSTINGS'),
  unbalanced('ENTRY_UNBALANCED'),
  balanceOutOfRange('BALANCE_OUT_OF_RANGE'),
  invalidIdempotencyKey('INVALID_IDEMPOTENCY_KEY'),
  idempotencyConflict('IDEMPOTENCY_CONFLICT'),
  transactionNotFound('TRANSACTION_NOT_FOUND'),
  notReversible('NOT_REVERSIBLE'),
  alreadyReversed('ALREADY_REVERSED'),
  futureDate('FUTURE_DATE'),
  integrityViolation('INTEGRITY_VIOLATION'),
  storageBusy('STORAGE_BUSY'),
  storageError('STORAGE_ERROR');

  const AccountingErrorCode(this.code);

  final String code;
}

final class AccountingException implements Exception {
  const AccountingException(this.code);

  final AccountingErrorCode code;

  /// Message sans aucune valeur (ADR-058).
  @override
  String toString() => 'AccountingException(${code.code})';
}
