import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/backup/backup_archive.dart';
import 'package:financial_assistant/core/config/app_environment.dart';
import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/database/encrypted_database.dart';
import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/core/security/database_key.dart';
import 'package:financial_assistant/core/security/recovery_key.dart';
import 'package:financial_assistant/features/accounting/infrastructure/sqlite_accounting_ledger.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_budget_store.dart';
import 'package:financial_assistant/features/transactions/application/operations_service.dart';
import 'package:financial_assistant/features/transactions/infrastructure/sqlite_operations_repository.dart';
import 'package:financial_assistant/features/wallets/application/wallet_service.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';
import 'package:financial_assistant/features/wallets/infrastructure/sqlite_wallet_repository.dart';

import '../../support/schema_downgrade.dart';

/// Sauvegarde chiffrée portable et restauration (V0.2 lot 3, ADR-085) sur
/// de vrais fichiers chiffrés par sqlite3mc. Données fictives.
void main() {
  const env = AppEnvironment.prod;
  late Directory dir;
  late File main;
  late DatabaseKey deviceKey;
  late RecoveryKey recovery;
  var seq = 0;
  String key() => 'bk-key-${seq++}';

  setUp(() {
    dir = Directory.systemTemp.createTempSync('fa_backup_');
    main = File('${dir.path}/financial_assistant_prod.sqlite');
    deviceKey = DatabaseKey.generate();
    recovery = RecoveryKey(DatabaseKey.generate().bytes);
  });
  tearDown(() => dir.deleteSync(recursive: true));

  /// Base chiffrée avec un portefeuille, un revenu et une dépense.
  Future<AppDatabase> populated() async {
    final db = EncryptedDatabase.open(main, deviceKey, background: false);
    final ledger = SqliteAccountingLedger(db);
    final store = SqliteBudgetStore(db);
    final wallets = WalletService(
      ledger: ledger,
      budget: store,
      repository: SqliteWalletRepository(db),
      unitOfWork: DriftUnitOfWork(db),
    );
    final ops = OperationsService(
      ledger: ledger,
      budget: store,
      wallets: wallets,
      repository: SqliteOperationsRepository(db),
      unitOfWork: DriftUnitOfWork(db),
    );
    final owner = await wallets.bootstrap();
    final cash = await wallets.createWallet(
      ownerId: owner,
      idempotencyKey: key(),
      label: 'Caisse fictive',
      type: WalletType.cash,
      occurredAt: DateTime.utc(2026, 11, 10, 10),
      opening: Money(20000, Currency.xaf),
    );
    await ops.recordIncome(
      ownerId: owner,
      idempotencyKey: key(),
      walletId: cash.id,
      amount: Money(10000, Currency.xaf),
      occurredAt: DateTime.utc(2026, 11, 12, 10),
    );
    await ops.recordExpense(
      ownerId: owner,
      idempotencyKey: key(),
      walletId: cash.id,
      amount: Money(2500, Currency.xaf),
      occurredAt: DateTime.utc(2026, 11, 13, 10),
    );
    return db;
  }

  Future<Map<String, int>> balances(AppDatabase db) async => {
    for (final r
        in await db
            .customSelect(
              'SELECT w.label, '
              "sum(CASE p.side WHEN 'DEBIT' THEN p.amount_minor "
              'ELSE -p.amount_minor END) AS b FROM wallets w '
              'JOIN postings p ON p.account_id = w.account_id GROUP BY w.id',
            )
            .get())
      r.read<String>('label'): r.read<int>('b'),
  };

  /// Contenu complet de chaque table, dans un ordre stable.
  Future<Map<String, List<String>>> contents(AppDatabase db) async {
    final tables = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name NOT LIKE 'sqlite_%' ORDER BY name",
        )
        .get();
    return {
      for (final t in tables.map((r) => r.read<String>('name')))
        t: [
          for (final r in await db.customSelect('SELECT * FROM $t').get())
            '${r.data}',
        ]..sort(),
    };
  }

  Future<File> backupOf(AppDatabase db, {AppEnvironment e = env}) async {
    final out = File('${dir.path}/sauvegarde.fabackup');
    await BackupArchive.create(db: db, out: out, key: recovery, environment: e);
    return out;
  }

  Matcher refused(String code) =>
      throwsA(isA<BackupException>().having((x) => x.code, 'code', code));

  test('aller-retour : sauvegarde chiffrée par la clé de récupération, '
      'restaurée avec une nouvelle clé d\'appareil (Keystore perdu)', () async {
    final db = await populated();
    final before = await balances(db);
    final out = await backupOf(db);
    await db.close();

    expect(EncryptedDatabase.isPlain(out), isFalse);
    expect(
      () => EncryptedDatabase.openVerified(out, deviceKey, background: false),
      throwsA(anything),
      reason: 'la clé de l\'appareil ne lit pas la sauvegarde',
    );
    final info = await BackupArchive.verify(
      file: out,
      key: recovery,
      environment: env,
    );
    expect(info.schemaVersion, AppDatabase.latestVersion);
    expect(info.wallets, 1);
    expect(info.transactions, greaterThanOrEqualTo(3));

    // Nouvel appareil : nouvelle clé, aucune base.
    main.renameSync('${dir.path}/ancien_appareil.sqlite');
    final newDevice = DatabaseKey.generate();
    final staging = File('${dir.path}/restore.staging');
    await BackupArchive.stage(
      backup: out,
      key: recovery,
      deviceKey: newDevice,
      staging: staging,
      environment: env,
    );
    final kept = await BackupArchive.install(
      staging: staging,
      main: main,
      now: DateTime.utc(2026, 12, 7),
    );
    expect(kept, isNull);
    final restored = await EncryptedDatabase.openVerified(
      main,
      newDevice,
      background: false,
    );
    addTearDown(restored.close);
    expect(await balances(restored), before);
    final appId = await restored
        .customSelect('PRAGMA application_id')
        .getSingle();
    expect(appId.data.values.first, 0, reason: 'base de travail, pas copie');
  });

  test(
    'mauvaise clé de récupération : refus net, base courante intacte',
    () async {
      final db = await populated();
      final out = await backupOf(db);
      final wrong = RecoveryKey(DatabaseKey.generate().bytes);
      await expectLater(
        BackupArchive.verify(file: out, key: wrong, environment: env),
        refused('BACKUP_UNREADABLE'),
      );
      final staging = File('${dir.path}/restore.staging');
      await expectLater(
        BackupArchive.stage(
          backup: out,
          key: wrong,
          deviceKey: deviceKey,
          staging: staging,
          environment: env,
        ),
        refused('BACKUP_UNREADABLE'),
      );
      expect(staging.existsSync(), isFalse);
      expect((await balances(db))['Caisse fictive'], 27500);
      await db.close();
    },
  );

  test('fichier altéré ou tronqué : détecté avant tout remplacement '
      '(AC-121-01)', () async {
    final db = await populated();
    final out = await backupOf(db);
    await db.close();
    final bytes = out.readAsBytesSync();

    final altered = File('${dir.path}/altere.fabackup')
      ..writeAsBytesSync(Uint8List.fromList(bytes)..[bytes.length ~/ 2] ^= 1);
    await expectLater(
      BackupArchive.verify(file: altered, key: recovery, environment: env),
      throwsA(isA<BackupException>()),
    );
    final truncated = File('${dir.path}/tronque.fabackup')
      ..writeAsBytesSync(bytes.sublist(0, bytes.length - 4096));
    await expectLater(
      BackupArchive.verify(file: truncated, key: recovery, environment: env),
      throwsA(isA<BackupException>()),
    );
    final mainBytes = main.readAsBytesSync();
    final staging = File('${dir.path}/restore.staging');
    await expectLater(
      BackupArchive.stage(
        backup: altered,
        key: recovery,
        deviceKey: deviceKey,
        staging: staging,
        environment: env,
      ),
      throwsA(isA<BackupException>()),
    );
    expect(staging.existsSync(), isFalse);
    expect(main.readAsBytesSync(), mainBytes);
  });

  test('variantes jamais mélangées ; base de travail refusée comme '
      'sauvegarde', () async {
    final db = await populated();
    final dev = await backupOf(db, e: AppEnvironment.dev);
    await expectLater(
      BackupArchive.verify(file: dev, key: recovery, environment: env),
      refused('BACKUP_WRONG_ENVIRONMENT'),
    );
    await db.close();
    // Base de travail chiffrée avec les octets de la clé de récupération.
    final work = File('${dir.path}/travail.sqlite');
    final w = EncryptedDatabase.open(
      work,
      DatabaseKey(recovery.bytes),
      background: false,
    );
    await w.customSelect('SELECT 1').get();
    await w.close();
    await expectLater(
      BackupArchive.verify(file: work, key: recovery, environment: env),
      refused('NOT_A_BACKUP'),
    );
  });

  test('schéma plus récent refusé ; incohérence comptable détectée', () async {
    final db = await populated();
    final out = await backupOf(db);
    await db.close();

    AppDatabase raw(File f) => AppDatabase(
      NativeDatabase(f, setup: EncryptedDatabase.keyedSetup(recovery.hex)),
    );
    final newer = File('${dir.path}/recente.fabackup');
    out.copySync(newer.path);
    final r1 = AppDatabase(
      NativeDatabase(
        newer,
        setup: (d) {
          EncryptedDatabase.keyedSetup(recovery.hex)(d);
          d.execute('PRAGMA user_version = ${AppDatabase.latestVersion + 1}');
        },
      ),
    );
    await expectLater(r1.customSelect('SELECT 1').get(), throwsA(anything));
    await r1.close();
    await expectLater(
      BackupArchive.verify(file: newer, key: recovery, environment: env),
      refused('BACKUP_TOO_NEW'),
    );

    final broken = File('${dir.path}/incoherente.fabackup');
    out.copySync(broken.path);
    final r2 = raw(broken);
    final triggers = await r2
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'trigger' "
          "AND tbl_name = 'budget_lines'",
        )
        .get();
    for (final t in triggers) {
      await r2.customStatement('DROP TRIGGER ${t.read<String>('name')}');
    }
    await r2.customStatement(
      'DELETE FROM budget_lines WHERE rowid = (SELECT max(rowid) '
      'FROM budget_lines)',
    );
    await r2.close();
    await expectLater(
      BackupArchive.verify(file: broken, key: recovery, environment: env),
      refused('BACKUP_CORRUPTED'),
    );
  });

  test('sauvegarde d\'un schéma plus ancien : restaurée puis migrée', () async {
    final db = await populated();
    final before = await balances(db);
    await downgradeSchema(db, 6);
    final out = await backupOf(db);
    await db.close();
    final staging = File('${dir.path}/restore.staging');
    final info = await BackupArchive.stage(
      backup: out,
      key: recovery,
      deviceKey: deviceKey,
      staging: staging,
      environment: env,
    );
    expect(info.schemaVersion, 6);
    final restored = await EncryptedDatabase.openVerified(
      staging,
      deviceKey,
      background: false,
    );
    addTearDown(restored.close);
    final v = await restored.customSelect('PRAGMA user_version').getSingle();
    expect(v.data.values.first, AppDatabase.latestVersion);
    expect(await balances(restored), before);
  });

  for (final (release, old) in [('0.2.1', 7), ('0.2.2', 8)]) {
    test('V$release (v$old) → version courante : mise à jour sur place et '
        'restauration d\'une sauvegarde v$old, chaque ligne conservée ; '
        'interruption sans perte', () async {
      final db = await populated();
      await downgradeSchema(db, old);
      final before = await contents(db);
      expect(before['transactions'], isNotEmpty);
      expect(before['budget_lines'], isNotEmpty);
      final added = {
        if (old < 8) ...['wallet_label_changes', 'backup_events'],
        'cycle_plans',
        'cycle_plan_lines',
        'alert_thresholds',
        'allocation_alternatives',
        'owner_profiles',
        'income_sources',
        'expected_incomes',
        'income_transaction_sources',
        'counterparties',
        'obligations',
        'obligation_operations',
        'recurrences',
        'recurrence_occurrences',
        'goals',
        'goal_versions',
        'coach_preferences',
        'alert_rule_settings',
        'alert_reads',
        'coach_levels',
        'commitments',
        'display_settings',
        'fee_refunds',
        'financial_reviews',
        'purchase_intents',
        'purchase_versions',
        'reflection_delays',
      };
      for (final t in [...added, 'category_essentials']) {
        expect(before.keys, isNot(contains(t)));
      }
      final out = await backupOf(db);
      await db.close();

      Future<void> expectMigrated(AppDatabase migrated) async {
        final v = await migrated
            .customSelect('PRAGMA user_version')
            .getSingle();
        expect(v.data.values.first, AppDatabase.latestVersion);
        final after = await contents(migrated);
        for (final t in added) {
          expect(after.remove(t), isEmpty, reason: t);
        }
        expect(after.remove('category_essentials'), isNotNull);
        // Données de référence : lignes anciennes conservées, ajouts v12 et v18.
        final old = {...before};
        for (final (t, count) in [
          ('account_functions', 2),
          ('transaction_kinds', 7),
        ]) {
          final rows = after.remove(t)!;
          final previous = old.remove(t)!;
          expect(rows, containsAll(previous), reason: t);
          expect(rows, hasLength(previous.length + count), reason: t);
        }
        expect(after, old);
      }

      // Mise à jour interrompue : la base chiffrée reste intacte.
      final interrupted = AppDatabase(
        NativeDatabase(
          main,
          setup: EncryptedDatabase.keyedSetup(deviceKey.hex),
        ),
        onMigrationStep: (v) {
          if (v == old + 1) throw StateError('interruption simulée');
        },
      );
      await expectLater(
        interrupted.customSelect('SELECT 1').get(),
        throwsA(predicate((e) => '$e'.contains('interruption simulée'))),
      );
      await interrupted.close();

      // Puis mise à jour normale de la même base.
      final updated = await EncryptedDatabase.openVerified(
        main,
        deviceKey,
        background: false,
      );
      addTearDown(updated.close);
      await expectMigrated(updated);

      final staging = File('${dir.path}/restore.staging');
      final info = await BackupArchive.stage(
        backup: out,
        key: recovery,
        deviceKey: deviceKey,
        staging: staging,
        environment: env,
      );
      expect(info.schemaVersion, old);
      final restored = await EncryptedDatabase.openVerified(
        staging,
        deviceKey,
        background: false,
      );
      addTearDown(restored.close);
      await expectMigrated(restored);
    });
  }

  // Lignes de [before] toutes présentes et inchangées ; seules les données
  // de référence peuvent en compter davantage.
  Future<void> expectKept(
    AppDatabase migrated,
    Map<String, Object?> before,
  ) async {
    final after = await contents(migrated);
    for (final MapEntry(:key, :value) in before.entries) {
      expect(
        after[key],
        const {'account_functions', 'transaction_kinds'}.contains(key)
            ? containsAll(value! as Iterable<Object?>)
            : value,
        reason: key,
      );
    }
  }

  for (var old = 9; old < AppDatabase.latestVersion; old++) {
    test('sauvegarde v$old : restaurée en version courante, chaque ligne '
        'conservée', () async {
      final db = await populated();
      await downgradeSchema(db, old);
      final before = await contents(db);
      final out = await backupOf(db);
      await db.close();
      final staging = File('${dir.path}/restore.staging');
      final info = await BackupArchive.stage(
        backup: out,
        key: recovery,
        deviceKey: deviceKey,
        staging: staging,
        environment: env,
      );
      expect(info.schemaVersion, old);
      final restored = await EncryptedDatabase.openVerified(
        staging,
        deviceKey,
        background: false,
      );
      addTearDown(restored.close);
      await expectKept(restored, before);
    });
  }

  test('v7 → version courante interrompue à chaque étape : base à l\'étape '
      'précédente, complète, puis reprise sans perte', () async {
    final db = await populated();
    final balance = await balances(db);
    await downgradeSchema(db, 7);
    final before = await contents(db);
    await db.close();
    for (var step = 8; step <= AppDatabase.latestVersion; step++) {
      final interrupted = AppDatabase(
        NativeDatabase(
          main,
          setup: EncryptedDatabase.keyedSetup(deviceKey.hex),
        ),
        onMigrationStep: (v) {
          if (v == step) throw StateError('interruption simulée');
        },
      );
      await expectLater(
        interrupted.customSelect('SELECT 1').get(),
        throwsA(predicate((e) => '$e'.contains('interruption simulée'))),
      );
      await interrupted.close();
      final raw = AppDatabase(
        NativeDatabase(
          main,
          setup: EncryptedDatabase.keyedSetup(deviceKey.hex),
          enableMigrations: false,
        ),
      );
      final v = await raw.customSelect('PRAGMA user_version').getSingle();
      expect(v.data.values.first, step - 1);
      await expectKept(raw, before);
      await raw.close();
    }
    final resumed = await EncryptedDatabase.openVerified(
      main,
      deviceKey,
      background: false,
    );
    addTearDown(resumed.close);
    await expectKept(resumed, before);
    expect(await balances(resumed), balance);
  });

  test(
    'installation : l\'ancienne base est conservée, jamais supprimée',
    () async {
      final db = await populated();
      final out = await backupOf(db);
      await db.close();
      final previous = main.readAsBytesSync();
      final staging = File('${dir.path}/restore.staging');
      await BackupArchive.stage(
        backup: out,
        key: recovery,
        deviceKey: deviceKey,
        staging: staging,
        environment: env,
      );
      final kept = await BackupArchive.install(
        staging: staging,
        main: main,
        now: DateTime.utc(2026, 12, 7),
      );
      expect(kept, isNotNull);
      expect(kept!.readAsBytesSync(), previous);
      expect(kept.path, endsWith('.before-restore-1796601600000'));
      expect(staging.existsSync(), isFalse);
      expect(main.existsSync(), isTrue);
    },
  );
}
