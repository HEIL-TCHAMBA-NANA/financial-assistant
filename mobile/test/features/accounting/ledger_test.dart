import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_ledger.dart';
import 'package:financial_assistant/features/accounting/domain/account.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_error.dart';
import 'package:financial_assistant/features/accounting/domain/commands.dart';
import 'package:financial_assistant/features/accounting/domain/transaction_kind.dart';
import 'package:financial_assistant/features/accounting/infrastructure/sqlite_accounting_ledger.dart';

import '../../support/accounting_fixture.dart';

const xaf = Currency.xaf;
const max = Money.maxAbsMinor;
final when = DateTime.utc(2026, 12, 6, 10);

Matcher throwsAccounting(AccountingErrorCode code) =>
    throwsA(isA<AccountingException>().having((e) => e.code, 'code', code));

PostingLine dr(Account a, int amount) => PostingLine(
  accountId: a.id,
  side: PostingSide.debit,
  amount: Money(amount, a.currency),
);

PostingLine cr(Account a, int amount) => PostingLine(
  accountId: a.id,
  side: PostingSide.credit,
  amount: Money(amount, a.currency),
);

/// US-009 à US-014 au niveau du service (AC-009-01 … AC-014-01).
void main() {
  late AppDatabase db;
  late SqliteAccountingLedger ledger;
  late SqlFixture sql;
  late String owner;
  late Account cash;
  late Account momo;
  late Map<AccountFunction, Account> generic;
  var keySeq = 0;

  String key() => 'cmd-${(keySeq++).toString().padLeft(6, '0')}';

  PostEntryCommand entry(
    List<PostingLine> lines, {
    String? idempotencyKey,
    String? ownerId,
    Currency currency = xaf,
  }) => PostEntryCommand(
    ownerId: ownerId ?? owner,
    idempotencyKey: idempotencyKey ?? key(),
    occurredAt: when,
    currency: currency,
    lines: lines,
  );

  ReverseTransactionCommand reversal(String txId, {String? idempotencyKey}) =>
      ReverseTransactionCommand(
        ownerId: owner,
        idempotencyKey: idempotencyKey ?? key(),
        transactionId: txId,
        occurredAt: when,
      );

  Future<BigInt> balance(Account a) async =>
      (await ledger.balanceOf(owner, a.id)).minor;

  Future<Map<String, int>> counts() async => {
    for (final t in ['transactions', 'journal_entries', 'postings'])
      t: await sql.count(t),
  };

  Future<void> openLedger(AppDatabase database) async {
    db = database;
    ledger = SqliteAccountingLedger(db);
    sql = SqlFixture(db);
    owner = await ledger.createOwner();
    generic = await ledger.ensureGenericAccounts(owner, xaf);
    cash = await ledger.openAccount(
      ownerId: owner,
      function: AccountFunction.wallet,
      currency: xaf,
    );
    momo = await ledger.openAccount(
      ownerId: owner,
      function: AccountFunction.wallet,
      currency: xaf,
    );
  }

  Account g(AccountFunction f) => generic[f]!;

  setUp(() => openLedger(AppDatabase.inMemory()));
  tearDown(() => db.close());

  group('US-009 Comptes', () {
    test(
      'AC-009-01 : type, propriétaire valides, identifiant unique',
      () async {
        expect(cash.family, AccountFamily.asset);
        expect(cash.id, isNot(momo.id));
        expect(g(AccountFunction.fees).family, AccountFamily.expense);
        expect(
          g(AccountFunction.reconciliationGain).family,
          AccountFamily.income,
        );
        expect(
          g(AccountFunction.reconciliationLoss).family,
          AccountFamily.expense,
        );
        expect(g(AccountFunction.openingEquity).family, AccountFamily.equity);
        final rows = await sql.select(
          'SELECT owner_id, family, function FROM accounts',
        );
        expect(rows, hasLength(8));
        expect(rows.map((r) => r.read<String>('owner_id')).toSet(), {owner});
      },
    );

    test('comptes génériques : création idempotente', () async {
      final again = await ledger.ensureGenericAccounts(owner, xaf);
      expect(
        again.map((f, a) => MapEntry(f, a.id)),
        generic.map((f, a) => MapEntry(f, a.id)),
      );
      final fees = await ledger.openAccount(
        ownerId: owner,
        function: AccountFunction.fees,
        currency: xaf,
      );
      expect(fees.id, g(AccountFunction.fees).id);
      expect(await sql.count('accounts'), 8);
    });

    test('propriétaire inconnu refusé', () async {
      await expectLater(
        ledger.openAccount(
          ownerId: '00000000-0000-4000-8000-000000000000',
          function: AccountFunction.wallet,
          currency: xaf,
        ),
        throwsAccounting(AccountingErrorCode.ownerNotFound),
      );
    });
  });

  group('US-010 Écritures équilibrées', () {
    test('AC-010-01 : débit 100 / crédit 100 accepté', () async {
      final r = await ledger.post(
        entry([dr(cash, 100), cr(g(AccountFunction.generalIncome), 100)]),
      );
      expect(r.replayed, isFalse);
      expect(await counts(), {
        'transactions': 1,
        'journal_entries': 1,
        'postings': 2,
      });
    });

    test('AC-010-01 : déséquilibre refusé, rien n\'est écrit', () async {
      await expectLater(
        ledger.post(
          entry([dr(cash, 100), cr(g(AccountFunction.generalIncome), 99)]),
        ),
        throwsAccounting(AccountingErrorCode.unbalanced),
      );
      expect(await sql.count('transactions'), 0);
    });

    test('ligne unique, ligne nulle ou négative refusées', () async {
      await expectLater(
        ledger.post(entry([dr(cash, 100)])),
        throwsAccounting(AccountingErrorCode.tooFewPostings),
      );
      await expectLater(
        ledger.post(entry([dr(cash, 0), cr(momo, 0)])),
        throwsAccounting(AccountingErrorCode.invalidPostingAmount),
      );
      await expectLater(
        ledger.post(entry([dr(cash, -5), cr(momo, -5)])),
        throwsAccounting(AccountingErrorCode.invalidPostingAmount),
      );
    });

    test('plus de 100 lignes refusé', () async {
      final lines = [
        for (var i = 0; i < 50; i++) dr(cash, 1),
        for (var i = 0; i < 51; i++) cr(momo, 1),
      ];
      await expectLater(
        ledger.post(entry(lines)),
        throwsAccounting(AccountingErrorCode.tooManyPostings),
      );
    });

    test('mélange de devises refusé', () async {
      final eur = Currency('EUR');
      final eurWallet = await ledger.openAccount(
        ownerId: owner,
        function: AccountFunction.wallet,
        currency: eur,
      );
      // Ligne en EUR dans une écriture XAF : refus avant la base.
      await expectLater(
        ledger.post(entry([dr(cash, 10), cr(eurWallet, 10)])),
        throwsAccounting(AccountingErrorCode.currencyMismatch),
      );
      // Montants XAF mais compte en EUR : refus au chargement du compte.
      await expectLater(
        ledger.post(
          entry([
            dr(cash, 10),
            PostingLine(
              accountId: eurWallet.id,
              side: PostingSide.credit,
              amount: Money(10, xaf),
            ),
          ]),
        ),
        throwsAccounting(AccountingErrorCode.currencyMismatch),
      );
      expect(await sql.count('transactions'), 0);
    });

    test('mélange de propriétaires refusé', () async {
      final intruder = await ledger.createOwner();
      final foreign = await ledger.openAccount(
        ownerId: intruder,
        function: AccountFunction.wallet,
        currency: xaf,
      );
      await expectLater(
        ledger.post(entry([dr(cash, 10), cr(foreign, 10)])),
        throwsAccounting(AccountingErrorCode.ownerMismatch),
      );
      // Commande au nom de l'intrus sur un compte du propriétaire.
      await expectLater(
        ledger.post(entry([dr(foreign, 10), cr(cash, 10)], ownerId: intruder)),
        throwsAccounting(AccountingErrorCode.ownerMismatch),
      );
      expect(await sql.count('transactions'), 0);
    });

    test('compte inconnu ou archivé refusé', () async {
      await expectLater(
        ledger.post(
          entry([
            dr(cash, 10),
            PostingLine(
              accountId: '00000000-0000-4000-8000-000000000000',
              side: PostingSide.credit,
              amount: Money(10, xaf),
            ),
          ]),
        ),
        throwsAccounting(AccountingErrorCode.accountNotFound),
      );
      await ledger.archiveAccount(owner, momo.id);
      await expectLater(
        ledger.post(entry([dr(cash, 10), cr(momo, 10)])),
        throwsAccounting(AccountingErrorCode.accountArchived),
      );
    });

    test('solde négatif d\'un portefeuille autorisé (ADR-051)', () async {
      await ledger.post(
        entry([dr(g(AccountFunction.generalExpense), 500), cr(cash, 500)]),
      );
      expect(await balance(cash), BigInt.from(-500));
    });
  });

  group('US-011 Soldes dérivés', () {
    test('AC-011-01 : reconstruction exacte depuis les postings', () async {
      final income = g(AccountFunction.generalIncome);
      final expense = g(AccountFunction.generalExpense);
      final fees = g(AccountFunction.fees);
      await ledger.post(entry([dr(cash, 60000), cr(income, 60000)]));
      await ledger.post(entry([dr(expense, 537), cr(cash, 537)]));
      await ledger.post(
        entry([dr(momo, 10000), dr(fees, 100), cr(cash, 10100)]),
      );
      expect(await balance(cash), BigInt.from(49363));
      expect(await balance(momo), BigInt.from(10000));
      expect(await balance(income), BigInt.from(60000));
      expect(await balance(expense), BigInt.from(537));
      expect(await balance(fees), BigInt.from(100));
      expect((await ledger.operationalBalanceOf(owner, cash.id)).minor, 49363);
    });

    test('aucune colonne de solde stockée', () async {
      final columns = await sql.select(
        "SELECT name FROM pragma_table_info('accounts')",
      );
      expect(
        columns.map((c) => c.read<String>('name')),
        isNot(contains(matches('balance|solde'))),
      );
    });

    test('solde opérationnel d\'un portefeuille borné à 10^15', () async {
      final income = g(AccountFunction.generalIncome);
      await ledger.post(entry([dr(cash, max), cr(income, max)]));
      await expectLater(
        ledger.post(entry([dr(cash, 1), cr(income, 1)])),
        throwsAccounting(AccountingErrorCode.balanceOutOfRange),
      );
      expect(await balance(cash), BigInt.from(max));
    });

    test('produits cumulés au-delà de 10^15 : exacts, non bornés', () async {
      final income = g(AccountFunction.generalIncome);
      final expense = g(AccountFunction.generalExpense);
      for (var i = 0; i < 3; i++) {
        await ledger.post(entry([dr(cash, max), cr(income, max)]));
        await ledger.post(entry([dr(expense, max), cr(cash, max)]));
      }
      expect(await balance(income), BigInt.from(3 * max));
      expect(await balance(expense), BigInt.from(3 * max));
      expect(await balance(cash), BigInt.zero);
    });

    test('paquets de sommes SQLite : aucun dépassement possible', () {
      // Invariant de ADR-069 : un paquet de lignes bornées à 10^15 tient
      // toujours dans un entier SQLite signé 64 bits.
      expect(
        BigInt.from(SqliteAccountingLedger.sumBucketRows) * BigInt.from(max) <
            BigInt.parse('9223372036854775807'),
        isTrue,
      );
    });

    test(
      'agrégation au-delà de 2^63 : exacte, sans dépassement SQLite',
      () async {
        final income = g(AccountFunction.generalIncome);
        final expense = g(AccountFunction.generalExpense);
        // 186 écritures de 50 + 50 lignes de 10^15 : 9 300 lignes au crédit
        // des produits = 9,3·10^18 > 2^63 − 1.
        for (var i = 0; i < 186; i++) {
          await ledger.post(
            entry([
              for (var j = 0; j < 50; j++) dr(expense, max),
              for (var j = 0; j < 50; j++) cr(income, max),
            ]),
          );
        }
        final expected = BigInt.from(max) * BigInt.from(9300);
        expect(expected > BigInt.from(0x7FFFFFFFFFFFFFFF), isTrue);
        expect(await balance(income), expected);
        expect(await balance(expense), expected);
        // Preuve que le risque est réel : une somme SQLite naïve déborde.
        await expectLater(
          sql.select(
            'SELECT sum(amount_minor) AS s FROM postings '
            'WHERE account_id = ?',
            [income.id],
          ),
          throwsSql('integer overflow'),
        );
      },
      timeout: const Timeout(Duration(minutes: 3)),
    );
  });

  group('US-012 Contre-passation', () {
    late Account income;
    late CommandResult original;

    setUp(() async {
      income = g(AccountFunction.generalIncome);
      original = await ledger.post(
        entry([dr(cash, 700), dr(momo, 300), cr(income, 1000)]),
      );
    });

    Future<String> statusOf(String tx) async => (await sql.select(
      'SELECT status FROM transactions WHERE id = ?',
      [tx],
    )).single.read<String>('status');

    test('AC-012-01 : compense exactement et lie l\'original', () async {
      final r = await ledger.reverse(reversal(original.transactionId));
      expect(await statusOf(original.transactionId), 'REVERSED');
      expect(await statusOf(r.transactionId), 'POSTED');
      final link = await sql.select(
        'SELECT reversal_of FROM transactions WHERE id = ?',
        [r.transactionId],
      );
      expect(link.single.read<String>('reversal_of'), original.transactionId);

      final lines = await sql.select(
        'SELECT e.transaction_id AS tx, p.line_no, p.account_id, p.side, '
        'p.amount_minor FROM postings p JOIN journal_entries e '
        'ON e.id = p.entry_id ORDER BY tx, p.line_no',
      );
      List<String> of(String tx) => [
        for (final l in lines.where((l) => l.read<String>('tx') == tx))
          '${l.read<int>('line_no')}:${l.read<String>('account_id')}:'
              '${l.read<String>('side')}:${l.read<int>('amount_minor')}',
      ];
      final flipped = [
        for (final l in of(original.transactionId))
          l.contains('DEBIT')
              ? l.replaceFirst('DEBIT', 'CREDIT')
              : l.replaceFirst('CREDIT', 'DEBIT'),
      ];
      expect(of(r.transactionId), flipped);

      for (final a in [cash, momo, income]) {
        expect(await balance(a), BigInt.zero);
      }
    });

    test('l\'original REVERSED reste compté dans les soldes', () async {
      await ledger.reverse(reversal(original.transactionId));
      // Total des débits du compte : original (700) + contre-écriture (0)
      // côté débit; total crédit : contre-écriture (700). Si l'original
      // était exclu, le solde vaudrait −700 au lieu de 0.
      final rows = await sql.select(
        'SELECT p.side, sum(p.amount_minor) AS s FROM postings p '
        'JOIN journal_entries e ON e.id = p.entry_id '
        'JOIN transactions t ON t.id = e.transaction_id '
        "WHERE p.account_id = ? AND t.status IN ('POSTED', 'REVERSED') "
        'GROUP BY p.side ORDER BY p.side',
        [cash.id],
      );
      expect(rows.map((r) => '${r.read<String>('side')}=${r.read<int>('s')}'), [
        'CREDIT=700',
        'DEBIT=700',
      ]);
      expect(await balance(cash), BigInt.zero);
    });

    test('double contre-passation refusée', () async {
      await ledger.reverse(reversal(original.transactionId));
      await expectLater(
        ledger.reverse(reversal(original.transactionId)),
        throwsAccounting(AccountingErrorCode.alreadyReversed),
      );
      expect(await sql.count('transactions'), 2);
    });

    test('contre-passation d\'une contre-passation refusée', () async {
      final r = await ledger.reverse(reversal(original.transactionId));
      await expectLater(
        ledger.reverse(reversal(r.transactionId)),
        throwsAccounting(AccountingErrorCode.notReversible),
      );
    });

    test('transaction inconnue ou d\'un autre propriétaire', () async {
      await expectLater(
        ledger.reverse(reversal('00000000-0000-4000-8000-000000000000')),
        throwsAccounting(AccountingErrorCode.transactionNotFound),
      );
      final intruder = await ledger.createOwner();
      await expectLater(
        ledger.reverse(
          ReverseTransactionCommand(
            ownerId: intruder,
            idempotencyKey: key(),
            transactionId: original.transactionId,
            occurredAt: when,
          ),
        ),
        throwsAccounting(AccountingErrorCode.transactionNotFound),
      );
    });

    test('contre-passation refusée si elle sortirait un portefeuille de la '
        'borne', () async {
      final expense = g(AccountFunction.generalExpense);
      // momo : 300 − (10^15 + 1) = −10^15 + 299, dans la borne.
      await ledger.post(
        entry([dr(expense, max), dr(expense, 1), cr(momo, max), cr(momo, 1)]),
      );
      expect(await balance(momo), BigInt.from(-max + 299));
      // Annuler l'original retirerait 300 : −10^15 − 1, hors borne.
      await expectLater(
        ledger.reverse(reversal(original.transactionId)),
        throwsAccounting(AccountingErrorCode.balanceOutOfRange),
      );
      expect(await statusOf(original.transactionId), 'POSTED');
      expect(await sql.count('transactions'), 2);
    });
  });

  group('US-014 Idempotence', () {
    late Account income;
    setUp(() => income = g(AccountFunction.generalIncome));

    test('AC-014-01 : même clé et même contenu → résultat original', () async {
      final cmd = entry([dr(cash, 100), cr(income, 100)]);
      final first = await ledger.post(cmd);
      final again = await ledger.post(cmd);
      expect(again.replayed, isTrue);
      expect(again.transactionId, first.transactionId);
      expect(again.entryId, first.entryId);
      expect(await sql.count('transactions'), 1);
      expect(await balance(cash), BigInt.from(100));
    });

    test('même clé, contenu différent → conflit', () async {
      await ledger.post(
        entry([dr(cash, 100), cr(income, 100)], idempotencyKey: 'k-0000001'),
      );
      await expectLater(
        ledger.post(
          entry([dr(cash, 101), cr(income, 101)], idempotencyKey: 'k-0000001'),
        ),
        throwsAccounting(AccountingErrorCode.idempotencyConflict),
      );
      // L'ordre des lignes fait partie du contenu.
      await expectLater(
        ledger.post(
          entry([cr(income, 100), dr(cash, 100)], idempotencyKey: 'k-0000001'),
        ),
        throwsAccounting(AccountingErrorCode.idempotencyConflict),
      );
      expect(await sql.count('transactions'), 1);
    });

    test('clé d\'une contre-passation rejouée après succès', () async {
      final tx = await ledger.post(entry([dr(cash, 100), cr(income, 100)]));
      final cmd = reversal(tx.transactionId, idempotencyKey: 'rev-000001');
      final first = await ledger.reverse(cmd);
      final again = await ledger.reverse(cmd);
      expect(again.replayed, isTrue);
      expect(again.transactionId, first.transactionId);
      expect(await sql.count('transactions'), 2);
    });

    test('clé réutilisée pour une autre commande → conflit', () async {
      final tx = await ledger.post(
        entry([dr(cash, 100), cr(income, 100)], idempotencyKey: 'shared-01'),
      );
      await expectLater(
        ledger.reverse(reversal(tx.transactionId, idempotencyKey: 'shared-01')),
        throwsAccounting(AccountingErrorCode.idempotencyConflict),
      );
    });

    test('clé propre à chaque propriétaire', () async {
      final other = await ledger.createOwner();
      final otherCash = await ledger.openAccount(
        ownerId: other,
        function: AccountFunction.wallet,
        currency: xaf,
      );
      final otherIncome = (await ledger.ensureGenericAccounts(
        other,
        xaf,
      ))[AccountFunction.generalIncome]!;
      await ledger.post(
        entry([dr(cash, 1), cr(income, 1)], idempotencyKey: 'same-key-1'),
      );
      final r = await ledger.post(
        entry(
          [dr(otherCash, 1), cr(otherIncome, 1)],
          idempotencyKey: 'same-key-1',
          ownerId: other,
        ),
      );
      expect(r.replayed, isFalse);
    });

    test('clé invalide refusée', () async {
      for (final bad in ['short', 'with space!', 'é' * 10, 'x' * 129]) {
        await expectLater(
          ledger.post(entry([dr(cash, 1), cr(income, 1)], idempotencyKey: bad)),
          throwsAccounting(AccountingErrorCode.invalidIdempotencyKey),
          reason: bad,
        );
      }
    });

    test('demandes concurrentes, même clé : une seule écriture', () async {
      final cmd = entry([dr(cash, 100), cr(income, 100)]);
      final results = await Future.wait([
        for (var i = 0; i < 20; i++) ledger.post(cmd),
      ]);
      expect(results.where((r) => !r.replayed), hasLength(1));
      expect(results.map((r) => r.transactionId).toSet(), hasLength(1));
      expect(await sql.count('transactions'), 1);
      expect(await balance(cash), BigInt.from(100));
    });

    test(
      'demandes concurrentes, clés distinctes : toutes appliquées',
      () async {
        await Future.wait([
          for (var i = 0; i < 20; i++)
            ledger.post(entry([dr(cash, 10), cr(income, 10)])),
        ]);
        expect(await sql.count('transactions'), 20);
        expect(await balance(cash), BigInt.from(200));
      },
    );

    test('contre-passations concurrentes, même clé : une seule '
        'contre-écriture, les autres rejouées', () async {
      final tx = await ledger.post(entry([dr(cash, 100), cr(income, 100)]));
      final cmd = reversal(tx.transactionId, idempotencyKey: 'rev-same-01');
      final results = await Future.wait([
        for (var i = 0; i < 10; i++) ledger.reverse(cmd),
      ]);
      expect(results.where((r) => !r.replayed), hasLength(1));
      expect(results.map((r) => r.transactionId).toSet(), hasLength(1));
      expect(await sql.count('transactions'), 2);
      expect(await balance(cash), BigInt.zero);
    });

    test('contre-passations concurrentes : une seule réussit', () async {
      final tx = await ledger.post(entry([dr(cash, 100), cr(income, 100)]));
      final outcomes = await Future.wait([
        for (var i = 0; i < 10; i++)
          ledger
              .reverse(reversal(tx.transactionId))
              .then<Object>((r) => r, onError: (Object e) => e),
      ]);
      expect(outcomes.whereType<CommandResult>(), hasLength(1));
      expect(
        outcomes.whereType<AccountingException>().map((e) => e.code).toSet(),
        {AccountingErrorCode.alreadyReversed},
      );
      expect(await balance(cash), BigInt.zero);
    });
  });

  group('US-013 Atomicité : interruption à chaque étape', () {
    for (final step in LedgerStep.values.where(
      (s) => s != LedgerStep.originalMarkedReversed,
    )) {
      test('AC-013-01 : écriture interrompue à « ${step.name} »', () async {
        final income = g(AccountFunction.generalIncome);
        final faulty = SqliteAccountingLedger(
          db,
          onStep: (s) {
            if (s == step) throw StateError('interruption simulée');
          },
        );
        final cmd = entry([dr(cash, 100), dr(momo, 50), cr(income, 150)]);
        await expectLater(faulty.post(cmd), throwsStateError);
        expect(await counts(), {
          'transactions': 0,
          'journal_entries': 0,
          'postings': 0,
        });
        expect(await balance(cash), BigInt.zero);
        // La clé n'est pas consommée : la reprise réussit.
        final retry = await ledger.post(cmd);
        expect(retry.replayed, isFalse);
        expect(await balance(cash), BigInt.from(100));
      });
    }

    for (final step in LedgerStep.values) {
      test('contre-passation interrompue à « ${step.name} »', () async {
        final income = g(AccountFunction.generalIncome);
        final tx = await ledger.post(entry([dr(cash, 100), cr(income, 100)]));
        final before = await counts();
        final faulty = SqliteAccountingLedger(
          db,
          onStep: (s) {
            if (s == step) throw StateError('interruption simulée');
          },
        );
        final cmd = reversal(tx.transactionId);
        await expectLater(faulty.reverse(cmd), throwsStateError);
        expect(await counts(), before);
        final status = await sql.select(
          'SELECT status FROM transactions WHERE id = ?',
          [tx.transactionId],
        );
        expect(status.single.read<String>('status'), 'POSTED');
        expect(await balance(cash), BigInt.from(100));
        await ledger.reverse(cmd);
        expect(await balance(cash), BigInt.zero);
      });
    }
  });

  group('Concurrence entre deux connexions (fichier)', () {
    test('même clé depuis deux connexions : une seule écriture', () async {
      final dir = await Directory.systemTemp.createTemp('fa_ledger_');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/ledger.db');
      final previous = driftRuntimeOptions.dontWarnAboutMultipleDatabases;
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      addTearDown(
        () => driftRuntimeOptions.dontWarnAboutMultipleDatabases = previous,
      );

      final a = AppDatabase(NativeDatabase.createInBackground(file));
      final ledgerA = SqliteAccountingLedger(a);
      final ownerA = await ledgerA.createOwner();
      final walletA = await ledgerA.openAccount(
        ownerId: ownerA,
        function: AccountFunction.wallet,
        currency: xaf,
      );
      final incomeA = (await ledgerA.ensureGenericAccounts(
        ownerA,
        xaf,
      ))[AccountFunction.generalIncome]!;
      final b = AppDatabase(NativeDatabase.createInBackground(file));
      final ledgerB = SqliteAccountingLedger(b);
      // Ouverture complète (busy_timeout posé) avant la mise en concurrence.
      await b.customSelect('SELECT 1').get();
      addTearDown(() async {
        await a.close();
        await b.close();
      });

      final cmd = PostEntryCommand(
        ownerId: ownerA,
        idempotencyKey: 'two-connections',
        occurredAt: when,
        currency: xaf,
        lines: [dr(walletA, 100), cr(incomeA, 100)],
      );
      final results = await Future.wait([
        for (var i = 0; i < 5; i++) ...[ledgerA.post(cmd), ledgerB.post(cmd)],
      ]);
      expect(results.where((r) => !r.replayed), hasLength(1));
      expect(results.map((r) => r.transactionId).toSet(), hasLength(1));
      expect(
        (await ledgerB.balanceOf(ownerA, walletA.id)).minor,
        BigInt.from(100),
      );
    });
  });

  group('Extensions du lot 3', () {
    late Account income;
    setUp(() => income = g(AccountFunction.generalIncome));

    test('propriétaire unique retrouvé', () async {
      expect(await ledger.findSoleOwner(), owner);
    });

    test('contre-passation refusée sur un compte archivé, permise après '
        'réactivation explicite', () async {
      final tx = await ledger.post(entry([dr(momo, 100), cr(income, 100)]));
      // Solde ramené à zéro pour pouvoir archiver.
      await ledger.post(entry([dr(cash, 100), cr(momo, 100)]));
      await ledger.archiveAccount(owner, momo.id);
      await expectLater(
        ledger.reverse(reversal(tx.transactionId)),
        throwsAccounting(AccountingErrorCode.accountArchived),
      );
      expect(await sql.count('transactions'), 2);
      await ledger.reactivateAccount(owner, momo.id);
      await ledger.reverse(reversal(tx.transactionId));
      expect(await balance(momo), BigInt.from(-100));
    });

    test(
      'marqueur d\'activité : croît à chaque écriture, même à solde égal',
      () async {
        final m0 = await ledger.activityMarker(owner, cash.id);
        await ledger.post(entry([dr(cash, 50), cr(income, 50)]));
        await ledger.post(entry([dr(income, 50), cr(cash, 50)]));
        expect(await balance(cash), BigInt.zero);
        expect(await ledger.activityMarker(owner, cash.id), m0 + 2);
      },
    );

    test(
      'type de transaction enregistré ; contre-passation directe interdite',
      () async {
        final r = await ledger.post(
          PostEntryCommand(
            ownerId: owner,
            idempotencyKey: key(),
            occurredAt: when,
            currency: xaf,
            kind: TransactionKind.transfer,
            lines: [dr(momo, 10), cr(cash, 10)],
          ),
        );
        final row = await sql.select(
          'SELECT kind FROM transactions WHERE id = ?',
          [r.transactionId],
        );
        expect(row.single.read<String>('kind'), 'TRANSFER');
        await expectLater(
          ledger.post(
            PostEntryCommand(
              ownerId: owner,
              idempotencyKey: key(),
              occurredAt: when,
              currency: xaf,
              kind: TransactionKind.reversal,
              lines: [dr(momo, 10), cr(cash, 10)],
            ),
          ),
          throwsAccounting(AccountingErrorCode.notReversible),
        );
      },
    );

    test('historique : ordre déterministe, solde cumulé, liens', () async {
      final a = await ledger.post(entry([dr(cash, 1000), cr(income, 1000)]));
      await ledger.post(entry([dr(momo, 300), cr(cash, 300)]));
      final rev = await ledger.reverse(reversal(a.transactionId));
      final h = await ledger.history(owner, cash.id);
      expect(h.map((i) => i.amount.minor.toInt()), [1000, -300, -1000]);
      expect(h.map((i) => i.balanceAfter.minor.toInt()), [1000, 700, -300]);
      expect(h[0].status, 'REVERSED');
      expect(h[0].reversedBy, rev.transactionId);
      expect(h[2].reversalOf, a.transactionId);
      expect(h[1].counterpartAccountIds, [momo.id]);
      expect(
        (await ledger.balanceOf(owner, cash.id)).minor,
        h.last.balanceAfter.minor,
      );
    });
  });

  group('Lot 4 : dates (US-032 à 041)', () {
    late Account income;
    setUp(() => income = g(AccountFunction.generalIncome));

    test(
      'date civile figée en Africa/Douala, écrite avec l\'écriture',
      () async {
        // 5 décembre 23:30 UTC = 6 décembre 00:30 à Douala.
        final r = await ledger.post(
          PostEntryCommand(
            ownerId: owner,
            idempotencyKey: key(),
            occurredAt: DateTime.utc(2026, 12, 5, 23, 30),
            currency: xaf,
            lines: [dr(cash, 10), cr(income, 10)],
          ),
        );
        final row = (await sql.select(
          'SELECT occurred_on, time_zone, source FROM transaction_civil_dates '
          'WHERE transaction_id = ?',
          [r.transactionId],
        )).single;
        expect(row.read<String>('occurred_on'), '2026-12-06');
        expect(row.read<String>('time_zone'), 'Africa/Douala');
        expect(row.read<String>('source'), 'ENTRY');
        await expectLater(
          sql.exec(
            "UPDATE transaction_civil_dates SET occurred_on = '2026-12-05'",
          ),
          throwsSql('CIVIL_DATE_IMMUTABLE'),
        );
        final h = (await ledger.history(owner, cash.id)).single;
        expect(h.occurredOn, '2026-12-06');
        expect(
          h.recordedAt.isAfter(h.occurredAt),
          isTrue,
          reason: 'saisie postérieure, jamais falsifiée',
        );
      },
    );

    test('opération passée acceptée ; date future refusée', () async {
      await ledger.post(
        PostEntryCommand(
          ownerId: owner,
          idempotencyKey: key(),
          occurredAt: DateTime.utc(2025, 1, 15),
          currency: xaf,
          lines: [dr(cash, 10), cr(income, 10)],
        ),
      );
      await expectLater(
        ledger.post(
          PostEntryCommand(
            ownerId: owner,
            idempotencyKey: key(),
            occurredAt: DateTime.now().toUtc().add(const Duration(hours: 1)),
            currency: xaf,
            lines: [dr(cash, 10), cr(income, 10)],
          ),
        ),
        throwsAccounting(AccountingErrorCode.futureDate),
      );
      final tx = await ledger.post(entry([dr(cash, 5), cr(income, 5)]));
      await expectLater(
        ledger.reverse(
          ReverseTransactionCommand(
            ownerId: owner,
            idempotencyKey: key(),
            transactionId: tx.transactionId,
            occurredAt: DateTime.now().toUtc().add(const Duration(days: 1)),
          ),
        ),
        throwsAccounting(AccountingErrorCode.futureDate),
      );
    });
  });
}
