import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/accounting/domain/account.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_error.dart';
import 'package:financial_assistant/features/accounting/domain/commands.dart';
import 'package:financial_assistant/features/accounting/infrastructure/sqlite_accounting_ledger.dart';

/// Conservation des résultats comptables après fermeture et réouverture
/// d'une base fichier : soldes, statuts, liens de contre-passation,
/// idempotence et refus de double contre-passation. Données fictives.
const xaf = Currency.xaf;
final when = DateTime.utc(2026, 12, 6);

void main() {
  test('résultats identiques après réouverture', () async {
    final dir = await Directory.systemTemp.createTemp('fa_persist_');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/ledger.db');

    PostingLine l(Account a, PostingSide s, int v) =>
        PostingLine(accountId: a.id, side: s, amount: Money(v, xaf));

    // Première session.
    var db = AppDatabase(NativeDatabase(file));
    var ledger = SqliteAccountingLedger(db);
    final owner = await ledger.createOwner();
    final g = await ledger.ensureGenericAccounts(owner, xaf);
    final cash = await ledger.openAccount(
      ownerId: owner,
      function: AccountFunction.wallet,
      currency: xaf,
    );
    final income = g[AccountFunction.generalIncome]!;
    final big = PostEntryCommand(
      ownerId: owner,
      idempotencyKey: 'persist-01',
      occurredAt: when,
      currency: xaf,
      lines: [
        l(cash, PostingSide.debit, Money.maxAbsMinor),
        l(income, PostingSide.credit, Money.maxAbsMinor),
      ],
    );
    final spend = PostEntryCommand(
      ownerId: owner,
      idempotencyKey: 'persist-02',
      occurredAt: when,
      currency: xaf,
      lines: [
        l(
          g[AccountFunction.generalExpense]!,
          PostingSide.debit,
          Money.maxAbsMinor,
        ),
        l(cash, PostingSide.credit, Money.maxAbsMinor),
      ],
    );
    final first = await ledger.post(big);
    await ledger.post(spend);
    final again = await ledger.post(
      PostEntryCommand(
        ownerId: owner,
        idempotencyKey: 'persist-03',
        occurredAt: when,
        currency: xaf,
        lines: [
          l(cash, PostingSide.debit, Money.maxAbsMinor),
          l(income, PostingSide.credit, Money.maxAbsMinor),
        ],
      ),
    );
    final rev = ReverseTransactionCommand(
      ownerId: owner,
      idempotencyKey: 'persist-r1',
      transactionId: first.transactionId,
      occurredAt: when,
    );
    final reversal = await ledger.reverse(rev);

    Future<Map<String, String>> snapshot(SqliteAccountingLedger x) async => {
      for (final a in [...g.values, cash])
        a.function.code + (a == cash ? '/cash' : ''): (await x.balanceOf(
          owner,
          a.id,
        )).toDecimalString(),
    };
    Future<List<String>> statuses(AppDatabase d) async => [
      for (final r
          in await d
              .customSelect(
                'SELECT id, status, coalesce(reversal_of, \'-\') AS ref, '
                'payload_hash FROM transactions ORDER BY id',
              )
              .get())
        '${r.read<String>('id')}:${r.read<String>('status')}:'
            '${r.read<String>('ref')}:${r.read<String>('payload_hash')}',
    ];
    final before = await snapshot(ledger);
    final statusBefore = await statuses(db);
    expect(before['GENERAL_INCOME'], '1000000000000000');
    expect(before['WALLET/cash'], '0');
    await db.close();

    // Seconde session : mêmes résultats, aucune migration rejouée.
    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    ledger = SqliteAccountingLedger(db);
    expect(await snapshot(ledger), before);
    expect(await statuses(db), statusBefore);
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), AppDatabase.latestVersion);

    // Idempotence conservée : rejeux reconnus, conflit détecté.
    final replay = await ledger.post(big);
    expect(replay.replayed, isTrue);
    expect(replay.transactionId, first.transactionId);
    final revReplay = await ledger.reverse(rev);
    expect(revReplay.replayed, isTrue);
    expect(revReplay.transactionId, reversal.transactionId);
    await expectLater(
      ledger.post(
        PostEntryCommand(
          ownerId: owner,
          idempotencyKey: 'persist-01',
          occurredAt: when,
          currency: xaf,
          lines: [
            l(cash, PostingSide.debit, 1),
            l(income, PostingSide.credit, 1),
          ],
        ),
      ),
      throwsA(
        isA<AccountingException>().having(
          (e) => e.code,
          'code',
          AccountingErrorCode.idempotencyConflict,
        ),
      ),
    );
    // Double contre-passation toujours refusée.
    await expectLater(
      ledger.reverse(
        ReverseTransactionCommand(
          ownerId: owner,
          idempotencyKey: 'persist-r2',
          transactionId: first.transactionId,
          occurredAt: when,
        ),
      ),
      throwsA(
        isA<AccountingException>().having(
          (e) => e.code,
          'code',
          AccountingErrorCode.alreadyReversed,
        ),
      ),
    );
    expect(again.replayed, isFalse);
    expect(await snapshot(ledger), before, reason: 'aucun effet des refus');
  });
}
