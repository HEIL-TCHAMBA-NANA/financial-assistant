import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/ids/id_generator.dart';

/// Accès SQL brut pour éprouver contraintes et triggers sans passer par le
/// service (seconde ligne de défense, ADR-066). Données fictives.
final class SqlFixture {
  SqlFixture(this.db);

  final AppDatabase db;
  static const ids = SecureUuidGenerator();

  Future<void> exec(String sql, [List<Object?> args = const []]) =>
      db.customStatement(sql, args);

  Future<List<QueryRow>> select(String sql, [List<Object?> args = const []]) =>
      db
          .customSelect(sql, variables: [for (final a in args) Variable(a)])
          .get();

  Future<int> count(String table) async =>
      (await select('SELECT count(*) AS n FROM $table')).single.read<int>('n');

  Future<String> owner() async {
    final id = ids.newId();
    await exec('INSERT INTO users (id, created_at) VALUES (?, 0)', [id]);
    return id;
  }

  Future<String> account(
    String owner, {
    String function = 'WALLET',
    String family = 'ASSET',
    String currency = 'XAF',
  }) async {
    final id = ids.newId();
    await exec(
      'INSERT INTO accounts (id, owner_id, family, function, currency, '
      'created_at) VALUES (?, ?, ?, ?, ?, 0)',
      [id, owner, family, function, currency],
    );
    return id;
  }

  /// Transaction DRAFT + écriture; renvoie (transaction, écriture).
  Future<(String, String)> draft(
    String owner, {
    String currency = 'XAF',
    String kind = 'JOURNAL_ENTRY',
    String? reversalOf,
  }) async {
    final tx = ids.newId();
    final entry = ids.newId();
    await exec(
      'INSERT INTO transactions (id, owner_id, kind, status, idempotency_key, '
      'payload_hash, occurred_at, recorded_at, reversal_of) '
      "VALUES (?, ?, ?, 'DRAFT', ?, ?, 0, 0, ?)",
      [tx, owner, kind, 'key-$tx', 'a' * 64, reversalOf],
    );
    await exec(
      'INSERT INTO journal_entries (id, transaction_id, owner_id, currency) '
      'VALUES (?, ?, ?, ?)',
      [entry, tx, owner, currency],
    );
    return (tx, entry);
  }

  Future<void> posting(
    String entry,
    String owner,
    String account,
    int lineNo,
    String side,
    Object amount, {
    String currency = 'XAF',
  }) => exec(
    'INSERT INTO postings (id, entry_id, owner_id, currency, account_id, '
    'line_no, side, amount_minor) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
    [ids.newId(), entry, owner, currency, account, lineNo, side, amount],
  );

  Future<void> post(String tx) => exec(
    "UPDATE transactions SET status = 'POSTED', posted_at = 1 WHERE id = ?",
    [tx],
  );

  /// Écriture validée : débit [debit] / crédit [credit] de [amount].
  Future<(String, String)> postedEntry(
    String owner,
    String debit,
    String credit,
    int amount,
  ) async {
    final (tx, entry) = await draft(owner);
    await posting(entry, owner, debit, 1, 'DEBIT', amount);
    await posting(entry, owner, credit, 2, 'CREDIT', amount);
    await post(tx);
    return (tx, entry);
  }
}

/// Attend un échec SQLite dont le message contient [code].
Matcher throwsSql(String code) => throwsA(
  predicate((e) => e.toString().contains(code), 'erreur SQLite « $code »'),
);
