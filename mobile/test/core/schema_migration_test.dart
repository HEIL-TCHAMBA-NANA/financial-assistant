import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/accounting/domain/account.dart';
import 'package:financial_assistant/features/accounting/domain/commands.dart';
import 'package:financial_assistant/features/accounting/domain/transaction_kind.dart';
import 'package:financial_assistant/features/accounting/infrastructure/sqlite_accounting_ledger.dart';

/// Migrations SQLite (docs/ACCOUNTING_SCHEMA.md §8, ADR-066).
///
/// La version 1 (V0.0) n'avait aucune table : une base v1 est une base
/// vide dont `user_version` vaut 1, exactement ce que V0.0 produisait.
const _snapshotPath = 'test/core/schema/schema_v18.sql';
const _v17SnapshotPath = 'test/core/schema/schema_v17.sql';
const _v16SnapshotPath = 'test/core/schema/schema_v16.sql';
const _v15SnapshotPath = 'test/core/schema/schema_v15.sql';
const _v14SnapshotPath = 'test/core/schema/schema_v14.sql';
const _v13SnapshotPath = 'test/core/schema/schema_v13.sql';
const _v12SnapshotPath = 'test/core/schema/schema_v12.sql';
const _v11SnapshotPath = 'test/core/schema/schema_v11.sql';
const _v10SnapshotPath = 'test/core/schema/schema_v10.sql';
const _v9SnapshotPath = 'test/core/schema/schema_v9.sql';

/// Instantané figé de la version 8 (V0.2.2, production).
const _v8SnapshotPath = 'test/core/schema/schema_v8.sql';

/// Instantané figé de la version 7 (V0.2.1).
const _v7SnapshotPath = 'test/core/schema/schema_v7.sql';

/// Instantané figé de la version 5.
const _v5SnapshotPath = 'test/core/schema/schema_v5.sql';
const _v6SnapshotPath = 'test/core/schema/schema_v6.sql';

/// Instantané figé de la version 4 (base v4 réelle pour v4 → v5).
const _v4SnapshotPath = 'test/core/schema/schema_v4.sql';

/// Instantané figé de la version 3 (base v3 réelle pour v3 → v4).
const _v3SnapshotPath = 'test/core/schema/schema_v3.sql';

/// Instantané figé de la version 2 : sert à fabriquer une base v2 réelle
/// pour tester la migration v2 → v3.
const _v2SnapshotPath = 'test/core/schema/schema_v2.sql';

/// Ouvre un fichier SQLite sans Drift ni migration, pour préparer ou
/// inspecter une base telle qu'une ancienne version l'aurait laissée.
final class _Raw extends QueryExecutorUser {
  @override
  int get schemaVersion => 1;

  @override
  Future<void> beforeOpen(QueryExecutor e, OpeningDetails d) async {}
}

Future<List<Map<String, Object?>>> raw(
  File file,
  String sql, {
  List<String> setup = const [],
}) async {
  final executor = NativeDatabase(
    file,
    enableMigrations: false,
    setup: (db) {
      for (final s in setup) {
        db.execute(s);
      }
    },
  );
  await executor.ensureOpen(_Raw());
  final rows = await executor.runSelect(sql, const []);
  await executor.close();
  return rows;
}

Future<int> userVersion(File file) async =>
    (await raw(file, 'PRAGMA user_version')).single['user_version']! as int;

/// Instructions d'un instantané, tables d'abord (l'instantané est trié par
/// nom ; les clés étrangères ne sont pas vérifiées à la création).
List<String> snapshotStatements(String path) {
  final ddl = File(path).readAsStringSync();
  return [
    for (final chunk in ddl.split(RegExp(r';\n\n-- ')))
      chunk
          .replaceFirst(RegExp(r'^-- [^\n]*\n|^[^\n]*\n'), '')
          .replaceAll(RegExp(r';\s*$'), ''),
  ]..sort(
    (a, b) => (a.startsWith('CREATE TABLE') ? 0 : 1).compareTo(
      b.startsWith('CREATE TABLE') ? 0 : 1,
    ),
  );
}

/// Schéma normalisé : type, nom et SQL de chaque objet, triés.
Future<String> schemaOf(QueryExecutor executor) async {
  final rows = await executor.runSelect(
    "SELECT type, name, sql FROM sqlite_master WHERE name NOT LIKE 'sqlite_%' "
    'ORDER BY type, name',
    const [],
  );
  return [for (final r in rows) '-- ${r['type']} ${r['name']}\n${r['sql']};']
      .join('\n\n');
}

Future<String> schemaOfDb(AppDatabase db) async {
  final rows = await db
      .customSelect(
        "SELECT type, name, sql FROM sqlite_master WHERE name NOT LIKE "
        "'sqlite_%' ORDER BY type, name",
      )
      .get();
  return [
    for (final r in rows)
      '-- ${r.read<String>('type')} ${r.read<String>('name')}\n'
          '${r.read<String>('sql')};',
  ].join('\n\n');
}

