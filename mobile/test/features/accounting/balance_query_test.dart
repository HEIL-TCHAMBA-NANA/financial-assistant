import 'package:drift/drift.dart' show Variable;
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/accounting/domain/account.dart';
import 'package:financial_assistant/features/accounting/domain/commands.dart';
import 'package:financial_assistant/features/accounting/infrastructure/sqlite_accounting_ledger.dart';

/// Le solde écarte les écritures non validées au lieu de relire la
/// transaction de chaque ligne (ADR-102) : même résultat.
void main() {
  const xaf = Currency.xaf;
  const counted = {'POSTED', 'REVERSED'};
  const uncounted = {'DRAFT', 'PENDING_CONFIRMATION', 'REJECTED', 'CANCELLED'};

  late AppDatabase db;
  setUp(() => db = AppDatabase.inMemory());
  tearDown(() => db.close());

  test('les statuts du schéma sont tous classés', () async {
    final sql =
        (await db
                .customSelect(
                  "SELECT sql FROM sqlite_master WHERE name = 'transactions'",
                )
                .getSingle())
            .read<String>('sql');
    final list = RegExp(r'status IN \(([^)]*)\)').firstMatch(sql)!.group(1)!;
    expect(
      {for (final m in RegExp("'([A-Z_]+)'").allMatches(list)) m.group(1)},
      {...counted, ...uncounted},
      reason: 'nouveau statut : adapter _uncountedStatuses',
    );
  });

  test('une écriture non validée ne compte jamais', () async {
    final ledger = SqliteAccountingLedger(db);
    final owner = await ledger.createOwner();
    final generic = await ledger.ensureGenericAccounts(owner, xaf);
    final wallet = await ledger.openAccount(
      ownerId: owner,
      function: AccountFunction.wallet,
      currency: xaf,
    );
    final other = generic.values.first;
    Future<String> post(String key, int amount) async => (await ledger.post(
      PostEntryCommand(
        ownerId: owner,
        idempotencyKey: key,
        occurredAt: DateTime.utc(2026, 12, 6),
        currency: xaf,
        lines: [
          PostingLine(
            accountId: wallet.id,
            side: PostingSide.debit,
            amount: Money(amount, xaf),
          ),
          PostingLine(
            accountId: other.id,
            side: PostingSide.credit,
            amount: Money(amount, xaf),
          ),
        ],
      ),
    )).transactionId;

    await post('validee-1', 1000);
    final reversed = await post('validee-2', 70);
    await ledger.reverse(
      ReverseTransactionCommand(
        ownerId: owner,
        idempotencyKey: 'contre-1',
        transactionId: reversed,
        occurredAt: DateTime.utc(2026, 12, 6),
      ),
    );

    // Brouillons écrits directement, comme un arrêt entre deux étapes.
    var n = 0;
    for (final status in uncounted) {
      n++;
      final tx = '10000000-0000-4000-8000-00000000000$n';
      final entry = '20000000-0000-4000-8000-00000000000$n';
      await db.customInsert(
        'INSERT INTO transactions (id, owner_id, kind, status, '
        'idempotency_key, payload_hash, occurred_at, recorded_at) '
        "SELECT ?, owner_id, kind, 'DRAFT', ?, payload_hash, occurred_at, "
        "recorded_at FROM transactions WHERE idempotency_key = 'validee-1'",
        variables: [Variable(tx), Variable('brouillon-$n')],
      );
      await db.customInsert(
        'INSERT INTO journal_entries (id, transaction_id, owner_id, currency) '
        "VALUES (?, ?, ?, 'XAF')",
        variables: [Variable(entry), Variable(tx), Variable(owner)],
      );
      for (final (i, side, account) in [
        (1, 'DEBIT', wallet.id),
        (2, 'CREDIT', other.id),
      ]) {
        await db.customInsert(
          'INSERT INTO postings (id, entry_id, owner_id, currency, '
          "account_id, line_no, side, amount_minor) VALUES (?, ?, ?, 'XAF', "
          '?, ?, ?, 500)',
          variables: [
            Variable('3000000$i-0000-4000-8000-00000000000$n'),
            Variable(entry),
            Variable(owner),
            Variable(account),
            Variable(i),
            Variable(side),
          ],
        );
      }
      // Cycle de vie imposé par le schéma : DRAFT, PENDING_CONFIRMATION,
      // puis REJECTED ou CANCELLED.
      for (final status in [
        if (status != 'DRAFT') 'PENDING_CONFIRMATION',
        if (status == 'REJECTED' || status == 'CANCELLED') status,
      ]) {
        await db.customUpdate(
          'UPDATE transactions SET status = ? WHERE id = ?',
          variables: [Variable(status), Variable(tx)],
        );
      }
    }
    final stored = await db
        .customSelect('SELECT DISTINCT status FROM transactions')
        .get();
    expect(
      {for (final r in stored) r.read<String>('status')},
      {...counted, ...uncounted},
    );
    expect((await ledger.balanceOf(owner, wallet.id)).minor, BigInt.from(1000));
    expect(
      (await ledger.balanceOf(owner, other.id)).minor.abs(),
      BigInt.from(1000),
    );
  });
}
