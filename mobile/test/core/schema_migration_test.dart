import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/accounting/domain/account.dart';
import 'package:financial_assistant/features/accounting/domain/commands.dart';
import 'package:financial_assistant/features/accounting/infrastructure/sqlite_accounting_ledger.dart';

/// Migrations SQLite (docs/ACCOUNTING_SCHEMA.md §8, ADR-066).
///
/// La version 1 (V0.0) n'avait aucune table : une base v1 est une base
/// vide dont `user_version` vaut 1, exactement ce que V0.0 produisait.
const _snapshotPath = 'test/core/schema/schema_v2.sql';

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

  test('base neuve : version 2 et schéma figé par l\'instantané', () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 2);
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
  });

  test('la version 2 crée toutes les entités du fichier .drift', () {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    expect(
      db.allSchemaEntities.map((e) => e.entityName).toSet(),
      AppDatabase.v2Entities.toSet(),
    );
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
    expect(kinds.map((r) => r.read<String>('code')), [
      'JOURNAL_ENTRY',
      'REVERSAL',
    ]);
  });

  test('migration v1 → v2 : schéma identique à une base neuve', () async {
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
    expect(await userVersion(file), 2);

    final fresh = AppDatabase.inMemory();
    addTearDown(fresh.close);
    expect(migratedSchema, await schemaOfDb(fresh));

    // Réouverture : aucune migration rejouée, données conservées.
    final reopened = AppDatabase(NativeDatabase(file));
    addTearDown(reopened.close);
    final balance = await SqliteAccountingLedger(reopened)
        .balanceOf(owner, wallet.id);
    expect(balance.minor, BigInt.from(537));
  });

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
      await raw(file, 'SELECT 1', setup: ['PRAGMA user_version = 3']);
      final db = AppDatabase(NativeDatabase(file));
      await expectLater(
        db.customSelect('SELECT 1').get(),
        throwsA(
          predicate((e) => '$e'.contains('SCHEMA_DOWNGRADE_UNSUPPORTED')),
        ),
      );
      await db.close();
      expect(await userVersion(file), 3);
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
}