void main() {
  late Directory dir;
  late File file;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('fa_migration_');
    file = File('${dir.path}/app.db');
  });
  tearDown(() => dir.delete(recursive: true));

  test('SQLite embarqué récent : tables STRICT disponibles (≥ 3.37)', () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    final v =
        (await db.customSelect('SELECT sqlite_version() AS v').getSingle())
            .read<String>('v')
            .split('.')
            .map(int.parse)
            .toList();
    expect(v[0] > 3 || (v[0] == 3 && v[1] >= 37), isTrue, reason: '$v');
  });

  test(
    'base neuve : dernière version et schéma figé par l\'instantané',
    () async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);
      final version = await db.customSelect('PRAGMA user_version').getSingle();
      expect(version.read<int>('user_version'), AppDatabase.latestVersion);
      final snapshot = File(_snapshotPath);
      final actual = await schemaOfDb(db);
      if (Platform.environment['UPDATE_SCHEMA_SNAPSHOT'] == '1') {
        snapshot.writeAsStringSync('$actual\n');
      }
      expect(
        actual,
        snapshot.readAsStringSync().trimRight(),
        reason:
            'Le schéma a changé : toute modification exige une nouvelle '
            'version et une migration (ADR-066). Instantané : $_snapshotPath',
      );
    },
  );

  test('les versions 2 à 18 créent toutes les entités des fichiers .drift', () {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    expect(db.allSchemaEntities.map((e) => e.entityName).toSet(), {
      ...AppDatabase.v2Entities,
      ...AppDatabase.v3Entities,
      ...AppDatabase.v4Entities,
      ...AppDatabase.v5Entities,
      ...AppDatabase.v6Entities,
      ...AppDatabase.v7Entities,
      ...AppDatabase.v8Entities,
      ...AppDatabase.v9Entities,
      ...AppDatabase.v10Entities,
      ...AppDatabase.v11Entities,
      ...AppDatabase.v12Entities,
      ...AppDatabase.v13Entities,
      ...AppDatabase.v14Entities,
      ...AppDatabase.v15Entities,
      ...AppDatabase.v16Entities,
      ...AppDatabase.v17Entities,
      ...AppDatabase.v18Entities,
    });
  });

  test('données de référence semées par la migration', () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    final functions = await db
        .customSelect(
          'SELECT code, family, is_singleton, is_bounded FROM account_functions '
          'ORDER BY code',
        )
        .get();
    expect(
      {
        for (final r in functions)
          r.read<String>('code'): (
            r.read<String>('family'),
            r.read<int>('is_singleton') == 1,
            r.read<int>('is_bounded') == 1,
          ),
      },
      {
        for (final f in AccountFunction.values)
          f.code: (f.family.code, f.singleton, f.bounded),
      },
      reason: 'table et enum Dart doivent concorder',
    );
    final kinds = await db
        .customSelect('SELECT code FROM transaction_kinds ORDER BY code')
        .get();
    expect(
      kinds.map((r) => r.read<String>('code')),
      [for (final k in TransactionKind.values) k.code]..sort(),
    );
  });

  test(
    'migration v1 → dernière version : schéma identique à une base neuve',
    () async {
      await raw(file, 'SELECT 1', setup: ['PRAGMA user_version = 1']);
      expect(await userVersion(file), 1);

      final migrated = AppDatabase(NativeDatabase(file));
      final migratedSchema = await schemaOfDb(migrated);
      // Le grand livre fonctionne sur la base migrée (données fictives).
      final ledger = SqliteAccountingLedger(migrated);
      final owner = await ledger.createOwner();
      final generic = await ledger.ensureGenericAccounts(owner, Currency.xaf);
      final wallet = await ledger.openAccount(
        ownerId: owner,
        function: AccountFunction.wallet,
        currency: Currency.xaf,
      );
      await ledger.post(
        PostEntryCommand(
          ownerId: owner,
          idempotencyKey: 'migration-01',
          occurredAt: DateTime.utc(2026, 12, 6),
          currency: Currency.xaf,
          lines: [
            PostingLine(
              accountId: wallet.id,
              side: PostingSide.debit,
              amount: Money(537, Currency.xaf),
            ),
            PostingLine(
              accountId: generic[AccountFunction.generalIncome]!.id,
              side: PostingSide.credit,
              amount: Money(537, Currency.xaf),
            ),
          ],
        ),
      );
      await migrated.close();
      expect(await userVersion(file), AppDatabase.latestVersion);

      final fresh = AppDatabase.inMemory();
      addTearDown(fresh.close);
      expect(migratedSchema, await schemaOfDb(fresh));

      // Réouverture : aucune migration rejouée, données conservées.
      final reopened = AppDatabase(NativeDatabase(file));
      addTearDown(reopened.close);
      final balance = await SqliteAccountingLedger(reopened)
          .balanceOf(owner, wallet.id);
      expect(balance.minor, BigInt.from(537));
    },
  );

  test(
    'objet homonyme préexistant : migration refusée, base intacte',
    () async {
      await raw(
        file,
        'SELECT 1',
        setup: [
          'PRAGMA user_version = 1',
          'CREATE TABLE users (legacy INTEGER)',
        ],
      );
      final db = AppDatabase(NativeDatabase(file));
      await expectLater(
        db.customSelect('SELECT 1').get(),
        throwsA(predicate((e) => '$e'.contains('SCHEMA_CONFLICT'))),
      );
      await db.close();
      expect(await userVersion(file), 1);
      final tables = await raw(
        file,
        "SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name",
      );
      expect(tables.map((t) => t['name']), ['users']);
    },
  );

  test(
    'migration interrompue au milieu : rien de partiel, reprise OK',
    () async {
      await raw(file, 'SELECT 1', setup: ['PRAGMA user_version = 1']);
      final db = AppDatabase(
        NativeDatabase(file),
        onMigrationStep: (_) => throw StateError('interruption simulée'),
      );
      await expectLater(db.customSelect('SELECT 1').get(), throwsA(anything));
      await db.close();
      expect(await userVersion(file), 1);
      expect(
        await raw(
          file,
          "SELECT name FROM sqlite_master WHERE name NOT LIKE 'sqlite_%'",
        ),
        isEmpty,
      );

      final retry = AppDatabase(NativeDatabase(file));
      addTearDown(retry.close);
      final fresh = AppDatabase.inMemory();
      addTearDown(fresh.close);
      expect(await schemaOfDb(retry), await schemaOfDb(fresh));
    },
  );

  test(
    'base d\'une version future : ouverture refusée, rien modifié',
    () async {
      await raw(
        file,
        'SELECT 1',
        setup: ['PRAGMA user_version = ${AppDatabase.latestVersion + 1}'],
      );
      final db = AppDatabase(NativeDatabase(file));
      await expectLater(
        db.customSelect('SELECT 1').get(),
        throwsA(
          predicate((e) => '$e'.contains('SCHEMA_DOWNGRADE_UNSUPPORTED')),
        ),
      );
      await db.close();
      expect(await userVersion(file), AppDatabase.latestVersion + 1);
    },
  );

  test(
    'schéma créé par un exécuteur brut identique (contrôle croisé)',
    () async {
      final db = AppDatabase(NativeDatabase(file));
      final viaDrift = await schemaOfDb(db);
      await db.close();
      final executor = NativeDatabase(file, enableMigrations: false);
      await executor.ensureOpen(_Raw());
      addTearDown(executor.close);
      expect(await schemaOf(executor), viaDrift);
    },
  );

  group('migration v2 → dernière version avec données (fictives)', () {
    const owner = '11111111-1111-4111-8111-111111111111';
    const wallet = '22222222-2222-4222-8222-222222222222';
    const income = '33333333-3333-4333-8333-333333333333';
    const tx1 = '44444444-4444-4444-8444-444444444444';
    const tx2 = '55555555-5555-4555-8555-555555555555';
    const e1 = '66666666-6666-4666-8666-666666666666';
    const e2 = '77777777-7777-4777-8777-777777777777';

    /// Base v2 réelle : schéma figé v2, données de référence v2, puis des
    /// écritures (dont une contre-passation) passées par les triggers v2.
    List<String> v2Setup() {
      final ddl = File(_v2SnapshotPath).readAsStringSync();
      final statements = [
        for (final chunk in ddl.split(RegExp(r';\n\n-- ')))
          chunk
              .replaceFirst(RegExp(r'^-- [^\n]*\n|^[^\n]*\n'), '')
              .replaceAll(RegExp(r';\s*$'), ''),
      ];
      // Tables d'abord (les index et triggers les référencent).
      statements.sort(
        (a, b) => (a.startsWith('CREATE TABLE') ? 0 : 1).compareTo(
          b.startsWith('CREATE TABLE') ? 0 : 1,
        ),
      );
      String posting(
        String id,
        String entry,
        String acc,
        int line,
        String side,
        int amount,
      ) =>
          "INSERT INTO postings VALUES ('$id', '$entry', '$owner', 'XAF', "
          "'$acc', $line, '$side', $amount)";
      return [
        ...statements,
        "INSERT INTO account_functions VALUES ('WALLET', 'ASSET', 0, 1), "
            "('GENERAL_INCOME', 'INCOME', 1, 0), "
            "('GENERAL_EXPENSE', 'EXPENSE', 1, 0), ('FEES', 'EXPENSE', 1, 0), "
            "('OPENING_EQUITY', 'EQUITY', 1, 0), "
            "('RECONCILIATION_GAIN', 'INCOME', 1, 0), "
            "('RECONCILIATION_LOSS', 'EXPENSE', 1, 0)",
        "INSERT INTO transaction_kinds VALUES ('JOURNAL_ENTRY', 1), "
            "('REVERSAL', 1)",
        "INSERT INTO users VALUES ('$owner', 0)",
        "INSERT INTO accounts VALUES ('$wallet', '$owner', 'ASSET', 'WALLET', "
            "'XAF', 0, NULL)",
        "INSERT INTO accounts VALUES ('$income', '$owner', 'INCOME', "
            "'GENERAL_INCOME', 'XAF', 0, NULL)",
        "INSERT INTO transactions (id, owner_id, kind, status, idempotency_key, "
            "payload_hash, occurred_at, recorded_at) VALUES ('$tx1', '$owner', "
            "'JOURNAL_ENTRY', 'DRAFT', 'v2-key-001', '${'a' * 64}', 1, 1)",
        "INSERT INTO journal_entries VALUES ('$e1', '$tx1', '$owner', 'XAF')",
        posting(
          '88888888-8888-4888-8888-888888888881',
          e1,
          wallet,
          1,
          'DEBIT',
          60000,
        ),
        posting(
          '88888888-8888-4888-8888-888888888882',
          e1,
          income,
          2,
          'CREDIT',
          60000,
        ),
        "UPDATE transactions SET status = 'POSTED', posted_at = 2 "
            "WHERE id = '$tx1'",
        "INSERT INTO transactions (id, owner_id, kind, status, idempotency_key, "
            "payload_hash, occurred_at, recorded_at, reversal_of) VALUES "
            "('$tx2', '$owner', 'REVERSAL', 'DRAFT', 'v2-key-002', "
            "'${'b' * 64}', 3, 3, '$tx1')",
        "INSERT INTO journal_entries VALUES ('$e2', '$tx2', '$owner', 'XAF')",
        posting(
          '88888888-8888-4888-8888-888888888883',
          e2,
          wallet,
          1,
          'CREDIT',
          60000,
        ),
        posting(
          '88888888-8888-4888-8888-888888888884',
          e2,
          income,
          2,
          'DEBIT',
          60000,
        ),
        "UPDATE transactions SET status = 'POSTED', posted_at = 4 "
            "WHERE id = '$tx2'",
        "UPDATE transactions SET status = 'REVERSED', reversed_at = 4 "
            "WHERE id = '$tx1'",
        'PRAGMA user_version = 2',
      ];
    }

    test(
      'base v2 fabriquée = instantané v2 (contrôle du dispositif)',
      () async {
        await raw(file, 'SELECT 1', setup: v2Setup());
        final executor = NativeDatabase(file, enableMigrations: false);
        await executor.ensureOpen(_Raw());
        addTearDown(executor.close);
        expect(
          await schemaOf(executor),
          File(_v2SnapshotPath).readAsStringSync().trimRight(),
        );
      },
    );

    test(
      'données conservées, schéma = base neuve, nouvelles tables vides',
      () async {
        await raw(file, 'SELECT 1', setup: v2Setup());
        final before = await raw(
          file,
          'SELECT id, status, reversal_of FROM transactions ORDER BY id',
        );
        final db = AppDatabase(NativeDatabase(file));
        final schema = await schemaOfDb(db);
        final ledger = SqliteAccountingLedger(db);
        expect((await ledger.balanceOf(owner, wallet)).minor, BigInt.zero);
        expect((await ledger.balanceOf(owner, income)).minor, BigInt.zero);
        for (final t in [
          'wallets',
          'access_instruments',
          'reconciliations',
          'wallet_status_events',
          'command_receipts',
          'categories',
          'transaction_details',
        ]) {
          final n = await db
              .customSelect('SELECT count(*) AS n FROM $t')
              .getSingle();
          expect(n.read<int>('n'), 0, reason: t);
        }
        await db.close();
        expect(await userVersion(file), AppDatabase.latestVersion);
        expect(
          await raw(
            file,
            'SELECT id, status, reversal_of FROM transactions ORDER BY id',
          ),
          before,
        );
        final fresh = AppDatabase.inMemory();
        addTearDown(fresh.close);
        expect(schema, await schemaOfDb(fresh));
      },
    );

    test(
      'migration v2 → v3 interrompue : base v2 et données intactes',
      () async {
        await raw(file, 'SELECT 1', setup: v2Setup());
        final db = AppDatabase(
          NativeDatabase(file),
          onMigrationStep: (v) {
            if (v == 3) throw StateError('interruption simulée');
          },
        );
        await expectLater(db.customSelect('SELECT 1').get(), throwsA(anything));
        await db.close();
        expect(await userVersion(file), 2);
        final executor = NativeDatabase(file, enableMigrations: false);
        await executor.ensureOpen(_Raw());
        addTearDown(executor.close);
        expect(
          await schemaOf(executor),
          File(_v2SnapshotPath).readAsStringSync().trimRight(),
        );
        final tx = await executor.runSelect(
          'SELECT count(*) AS n FROM transactions',
          const [],
        );
        expect(tx.single['n'], 2);
      },
    );
  });

  group('migration v3 → v4 avec données (fictives)', () {
    const owner = '11111111-1111-4111-8111-111111111111';
    const wallet = '22222222-2222-4222-8222-222222222222';
    const equity = '33333333-3333-4333-8333-333333333333';
    const walletRow = '99999999-9999-4999-8999-999999999999';
    const tx1 = '44444444-4444-4444-8444-444444444444';
    const tx2 = '55555555-5555-4555-8555-555555555555';
    const e1 = '66666666-6666-4666-8666-666666666666';
    const e2 = '77777777-7777-4777-8777-777777777777';
    // 5 décembre 2026 23:30 UTC = 6 décembre 00:30 à Douala.
    const lateEvening = 1796513400000;

    List<String> v3Setup() {
      final statements = snapshotStatements(_v3SnapshotPath);
      String posting(
        String id,
        String entry,
        String acc,
        int line,
        String side,
        int amount,
      ) =>
          "INSERT INTO postings VALUES ('$id', '$entry', '$owner', 'XAF', "
          "'$acc', $line, '$side', $amount)";
      return [
        ...statements,
        "INSERT INTO account_functions VALUES ('WALLET', 'ASSET', 0, 1), "
            "('GENERAL_INCOME', 'INCOME', 1, 0), "
            "('GENERAL_EXPENSE', 'EXPENSE', 1, 0), ('FEES', 'EXPENSE', 1, 0), "
            "('OPENING_EQUITY', 'EQUITY', 1, 0), "
            "('RECONCILIATION_GAIN', 'INCOME', 1, 0), "
            "('RECONCILIATION_LOSS', 'EXPENSE', 1, 0)",
        "INSERT INTO transaction_kinds VALUES ('JOURNAL_ENTRY', 1), "
            "('REVERSAL', 1), ('OPENING_BALANCE', 1), ('TRANSFER', 1), "
            "('FEE', 1), ('RECONCILIATION_ADJUSTMENT', 1)",
        "INSERT INTO users VALUES ('$owner', 0)",
        "INSERT INTO accounts VALUES ('$wallet', '$owner', 'ASSET', 'WALLET', "
            "'XAF', 0, NULL)",
        "INSERT INTO accounts VALUES ('$equity', '$owner', 'EQUITY', "
            "'OPENING_EQUITY', 'XAF', 0, NULL)",
        "INSERT INTO wallets VALUES ('$walletRow', '$owner', '$wallet', 'XAF', "
            "'WALLET', 'CASH', 'NON_NEGATIVE', 'Caisse fictive', 0)",
        "INSERT INTO transactions (id, owner_id, kind, status, idempotency_key, "
            "payload_hash, occurred_at, recorded_at) VALUES ('$tx1', '$owner', "
            "'OPENING_BALANCE', 'DRAFT', 'v3-key-001', '${'a' * 64}', "
            "$lateEvening, $lateEvening)",
        "INSERT INTO journal_entries VALUES ('$e1', '$tx1', '$owner', 'XAF')",
        posting(
          '88888888-8888-4888-8888-888888888881',
          e1,
          wallet,
          1,
          'DEBIT',
          40000,
        ),
        posting(
          '88888888-8888-4888-8888-888888888882',
          e1,
          equity,
          2,
          'CREDIT',
          40000,
        ),
        "UPDATE transactions SET status = 'POSTED', posted_at = 2 "
            "WHERE id = '$tx1'",
        "INSERT INTO transactions (id, owner_id, kind, status, idempotency_key, "
            "payload_hash, occurred_at, recorded_at, reversal_of) VALUES "
            "('$tx2', '$owner', 'REVERSAL', 'DRAFT', 'v3-key-002', "
            "'${'b' * 64}', 3, 3, '$tx1')",
        "INSERT INTO journal_entries VALUES ('$e2', '$tx2', '$owner', 'XAF')",
        posting(
          '88888888-8888-4888-8888-888888888883',
          e2,
          wallet,
          1,
          'CREDIT',
          40000,
        ),
        posting(
          '88888888-8888-4888-8888-888888888884',
          e2,
          equity,
          2,
          'DEBIT',
          40000,
        ),
        "UPDATE transactions SET status = 'POSTED', posted_at = 4 "
            "WHERE id = '$tx2'",
        "UPDATE transactions SET status = 'REVERSED', reversed_at = 4 "
            "WHERE id = '$tx1'",
        'PRAGMA user_version = 3',
      ];
    }

    test(
      'base v3 fabriquée = instantané v3 (contrôle du dispositif)',
      () async {
        await raw(file, 'SELECT 1', setup: v3Setup());
        final executor = NativeDatabase(file, enableMigrations: false);
        await executor.ensureOpen(_Raw());
        addTearDown(executor.close);
        expect(
          await schemaOf(executor),
          File(_v3SnapshotPath).readAsStringSync().trimRight(),
        );
      },
    );

    test('données conservées, dates civiles calculées et marquées MIGRATION', () async {
      await raw(file, 'SELECT 1', setup: v3Setup());
      final before = await raw(
        file,
        'SELECT id, kind, status, occurred_at, reversal_of FROM transactions '
        'ORDER BY id',
      );
      final db = AppDatabase(NativeDatabase(file));
      final schema = await schemaOfDb(db);
      final dates = await db
          .customSelect(
            'SELECT transaction_id, occurred_on, time_zone, source '
            'FROM transaction_civil_dates ORDER BY transaction_id',
          )
          .get();
      expect(dates.map((r) => r.read<String>('source')).toSet(), {'MIGRATION'});
      expect(
        dates.first.read<String>('occurred_on'),
        '2026-12-06',
        reason: '23:30 UTC = 00:30 à Douala, jour suivant',
      );
      expect(dates.first.read<String>('time_zone'), 'Africa/Douala');
      final w = await db.customSelect('SELECT label FROM wallets').getSingle();
      expect(w.read<String>('label'), 'Caisse fictive');
      await db.close();
      expect(await userVersion(file), AppDatabase.latestVersion);
      expect(
        await raw(
          file,
          'SELECT id, kind, status, occurred_at, reversal_of FROM transactions '
          'ORDER BY id',
        ),
        before,
        reason: 'aucune écriture modifiée',
      );
      final fresh = AppDatabase.inMemory();
      addTearDown(fresh.close);
      expect(schema, await schemaOfDb(fresh));
    });

    test(
      'v3 → v7 puis v7 → v8 : libellé conservé, renommage tracé obligatoire',
      () async {
        await raw(file, 'SELECT 1', setup: v3Setup());
        // Base v7 réelle (celle de V0.2.1) : migration arrêtée avant v8.
        final v7 = AppDatabase(
          NativeDatabase(file),
          onMigrationStep: (v) {
            if (v == 8) throw StateError('interruption simulée');
          },
        );
        await expectLater(v7.customSelect('SELECT 1').get(), throwsA(anything));
        await v7.close();
        expect(await userVersion(file), 7);
        final v7Executor = NativeDatabase(file, enableMigrations: false);
        await v7Executor.ensureOpen(_Raw());
        expect(
          await schemaOf(v7Executor),
          File(_v7SnapshotPath).readAsStringSync().trimRight(),
          reason: 'v7 → v8 interrompue : base v7 intacte',
        );
        await v7Executor.close();

        final db = AppDatabase(NativeDatabase(file));
        addTearDown(db.close);
        final w = await db
            .customSelect('SELECT label FROM wallets')
            .getSingle();
        expect(w.read<String>('label'), 'Caisse fictive');
        for (final t in ['wallet_label_changes', 'backup_events']) {
          final n = await db
              .customSelect('SELECT count(*) AS n FROM $t')
              .getSingle();
          expect(n.read<int>('n'), 0, reason: t);
        }
        await expectLater(
          db.customStatement(
            "UPDATE wallets SET label = 'Autre' WHERE id = '$walletRow'",
          ),
          throwsA(predicate((e) => '$e'.contains('WALLET_LABEL_UNTRACKED'))),
        );
        await expectLater(
          db.customStatement(
            'INSERT INTO wallet_label_changes VALUES '
            "('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', '$owner', '$walletRow', "
            "'Mauvais', 'Autre', 5)",
          ),
          throwsA(predicate((e) => '$e'.contains('WALLET_LABEL_INVALID'))),
        );
        await db.customStatement(
          'INSERT INTO wallet_label_changes VALUES '
          "('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', '$owner', '$walletRow', "
          "'Caisse fictive', 'Caisse maison', 5)",
        );
        await db.customStatement(
          "UPDATE wallets SET label = 'Caisse maison' WHERE id = '$walletRow'",
        );
        await expectLater(
          db.customStatement('DELETE FROM wallet_label_changes'),
          throwsA(predicate((e) => '$e'.contains('EVENT_IMMUTABLE'))),
        );
      },
    );

    test('migration v3 → v4 interrompue : base v3 intacte', () async {
      await raw(file, 'SELECT 1', setup: v3Setup());
      final db = AppDatabase(
        NativeDatabase(file),
        onMigrationStep: (v) {
          if (v == 4) throw StateError('interruption simulée');
        },
      );
      await expectLater(db.customSelect('SELECT 1').get(), throwsA(anything));
      await db.close();
      expect(await userVersion(file), 3);
      final executor = NativeDatabase(file, enableMigrations: false);
      await executor.ensureOpen(_Raw());
      addTearDown(executor.close);
      expect(
        await schemaOf(executor),
        File(_v3SnapshotPath).readAsStringSync().trimRight(),
      );
    });
  });

  group('migration v4 → v5', () {
    late Directory dir;
    late File file;
    setUp(() {
      dir = Directory.systemTemp.createTempSync('fa_v5_');
      file = File('${dir.path}/v4.sqlite');
    });
    tearDown(() => dir.deleteSync(recursive: true));

    List<String> v4Setup() => [
      ...snapshotStatements(_v4SnapshotPath),
      'PRAGMA user_version = 4',
    ];

    test('base v4 (instantané) → dernière version : tables ajoutées, schéma '
        'identique à une base neuve', () async {
      await raw(file, 'SELECT 1', setup: v4Setup());
      final db = AppDatabase(NativeDatabase(file));
      final schema = await schemaOfDb(db);
      await db.close();
      expect(await userVersion(file), AppDatabase.latestVersion);
      final fresh = AppDatabase.inMemory();
      addTearDown(fresh.close);
      expect(schema, await schemaOfDb(fresh));
    });

    test('migration v4 → v5 interrompue : base v4 intacte', () async {
      await raw(file, 'SELECT 1', setup: v4Setup());
      final db = AppDatabase(
        NativeDatabase(file),
        onMigrationStep: (v) {
          if (v == 5) throw StateError('interruption simulée');
        },
      );
      await expectLater(db.customSelect('SELECT 1').get(), throwsA(anything));
      await db.close();
      expect(await userVersion(file), 4);
      final tables = await raw(
        file,
        "SELECT name FROM sqlite_master WHERE name = 'recovery_keys'",
      );
      expect(tables, isEmpty);
    });
  });

  group('migration v5 → v6', () {
    late Directory dir;
    late File file;
    setUp(() {
      dir = Directory.systemTemp.createTempSync('fa_v6_');
      file = File('${dir.path}/v5.sqlite');
    });
    tearDown(() => dir.deleteSync(recursive: true));

    test('instantané v5 → v6 : schéma identique à une base neuve', () async {
      await raw(
        file,
        'SELECT 1',
        setup: [
          ...snapshotStatements(_v5SnapshotPath),
          'PRAGMA user_version = 5',
        ],
      );
      final db = AppDatabase(NativeDatabase(file));
      final schema = await schemaOfDb(db);
      await db.close();
      expect(await userVersion(file), AppDatabase.latestVersion);
      final fresh = AppDatabase.inMemory();
      addTearDown(fresh.close);
      expect(schema, await schemaOfDb(fresh));
    });

    test('migration v5 → v6 interrompue : base v5 intacte', () async {
      await raw(
        file,
        'SELECT 1',
        setup: [
          ...snapshotStatements(_v5SnapshotPath),
          'PRAGMA user_version = 5',
        ],
      );
      final db = AppDatabase(
        NativeDatabase(file),
        onMigrationStep: (v) {
          if (v == 6) throw StateError('interruption simulée');
        },
      );
      await expectLater(db.customSelect('SELECT 1').get(), throwsA(anything));
      await db.close();
      expect(await userVersion(file), 5);
      final tables = await raw(
        file,
        "SELECT name FROM sqlite_master WHERE name = 'budget_lines'",
      );
      expect(tables, isEmpty);
    });
  });

  group('migration v6 → v7', () {
    late Directory dir;
    late File file;
    setUp(() {
      dir = Directory.systemTemp.createTempSync('fa_v7_');
      file = File('${dir.path}/v6.sqlite');
    });
    tearDown(() => dir.deleteSync(recursive: true));

    test('instantané v6 → v7 : schéma identique à une base neuve', () async {
      await raw(
        file,
        'SELECT 1',
        setup: [
          ...snapshotStatements(_v6SnapshotPath),
          'PRAGMA user_version = 6',
        ],
      );
      final db = AppDatabase(NativeDatabase(file));
      final schema = await schemaOfDb(db);
      await db.close();
      expect(await userVersion(file), AppDatabase.latestVersion);
      final fresh = AppDatabase.inMemory();
      addTearDown(fresh.close);
      expect(schema, await schemaOfDb(fresh));
    });

    test('migration v6 → v7 interrompue : base v6 intacte', () async {
      await raw(
        file,
        'SELECT 1',
        setup: [
          ...snapshotStatements(_v6SnapshotPath),
          'PRAGMA user_version = 6',
        ],
      );
      final db = AppDatabase(
        NativeDatabase(file),
        onMigrationStep: (v) {
          if (v == 7) throw StateError('interruption simulée');
        },
      );
      await expectLater(db.customSelect('SELECT 1').get(), throwsA(anything));
      await db.close();
      expect(await userVersion(file), 6);
      final tables = await raw(
        file,
        "SELECT name FROM sqlite_master WHERE name = 'cycle_closures'",
      );
      expect(tables, isEmpty);
    });
  });

  group('v8 → v9 (planification)', () {
    late Directory dir;
    late File file;
    setUp(() {
      dir = Directory.systemTemp.createTempSync('fa_v9_');
      file = File('${dir.path}/v8.sqlite');
    });
    tearDown(() => dir.deleteSync(recursive: true));

    const owner = '11111111-1111-4111-8111-111111111111';
    String category(int n, String kind, String label, int isDefault) =>
        'INSERT INTO categories (id, owner_id, kind, label, label_search, '
        'is_default, created_at) VALUES '
        "('0000000$n-0000-4000-8000-000000000000', '$owner', '$kind', "
        "'$label', '$label', $isDefault, 0)";
    List<String> v8Setup() => [
      ...snapshotStatements(_v8SnapshotPath),
      "INSERT INTO users VALUES ('$owner', 0)",
      category(1, 'EXPENSE', 'Alimentation', 1),
      category(2, 'EXPENSE', 'Loisirs', 1),
      category(3, 'EXPENSE', 'Transport', 0),
      category(4, 'INCOME', 'Logement', 1),
      'PRAGMA user_version = 8',
    ];

    test('schéma identique à une base neuve ; catégories conservées ; seules '
        'les catégories d\'origine prévues sont essentielles', () async {
      await raw(file, 'SELECT 1', setup: v8Setup());
      final db = AppDatabase(NativeDatabase(file));
      addTearDown(db.close);
      final fresh = AppDatabase.inMemory();
      addTearDown(fresh.close);
      expect(await schemaOfDb(db), await schemaOfDb(fresh));
      expect(
        (await db.customSelect('SELECT id FROM categories').get()).length,
        4,
      );
      final essential = await db
          .customSelect(
            'SELECT c.label FROM category_essentials x '
            'JOIN categories c ON c.id = x.category_id WHERE x.essential = 1',
          )
          .get();
      expect(essential.map((r) => r.read<String>('label')), ['Alimentation']);
    });

    test('interrompue : base v8 intacte', () async {
      await raw(file, 'SELECT 1', setup: v8Setup());
      final db = AppDatabase(
        NativeDatabase(file),
        onMigrationStep: (v) {
          if (v == 9) throw StateError('interruption simulée');
        },
      );
      await expectLater(db.customSelect('SELECT 1').get(), throwsA(anything));
      await db.close();
      expect(await userVersion(file), 8);
      final executor = NativeDatabase(file, enableMigrations: false);
      await executor.ensureOpen(_Raw());
      expect(
        await schemaOf(executor),
        File(_v8SnapshotPath).readAsStringSync().trimRight(),
      );
      await executor.close();
    });
  });

  for (final (from, path) in [
    (9, _v9SnapshotPath),
    (10, _v10SnapshotPath),
    (11, _v11SnapshotPath),
    (12, _v12SnapshotPath),
    (13, _v13SnapshotPath),
    (14, _v14SnapshotPath),
    (15, _v15SnapshotPath),
    (16, _v16SnapshotPath),
    (17, _v17SnapshotPath),
  ]) {
    test(
      'v$from → v${from + 1} et suivantes : schéma identique à une base neuve ; interruption sans '
      'perte',
      () async {
        final dir = Directory.systemTemp.createTempSync('fa_v$from');
        addTearDown(() => dir.deleteSync(recursive: true));
        final file = File('${dir.path}/v$from.sqlite');
        await raw(
          file,
          'SELECT 1',
          setup: [...snapshotStatements(path), 'PRAGMA user_version = $from'],
        );
        final interrupted = AppDatabase(
          NativeDatabase(file),
          onMigrationStep: (_) => throw StateError('interruption simulée'),
        );
        await expectLater(
          interrupted.customSelect('SELECT 1').get(),
          throwsA(anything),
        );
        await interrupted.close();
        expect(await userVersion(file), from);
        final executor = NativeDatabase(file, enableMigrations: false);
        await executor.ensureOpen(_Raw());
        expect(
          await schemaOf(executor),
          File(path).readAsStringSync().trimRight(),
        );
        await executor.close();

        final db = AppDatabase(NativeDatabase(file));
        addTearDown(db.close);
        final fresh = AppDatabase.inMemory();
        addTearDown(fresh.close);
        expect(await schemaOfDb(db), await schemaOfDb(fresh));
      },
    );
  }
}
