import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_error.dart';
import 'package:financial_assistant/features/accounting/domain/transaction_kind.dart';

/// Commandes comptables (US-010, US-012, US-014) et leur charge canonique
/// (ADR-068). Validation pure, sans accès à la base.
enum PostingSide {
  debit('DEBIT'),
  credit('CREDIT');

  const PostingSide(this.code);

  final String code;

  PostingSide get opposite => this == debit ? credit : debit;

  static PostingSide fromCode(String code) =>
      values.firstWhere((s) => s.code == code);
}

final class PostingLine {
  const PostingLine({
    required this.accountId,
    required this.side,
    required this.amount,
  });

  final String accountId;
  final PostingSide side;

  /// Strictement positif; le sens porte le signe.
  final Money amount;
}

/// Une clé d'idempotence : 8 à 128 caractères `[A-Za-z0-9._:-]`.
final idempotencyKeyPattern = RegExp(r'^[A-Za-z0-9._:\-]{8,128}$');

/// Nombre maximal de lignes par écriture (borne aussi les sommes SQL).
const maxPostingsPerEntry = 100;

void _checkKey(String key) {
  if (!idempotencyKeyPattern.hasMatch(key)) {
    throw const AccountingException(AccountingErrorCode.invalidIdempotencyKey);
  }
}

/// Date métier tronquée à la milliseconde, en UTC (forme stockée).
int _epochMs(DateTime t) => t.toUtc().millisecondsSinceEpoch;

final class PostEntryCommand {
  const PostEntryCommand({
    required this.ownerId,
    required this.idempotencyKey,
    required this.occurredAt,
    required this.currency,
    required this.lines,
    this.kind = TransactionKind.journalEntry,
  });

  final String ownerId;
  final String idempotencyKey;
  final DateTime occurredAt;
  final Currency currency;
  final List<PostingLine> lines;

  /// Type de la transaction ; une contre-passation passe par
  /// [ReverseTransactionCommand], jamais par une écriture directe.
  final TransactionKind kind;

  int get occurredAtMs => _epochMs(occurredAt);

  /// Règles indépendantes de la base : clé, 2 à 100 lignes, montants
  /// strictement positifs dans la devise de l'écriture, débits = crédits.
  void validate() {
    _checkKey(idempotencyKey);
    if (kind == TransactionKind.reversal) {
      throw const AccountingException(AccountingErrorCode.notReversible);
    }
    if (lines.length < 2) {
      throw const AccountingException(AccountingErrorCode.tooFewPostings);
    }
    if (lines.length > maxPostingsPerEntry) {
      throw const AccountingException(AccountingErrorCode.tooManyPostings);
    }
    var balance = MoneyAggregate.zero(currency);
    for (final line in lines) {
      if (line.amount.currency != currency) {
        throw const AccountingException(AccountingErrorCode.currencyMismatch);
      }
      if (!line.amount.isPositive) {
        throw const AccountingException(
          AccountingErrorCode.invalidPostingAmount,
        );
      }
      balance = line.side == PostingSide.debit
          ? balance.add(line.amount)
          : balance.add(-line.amount);
    }
    if (!balance.isZero) {
      throw const AccountingException(AccountingErrorCode.unbalanced);
    }
  }

  /// Charge canonique : l'ordre des lignes est significatif (numéros de
  /// ligne), la clé d'idempotence et les identifiants générés en sont exclus.
  Map<String, Object> canonicalPayload() => {
    'command': 'post_journal_entry',
    'version': '1',
    'owner_id': ownerId,
    'kind': kind.code,
    'occurred_at_ms': '$occurredAtMs',
    'currency': currency.code,
    'lines': [
      for (final line in lines)
        {
          'account_id': line.accountId,
          'side': line.side.code,
          'amount': line.amount.toDecimalString(),
        },
    ],
  };
}

final class ReverseTransactionCommand {
  const ReverseTransactionCommand({
    required this.ownerId,
    required this.idempotencyKey,
    required this.transactionId,
    required this.occurredAt,
  });

  final String ownerId;
  final String idempotencyKey;
  final String transactionId;
  final DateTime occurredAt;

  int get occurredAtMs => _epochMs(occurredAt);

  void validate() => _checkKey(idempotencyKey);

  Map<String, Object> canonicalPayload() => {
    'command': 'reverse_transaction',
    'version': '1',
    'owner_id': ownerId,
    'transaction_id': transactionId,
    'occurred_at_ms': '$occurredAtMs',
  };
}
