import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/database/app_database.dart';

import '../../support/accounting_fixture.dart';

/// Seconde ligne de défense SQL (ADR-066) : contraintes et triggers
/// éprouvés par SQL direct, sans le service. Données fictives.
void main() {
  late AppDatabase db;
  late SqlFixture f;
  late String owner;
  late String wallet;
  late String income;

  setUp(() async {
    db = AppDatabase.inMemory();
    f = SqlFixture(db);
    owner = await f.owner();
    wallet = await f.account(owner);
    income = await f.account(
      owner,
      function: 'GENERAL_INCOME',
      family: 'INCOME',
    );
  });
  tearDown(() => db.close());

  group('Montants (STRICT, borne 10^15)', () {
    for (final (label, bad) in [
      ('zéro', 0),
      ('négatif', -5),
      ('au-delà de 10^15', 1000000000000001),
      ('réel', 5.5),
      ('texte non numérique', 'abc'),
      ('texte décimal', '1.5'),
    ]) {
      test('montant refusé : $label', () async {
        final (_, entry) = await f.draft(owner);
        await expectLater(
          f.posting(entry, owner, wallet, 1, 'DEBIT', bad),
          throwsA(anything),
        );
        expect(await f.count('postings'), 0);
      });
    }

    test('texte entier converti sans perte : stocké en INTEGER', () async {
      final (_, entry) = await f.draft(owner);
      await f.posting(entry, owner, wallet, 1, 'DEBIT', '100');
      final row = await f.select(
        'SELECT typeof(amount_minor) AS t, amount_minor FROM postings',
      );
      expect(row.single.read<String>('t'), 'integer');
      expect(row.single.read<int>('amount_minor'), 100);
    });

    test('10^15 accepté', () async {
      final (_, entry) = await f.draft(owner);
      await f.posting(entry, owner, wallet, 1, 'DEBIT', 1000000000000000);
      expect(await f.count('postings'), 1);
    });

    test('numéro de ligne limité à 1..100', () async {
      final (_, entry) = await f.draft(owner);
      await expectLater(
        f.posting(entry, owner, wallet, 101, 'DEBIT', 1),
        throwsSql('CHECK'),
      );
      await expectLater(
        f.posting(entry, owner, wallet, 0, 'DEBIT', 1),
        throwsSql('CHECK'),
      );
    });
  });

  group('Propriétaires et devises (clés composites)', () {
    test('posting sur le compte d\'un autre propriétaire refusé', () async {
      final intruder = await f.owner();
      final foreign = await f.account(intruder);
      final (_, entry) = await f.draft(owner);
      await expectLater(
        f.posting(entry, owner, foreign, 1, 'DEBIT', 10),
        throwsSql('FOREIGN KEY'),
      );
    });

    test('devise du compte différente de l\'écriture refusée', () async {
      final eurWallet = await f.account(owner, currency: 'EUR');
      final (_, entry) = await f.draft(owner);
      await expectLater(
        f.posting(entry, owner, eurWallet, 1, 'DEBIT', 10),
        throwsSql('FOREIGN KEY'),
      );
      await expectLater(
        f.posting(entry, owner, eurWallet, 1, 'DEBIT', 10, currency: 'EUR'),
        throwsSql('FOREIGN KEY'),
      );
    });

    test(
      'écriture rattachée à la transaction d\'un autre propriétaire',
      () async {
        final (tx, _) = await f.draft(owner);
        final intruder = await f.owner();
        await expectLater(
          f.exec(
            'INSERT INTO journal_entries (id, transaction_id, owner_id, '
            "currency) VALUES (?, ?, ?, 'XAF')",
            [SqlFixture.ids.newId(), tx, intruder],
          ),
          throwsA(anything),
        );
      },
    );

    test('famille incompatible avec la fonction refusée', () async {
      await expectLater(
        f.account(owner, function: 'FEES', family: 'INCOME'),
        throwsSql('FOREIGN KEY'),
      );
      await expectLater(
        f.account(owner, function: 'UNKNOWN', family: 'ASSET'),
        throwsSql('FOREIGN KEY'),
      );
    });

    test('un seul compte générique par fonction et devise', () async {
      await expectLater(
        f.account(owner, function: 'GENERAL_INCOME', family: 'INCOME'),
        throwsSql('UNIQUE'),
      );
      await f.account(
        owner,
        function: 'GENERAL_INCOME',
        family: 'INCOME',
        currency: 'EUR',
      );
    });
  });

  group('Validation au passage à POSTED', () {
    test('déséquilibre refusé', () async {
      final (tx, entry) = await f.draft(owner);
      await f.posting(entry, owner, wallet, 1, 'DEBIT', 100);
      await f.posting(entry, owner, income, 2, 'CREDIT', 99);
      await expectLater(f.post(tx), throwsSql('ENTRY_UNBALANCED'));
    });

    test('moins de deux lignes refusé', () async {
      final (tx, entry) = await f.draft(owner);
      await f.posting(entry, owner, wallet, 1, 'DEBIT', 100);
      await expectLater(f.post(tx), throwsSql('ENTRY_TOO_FEW_POSTINGS'));
    });

    test('transaction sans écriture refusée', () async {
      final tx = SqlFixture.ids.newId();
      await f.exec(
        'INSERT INTO transactions (id, owner_id, kind, status, '
        'idempotency_key, payload_hash, occurred_at, recorded_at) '
        "VALUES (?, ?, 'JOURNAL_ENTRY', 'DRAFT', 'key-00000', ?, 0, 0)",
        [tx, owner, 'b' * 64],
      );
      await expectLater(f.post(tx), throwsSql('ENTRY_REQUIRED'));
    });

    test('équilibrée : acceptée', () async {
      await f.postedEntry(owner, wallet, income, 100);
      final rows = await f.select('SELECT status FROM transactions');
      expect(rows.single.read<String>('status'), 'POSTED');
    });

    test('insertion directe en POSTED refusée', () async {
      await expectLater(
        f.exec(
          'INSERT INTO transactions (id, owner_id, kind, status, '
          'idempotency_key, payload_hash, occurred_at, recorded_at, '
          "posted_at) VALUES (?, ?, 'JOURNAL_ENTRY', 'POSTED', 'key-00001', "
          '?, 0, 0, 1)',
          [SqlFixture.ids.newId(), owner, 'c' * 64],
        ),
        throwsSql('TRANSACTION_MUST_START_AS_DRAFT'),
      );
    });

    test('POSTED sans date de validation refusé', () async {
      final (tx, entry) = await f.draft(owner);
      await f.posting(entry, owner, wallet, 1, 'DEBIT', 1);
      await f.posting(entry, owner, income, 2, 'CREDIT', 1);
      await expectLater(
        f.exec("UPDATE transactions SET status = 'POSTED' WHERE id = ?", [tx]),
        throwsSql('CHECK'),
      );
    });
  });

  group('Immutabilité des écritures validées', () {
    late String tx;
    late String entry;
    setUp(
      () async => (tx, entry) = await f.postedEntry(owner, wallet, income, 100),
    );

    test('modification d\'un posting refusée', () async {
      await expectLater(
        f.exec('UPDATE postings SET amount_minor = 1'),
        throwsSql('POSTING_IMMUTABLE'),
      );
    });

    test('suppression d\'un posting refusée', () async {
      await expectLater(
        f.exec('DELETE FROM postings'),
        throwsSql('TRANSACTION_NOT_DRAFT'),
      );
    });

    test('insertion tardive d\'un posting refusée', () async {
      await expectLater(
        f.posting(entry, owner, wallet, 3, 'DEBIT', 1),
        throwsSql('TRANSACTION_NOT_DRAFT'),
      );
    });

    test('nouvelle écriture sur une transaction validée refusée', () async {
      await expectLater(
        f.exec('DELETE FROM journal_entries'),
        throwsSql('TRANSACTION_NOT_DRAFT'),
      );
      await expectLater(
        f.exec("UPDATE journal_entries SET currency = 'EUR'"),
        throwsSql('ENTRY_IMMUTABLE'),
      );
    });

    test('suppression de la transaction refusée', () async {
      await expectLater(
        f.exec('DELETE FROM transactions'),
        throwsSql('TRANSACTION_NOT_DRAFT'),
      );
    });

    for (final column in [
      'owner_id',
      'kind',
      'idempotency_key',
      'payload_hash',
      'occurred_at',
      'recorded_at',
      'posted_at',
    ]) {
      test('colonne $column figée', () async {
        final value = switch (column) {
          'owner_id' => await f.owner(),
          'kind' => 'REVERSAL',
          'idempotency_key' => 'other-key',
          'payload_hash' => 'd' * 64,
          _ => 42,
        };
        await expectLater(
          f.exec('UPDATE transactions SET $column = ? WHERE id = ?', [
            value,
            tx,
          ]),
          throwsA(anything),
        );
      });
    }

    for (final target in [
      'DRAFT',
      'PENDING_CONFIRMATION',
      'REJECTED',
      'CANCELLED',
    ]) {
      test('transition POSTED → $target refusée', () async {
        await expectLater(
          f.exec(
            'UPDATE transactions SET status = ?, posted_at = NULL WHERE id = ?',
            [target, tx],
          ),
          throwsSql('INVALID_STATUS_TRANSITION'),
        );
      });
    }

    test('POSTED → REVERSED sans contre-passation refusé', () async {
      await expectLater(
        f.exec(
          "UPDATE transactions SET status = 'REVERSED', reversed_at = 2 "
          'WHERE id = ?',
          [tx],
        ),
        throwsSql('REVERSAL_NOT_POSTED'),
      );
    });
  });

  group('Graphe des transitions depuis DRAFT et PENDING_CONFIRMATION', () {
    Future<String> bare() async {
      final (tx, entry) = await f.draft(owner);
      await f.posting(entry, owner, wallet, 1, 'DEBIT', 1);
      await f.posting(entry, owner, income, 2, 'CREDIT', 1);
      return tx;
    }

    Future<void> move(String tx, String status) => f.exec(
      'UPDATE transactions SET status = ?, posted_at = '
      "CASE WHEN ? IN ('POSTED', 'REVERSED') THEN 1 END WHERE id = ?",
      [status, status, tx],
    );

    test('DRAFT → PENDING_CONFIRMATION → POSTED', () async {
      final tx = await bare();
      await move(tx, 'PENDING_CONFIRMATION');
      await move(tx, 'POSTED');
    });

    test('DRAFT → CANCELLED puis état terminal', () async {
      final tx = await bare();
      await move(tx, 'CANCELLED');
      await expectLater(move(tx, 'DRAFT'), throwsSql('INVALID_STATUS'));
      await expectLater(move(tx, 'POSTED'), throwsSql('INVALID_STATUS'));
    });

    test('PENDING_CONFIRMATION → REJECTED puis état terminal', () async {
      final tx = await bare();
      await move(tx, 'PENDING_CONFIRMATION');
      await move(tx, 'REJECTED');
      await expectLater(move(tx, 'POSTED'), throwsSql('INVALID_STATUS'));
    });

    test('DRAFT → REJECTED et DRAFT → REVERSED refusés', () async {
      final tx = await bare();
      await expectLater(move(tx, 'REJECTED'), throwsSql('INVALID_STATUS'));
      await expectLater(move(tx, 'REVERSED'), throwsA(anything));
    });
  });

  group('Contre-passation (SQL)', () {
    late String original;
    setUp(() async {
      (original, _) = await f.postedEntry(owner, wallet, income, 100);
    });

    Future<String> reversal({
      String side1 = 'CREDIT',
      String side2 = 'DEBIT',
      int amount = 100,
      String? target,
    }) async {
      final (tx, entry) = await f.draft(
        owner,
        kind: 'REVERSAL',
        reversalOf: target ?? original,
      );
      await f.posting(entry, owner, wallet, 1, side1, amount);
      await f.posting(entry, owner, income, 2, side2, amount);
      return tx;
    }

    test(
      'contre-écriture exacte acceptée, original marquable REVERSED',
      () async {
        final rev = await reversal();
        await f.post(rev);
        await f.exec(
          "UPDATE transactions SET status = 'REVERSED', reversed_at = 2 "
          'WHERE id = ?',
          [original],
        );
      },
    );

    test('contre-écriture non inverse refusée', () async {
      // Même sens que l'original : équilibrée mais pas inverse.
      final rev = await reversal(side1: 'DEBIT', side2: 'CREDIT');
      await expectLater(f.post(rev), throwsSql('REVERSAL_MISMATCH'));
    });

    test('contre-écriture de montant différent refusée', () async {
      final rev = await reversal(amount: 99);
      await expectLater(f.post(rev), throwsSql('REVERSAL_MISMATCH'));
    });

    test('seconde contre-passation refusée (unicité)', () async {
      await reversal();
      await expectLater(reversal(), throwsSql('UNIQUE'));
    });

    test('contre-passation d\'une contre-passation refusée', () async {
      final rev = await reversal();
      await f.post(rev);
      final (tx, entry) = await f.draft(
        owner,
        kind: 'REVERSAL',
        reversalOf: rev,
      );
      await f.posting(entry, owner, wallet, 1, 'DEBIT', 100);
      await f.posting(entry, owner, income, 2, 'CREDIT', 100);
      await expectLater(f.post(tx), throwsSql('REVERSAL_TARGET_INVALID'));
    });

    test('REVERSAL sans cible et cible hors propriétaire refusés', () async {
      await expectLater(f.draft(owner, kind: 'REVERSAL'), throwsSql('CHECK'));
      final intruder = await f.owner();
      await expectLater(
        f.draft(intruder, kind: 'REVERSAL', reversalOf: original),
        throwsSql('FOREIGN KEY'),
      );
    });
  });

  group('Comptes utilisés', () {
    setUp(() => f.postedEntry(owner, wallet, income, 100));

    for (final (column, value) in [
      ('currency', 'EUR'),
      ('function', 'FEES'),
      ('family', 'EXPENSE'),
    ]) {
      test('$column figé après usage', () async {
        await expectLater(
          f.exec('UPDATE accounts SET $column = ? WHERE id = ?', [
            value,
            wallet,
          ]),
          throwsSql('ACCOUNT_IN_USE'),
        );
      });
    }

    test('identité figée, suppression refusée, archivage permis', () async {
      final other = await f.owner();
      await expectLater(
        f.exec('UPDATE accounts SET owner_id = ? WHERE id = ?', [
          other,
          wallet,
        ]),
        throwsSql('ACCOUNT_IDENTITY_IMMUTABLE'),
      );
      await expectLater(
        f.exec('DELETE FROM accounts WHERE id = ?', [wallet]),
        throwsSql('ACCOUNT_IN_USE'),
      );
      // Schéma v3 : un portefeuille ne s'archive qu'à solde nul.
      await expectLater(
        f.exec('UPDATE accounts SET archived_at = 5 WHERE id = ?', [wallet]),
        throwsSql('BALANCE_NOT_ZERO'),
      );
      // Un compte de produits utilisé reste archivable ; l'archivage d'un
      // compte, puis toute nouvelle ligne sur lui, est refusée.
      await f.exec('UPDATE accounts SET archived_at = 5 WHERE id = ?', [
        income,
      ]);
      final (_, entry) = await f.draft(owner);
      await expectLater(
        f.posting(entry, owner, income, 1, 'CREDIT', 1),
        throwsSql('ACCOUNT_ARCHIVED'),
      );
    });

    test('compte inutilisé : structure encore modifiable', () async {
      final fresh = await f.account(owner);
      await f.exec("UPDATE accounts SET currency = 'EUR' WHERE id = ?", [
        fresh,
      ]);
    });
  });

  test('données de référence non modifiables', () async {
    await expectLater(
      f.exec("UPDATE account_functions SET family = 'INCOME'"),
      throwsSql('REFERENCE_DATA_IMMUTABLE'),
    );
    await expectLater(
      f.exec('DELETE FROM transaction_kinds'),
      throwsSql('REFERENCE_DATA_IMMUTABLE'),
    );
  });
}
