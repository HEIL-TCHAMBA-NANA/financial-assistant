import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/backup/backup_archive.dart';
import 'package:financial_assistant/core/backup/backup_reminder.dart';
import 'package:financial_assistant/core/backup/backup_service.dart';
import 'package:financial_assistant/core/backup/document_store.dart';
import 'package:financial_assistant/core/backup/restore.dart';
import 'package:financial_assistant/core/config/app_environment.dart';
import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/database/encrypted_database.dart';
import 'package:financial_assistant/core/security/database_key.dart';
import 'package:financial_assistant/core/security/recovery_key.dart';
import 'package:financial_assistant/core/security/security_store.dart';

import '../../support/fake_document_store.dart';
import '../../support/memory_key_vault.dart';

/// Restauration au niveau du portier et création par le service
/// (V0.2 lot 3, ADR-085). Données fictives.
void main() {
  const env = AppEnvironment.prod;
  late Directory dir;
  late File main;
  late File external;
  late MemoryKeyVault vault;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('fa_restore_');
    main = File('${dir.path}/financial_assistant_prod.sqlite');
    external = File('${dir.path}/carte_sd.fabackup');
    vault = MemoryKeyVault();
  });
  tearDown(() => dir.deleteSync(recursive: true));

  DatabaseGate gate() =>
      DatabaseGate(environment: env, vault: vault, file: main);

  Future<int> users(AppDatabase db) async =>
      (await db.customSelect('SELECT count(*) AS n FROM users').getSingle())
          .read<int>('n');

  /// Base ouverte par le portier, avec une clé de récupération [confirmed].
  Future<(AppDatabase, RecoveryKey)> session({bool confirmed = true}) async {
    final db = await gate().unlock();
    await db.customStatement(
      "INSERT INTO users VALUES ('11111111-1111-4111-8111-111111111111', 0)",
    );
    final store = SecurityStore(db);
    final k = await store.ensureRecoveryKey();
    if (confirmed) await store.confirmRecoveryKey(k.id);
    return (db, k.key);
  }

  BackupService service(AppDatabase db, DocumentStore docs) => BackupService(
    db: db,
    environment: env,
    documents: docs,
    workDir: () async => Directory('${dir.path}/cache')..createSync(),
    clock: () => DateTime(2026, 12, 7, 9, 5),
  );

  test('création : clé non confirmée refusée ; annulation sans fichier ; '
      'succès vérifié, fichier temporaire supprimé', () async {
    final (db, _) = await session(confirmed: false);
    final docs = FakeDocumentStore(external);
    await expectLater(
      service(db, docs).create(),
      throwsA(
        isA<BackupException>().having(
          (e) => e.code,
          'code',
          'NO_CONFIRMED_RECOVERY_KEY',
        ),
      ),
    );
    final store = SecurityStore(db);
    await store.confirmRecoveryKey((await store.activeRecoveryKey())!.id);

    docs.cancel = true;
    expect(await service(db, docs).create(), isNull);
    expect(external.existsSync(), isFalse);
    expect(await lastBackupAt(db), isNull, reason: 'annulée : non tracée');

    docs.cancel = false;
    final info = await service(db, docs).create();
    expect(info, isNotNull);
    expect(docs.saved, ['financial-assistant-prod-20261207-0905.fabackup']);
    expect(external.existsSync(), isTrue);
    expect(Directory('${dir.path}/cache').listSync(), isEmpty);
    expect(
      await lastBackupAt(db),
      DateTime(2026, 12, 7, 9, 5).toUtc(),
      reason: 'sauvegarde réussie tracée pour le rappel (MNT-005)',
    );
    await db.close();
  });

  test('Keystore effacé (KEY_MISSING) : restauration avec une nouvelle clé '
      'd\'appareil ; ancienne base conservée', () async {
    final (db, recovery) = await session();
    await service(db, FakeDocumentStore(external)).create();
    await db.close();
    vault.stored = null; // effacement du Keystore
    await expectLater(
      gate().unlock(),
      throwsA(
        isA<DatabaseGateException>().having((e) => e.code, 'c', 'KEY_MISSING'),
      ),
    );

    final info = await gate().restore(
      backup: external,
      key: recovery,
      clock: () => DateTime.utc(2026, 12, 7),
    );
    expect(info.schemaVersion, AppDatabase.latestVersion);
    expect(vault.stored, isNotNull, reason: 'nouvelle clé enregistrée');
    final restored = await gate().unlock();
    addTearDown(restored.close);
    expect(await users(restored), 1);
    expect(
      File('${main.path}.before-restore-1796601600000').existsSync(),
      isTrue,
      reason: 'base illisible mise de côté, jamais supprimée',
    );
  });

  test('mauvaise clé : base courante et coffre inchangés', () async {
    final (db, _) = await session();
    await service(db, FakeDocumentStore(external)).create();
    await db.close();
    final before = main.readAsBytesSync();
    final writes = vault.writes;
    await expectLater(
      gate().restore(
        backup: external,
        key: RecoveryKey(DatabaseKey.generate().bytes),
      ),
      throwsA(
        isA<BackupException>().having(
          (e) => e.code,
          'code',
          'BACKUP_UNREADABLE',
        ),
      ),
    );
    expect(main.readAsBytesSync(), before);
    expect(vault.writes, writes);
    expect(File('${main.path}.restoring').existsSync(), isFalse);
    final again = await gate().unlock();
    expect(await users(again), 1);
    await again.close();
  });

  test('coffre illisible : jamais écrasé, restauration refusée', () async {
    final (db, recovery) = await session();
    await service(db, FakeDocumentStore(external)).create();
    await db.close();
    vault.unreadable = true;
    final writes = vault.writes;
    await expectLater(
      gate().restore(backup: external, key: recovery),
      throwsA(
        isA<BackupException>().having((e) => e.code, 'c', 'KEY_UNREADABLE'),
      ),
    );
    expect(vault.writes, writes);
    expect(EncryptedDatabase.isPlain(main), isFalse);
  });
}
