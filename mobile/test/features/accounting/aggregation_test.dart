import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/accounting/domain/account.dart';
import 'package:financial_assistant/features/accounting/domain/commands.dart';
import 'package:financial_assistant/features/accounting/infrastructure/sqlite_accounting_ledger.dart';

import '../../support/gen.dart';

/// ADR-069 : agrégation par paquets — partition déterministe (ni omission
/// ni doublon), débits et crédits mêlés, lecture cohérente pendant une
/// écriture concurrente. Données fictives.
const xaf = Currency.xaf;
final when = DateTime.utc(2026, 12, 6);

PostingLine line(Account a, PostingSide side, int amount) =>
    PostingLine(accountId: a.id, side: side, amount: Money(amount, xaf));

void main() {
  test('taille de paquet hors de 1..9000 refusée', () {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    for (final bad in [0, -1, SqliteAccountingLedger.sumBucketRows + 1]) {
      expect(
        () => SqliteAccountingLedger(db, bucketRows: bad),
        throwsArgumentError,
      );
    }
  });

  test('paquets de 1, 2, 7, 64 et 9000 lignes : même solde, égal à la '
      'somme ligne par ligne (graine $propertySeed)', () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    final ledger = SqliteAccountingLedger(db);
    final gen = Gen(propertySeed);
    final owner = await ledger.createOwner();
    final generic = await ledger.ensureGenericAccounts(owner, xaf);
    final wallets = [
      for (var i = 0; i < 3; i++)
        await ledger.openAccount(
          ownerId: owner,
          function: AccountFunction.wallet,
          currency: xaf,
        ),
    ];
    final accounts = [...generic.values, ...wallets];

    // 120 écritures aléatoires, débits et crédits sur tous les comptes,
    // plus quelques échecs (rowid consommés puis annulés) et contre-passations.
    final posted = <String>[];
    for (var i = 0; i < 120; i++) {
      final a = accounts[gen.intInRange(0, accounts.length - 1)];
      final b = accounts[gen.intInRange(0, accounts.length - 1)];
      final c = accounts[gen.intInRange(0, accounts.length - 1)];
      final x = gen.intInRange(1, 50000);
      final y = gen.intInRange(1, 50000);
      final r = await ledger.post(
        PostEntryCommand(
          ownerId: owner,
          idempotencyKey: 'agg-$i-key',
          occurredAt: when,
          currency: xaf,
          lines: [
            line(a, PostingSide.debit, x + y),
            line(b, PostingSide.credit, x),
            line(c, PostingSide.credit, y),
          ],
        ),
      );
      posted.add(r.transactionId);
      if (i % 17 == 0) {
        await expectLater(
          ledger.post(
            PostEntryCommand(
              ownerId: owner,
              idempotencyKey: 'agg-$i-bad',
              occurredAt: when,
              currency: xaf,
              lines: [
                line(a, PostingSide.debit, 1),
                line(b, PostingSide.credit, 2),
              ],
            ),
          ),
          throwsA(anything),
        );
      }
      if (i % 13 == 0) {
        await ledger
            .reverse(
              ReverseTransactionCommand(
                ownerId: owner,
                idempotencyKey: 'agg-$i-rev',
                transactionId: posted[gen.intInRange(0, posted.length - 1)],
                occurredAt: when,
              ),
            )
            .then<void>((_) {}, onError: (Object _) {});
      }
    }

    // Référence indépendante : chaque ligne lue une à une, additionnée en
    // BigInt, avec son identifiant pour contrôler l'unicité.
    final rows = await db
        .customSelect(
          'SELECT p.id, p.account_id, p.side, p.amount_minor FROM postings p '
          'JOIN journal_entries e ON e.id = p.entry_id '
          'JOIN transactions t ON t.id = e.transaction_id '
          "WHERE t.status IN ('POSTED', 'REVERSED')",
        )
        .get();
    expect(
      rows.map((r) => r.read<String>('id')).toSet(),
      hasLength(rows.length),
    );
    final reference = <String, BigInt>{};
    for (final r in rows) {
      final v = BigInt.from(r.read<int>('amount_minor'));
      final id = r.read<String>('account_id');
      reference[id] =
          (reference[id] ?? BigInt.zero) +
          (r.read<String>('side') == 'DEBIT' ? v : -v);
    }
    final sides = rows.map((r) => r.read<String>('side')).toSet();
    expect(sides, {'DEBIT', 'CREDIT'}, reason: 'débits et crédits mêlés');

    for (final size in [1, 2, 7, 64, SqliteAccountingLedger.sumBucketRows]) {
      final bucketed = SqliteAccountingLedger(db, bucketRows: size);
      for (final a in accounts) {
        final normal = (await bucketed.balanceOf(owner, a.id)).minor;
        final debitMinusCredit = a.family.debitNormal ? normal : -normal;
        expect(
          debitMinusCredit,
          reference[a.id] ?? BigInt.zero,
          reason: 'paquet $size, compte ${a.function.code}',
        );
      }
    }
  });

  test('lecture pendant une écriture concurrente : jamais d\'écriture '
      'vue à moitié, solde croissant, final exact', () async {
    final dir = await Directory.systemTemp.createTemp('fa_agg_');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/ledger.db');
    final previous = driftRuntimeOptions.dontWarnAboutMultipleDatabases;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    addTearDown(
      () => driftRuntimeOptions.dontWarnAboutMultipleDatabases = previous,
    );

    // Deux connexions, chacune dans son isolate (comme drift_flutter).
    final writerDb = AppDatabase(NativeDatabase.createInBackground(file));
    final writer = SqliteAccountingLedger(writerDb);
    final owner = await writer.createOwner();
    final cash = await writer.openAccount(
      ownerId: owner,
      function: AccountFunction.wallet,
      currency: xaf,
    );
    final income = (await writer.ensureGenericAccounts(
      owner,
      xaf,
    ))[AccountFunction.generalIncome]!;
    final readerDb = AppDatabase(NativeDatabase.createInBackground(file));
    await readerDb.customSelect('SELECT 1').get();
    addTearDown(() async {
      await writerDb.close();
      await readerDb.close();
    });
    // Paquets d'une ligne : le plus grand nombre de paquets possible.
    final reader = SqliteAccountingLedger(readerDb, bucketRows: 1);

    const entries = 150;
    const k = 1000;
    // Chaque écriture débite le portefeuille en DEUX lignes de k : une
    // lecture qui verrait une écriture à moitié obtiendrait un multiple
    // impair de k.
    final writing = () async {
      for (var i = 0; i < entries; i++) {
        await writer.post(
          PostEntryCommand(
            ownerId: owner,
            idempotencyKey: 'conc-$i-key',
            occurredAt: when,
            currency: xaf,
            lines: [
              line(cash, PostingSide.debit, k),
              line(cash, PostingSide.debit, k),
              line(income, PostingSide.credit, 2 * k),
            ],
          ),
        );
      }
    }();

    // sqlite3mc précompilé ignore `busy_timeout` : une lecture qui tombe
    // pendant la validation de l'écriture reçoit SQLITE_BUSY (code 5) au
    // lieu d'attendre. Un client SQLite la rejoue ; chaque lecture réussie
    // est contrôlée. (Échec intermittent de la CI de main, run 47771118138.)
    var busy = 0;
    Future<BigInt> read() async {
      while (true) {
        try {
          return (await reader.balanceOf(owner, cash.id)).minor;
        } on Object catch (e) {
          if (!'$e'.contains('database is locked') || ++busy > 1000) rethrow;
          await Future<void>.delayed(const Duration(milliseconds: 2));
        }
      }
    }

    final seen = <BigInt>[];
    var done = false;
    final finished = writing.whenComplete(() => done = true);
    while (!done) {
      seen.add(await read());
    }
    await finished;
    seen.add(await read());

    final step = BigInt.from(2 * k);
    for (var i = 0; i < seen.length; i++) {
      expect(seen[i] % step, BigInt.zero, reason: 'lecture $i : ${seen[i]}');
      if (i > 0) expect(seen[i] >= seen[i - 1], isTrue, reason: 'lecture $i');
    }
    expect(seen.last, BigInt.from(entries * 2 * k));
    expect(seen.length, greaterThan(2), reason: 'lectures pendant l\'écriture');
    // ignore: avoid_print
    print(
      'Lectures concurrentes : ${seen.length}, valeurs distinctes : '
      '${seen.toSet().length}, lectures rejouées (SQLITE_BUSY) : $busy',
    );
  }, timeout: const Timeout(Duration(minutes: 3)));
}
