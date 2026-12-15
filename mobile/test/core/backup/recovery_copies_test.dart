import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'package:financial_assistant/core/backup/recovery_copies.dart';
import 'package:financial_assistant/core/config/app_environment.dart';
import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/database/encrypted_database.dart';
import 'package:financial_assistant/core/security/database_key.dart';

import '../../support/memory_key_vault.dart';

/// Copies de récupération (MNT-004, politique P-1, ADR-088). Bases fictives.
void main() {
  late Directory dir;
  late File main;
  late MemoryKeyVault vault;
  late DatabaseKey key;
  late RecoveryCopyStore store;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('fa_copies_');
    main = File('${dir.path}/financial_assistant_prod.sqlite');
    key = DatabaseKey.generate();
    vault = MemoryKeyVault()..stored = key;
    store = RecoveryCopyStore(
      () async => DatabaseGate(
        environment: AppEnvironment.prod,
        vault: vault,
        file: main,
      ),
    );
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Future<void> base(File file, {DatabaseKey? with_}) async {
    final db = await EncryptedDatabase.openVerified(
      file,
      with_ ?? key,
      background: false,
    );
    await db.close();
  }

  File copy(int instant) => File('${main.path}.before-restore-$instant');

  Matcher refused(String code) =>
      throwsA(isA<RecoveryCopyException>().having((e) => e.code, 'code', code));

  test('aucune copie : liste vide, même si le coffre est illisible', () async {
    vault.unreadable = true;
    expect(await store.list(), isEmpty);
  });

  test('liste triée, taille, schéma ; seule la plus récente est protégée ; '
      'lecture sans aucune modification', () async {
    await base(main);
    for (final i in [1000, 3000, 2000]) {
      await base(copy(i));
    }
    // Copie d'une ancienne version : elle ne doit pas être migrée.
    final raw = sqlite3.open(copy(1000).path);
    EncryptedDatabase.keyedSetup(key.hex)(raw);
    raw
      ..execute('PRAGMA user_version = 7')
      ..close();
    final before = {
      for (final f in dir.listSync().cast<File>()) f.path: f.readAsBytesSync(),
    };

    final list = await store.list();
    expect(list.map((c) => c.instant), [3000, 2000, 1000]);
    expect(list.map((c) => c.protected), [true, false, false]);
    expect(list.map((c) => c.schemaVersion), [
      AppDatabase.latestVersion,
      AppDatabase.latestVersion,
      7,
    ]);
    expect(list.last.sizeBytes, copy(1000).lengthSync());

    expect(dir.listSync(), hasLength(before.length));
    for (final f in dir.listSync().cast<File>()) {
      expect(f.readAsBytesSync(), before[f.path], reason: f.path);
    }
  });

  test('suppression unitaire : seule la copie visée disparaît', () async {
    await base(main);
    for (final i in [1000, 2000, 3000]) {
      await base(copy(i));
    }
    await store.delete(1000);
    expect(copy(1000).existsSync(), isFalse);
    expect(copy(2000).existsSync(), isTrue);
    expect(copy(3000).existsSync(), isTrue);
    expect(main.existsSync(), isTrue);
    await expectLater(store.delete(1000), refused('COPY_NOT_FOUND'));
    await store.delete(2000);
    await expectLater(store.delete(3000), refused('COPY_PROTECTED'));
    expect(copy(3000).existsSync(), isTrue);
  });

  test('plus récente illisible : la plus récente lisible est aussi '
      'protégée ; une copie endommagée est signalée', () async {
    await base(copy(1000));
    await base(copy(2000));
    await base(copy(3000));
    await base(copy(4000), with_: DatabaseKey.generate());
    final bytes = copy(3000).readAsBytesSync();
    bytes[bytes.length - 100] ^= 0xff;
    copy(3000).writeAsBytesSync(bytes);

    final list = await store.list();
    expect(list.map((c) => c.readable), [false, false, true, true]);
    expect(list.map((c) => c.protected), [true, false, true, false]);
    await expectLater(store.delete(4000), refused('COPY_PROTECTED'));
    await expectLater(store.delete(2000), refused('COPY_PROTECTED'));
    await store.delete(3000);
    expect(copy(3000).existsSync(), isFalse);
  });

  test('coffre illisible ou clé absente : aucune suppression', () async {
    await base(copy(1000));
    await base(copy(2000));
    vault.unreadable = true;
    await expectLater(store.list(), refused('KEY_UNREADABLE'));
    await expectLater(store.delete(1000), refused('KEY_UNREADABLE'));
    vault
      ..unreadable = false
      ..stored = null;
    await expectLater(store.delete(1000), refused('KEY_UNREADABLE'));
    expect(copy(1000).existsSync(), isTrue);
  });

  test('autres fichiers, dossiers et liens : jamais listés', () async {
    await base(main);
    await base(copy(2000));
    for (final name in [
      '${main.path}.before-restore-',
      '${main.path}.before-restore-12a',
      '${main.path}.before-restore-12-journal',
      '${main.path}.restoring',
      '${dir.path}/autre.sqlite.before-restore-1000',
    ]) {
      File(name).writeAsStringSync('x');
    }
    Directory('${main.path}.before-restore-1500').createSync();
    Link('${main.path}.before-restore-1600').createSync(main.path);
    expect((await store.list()).map((c) => c.instant), [2000]);
    await expectLater(store.delete(1600), refused('COPY_NOT_FOUND'));
    expect(main.existsSync(), isTrue);
  });
}
