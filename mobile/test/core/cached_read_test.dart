import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/database/app_database.dart';

/// Lectures réutilisées (ADR-102) : jamais une valeur périmée.
void main() {
  late AppDatabase db;
  late int loads;

  Future<List<int>> users(AppDatabase on) => on.cachedRead('users', () async {
    loads++;
    final r = await on.customSelect('SELECT count(*) AS n FROM users').get();
    return [r.single.read<int>('n')];
  });

  var seq = 0;
  Future<void> addUser(AppDatabase on) => on.customStatement(
    "INSERT INTO users (id, created_at) VALUES "
    "('00000000-0000-4000-8000-${(seq++).toString().padLeft(12, '0')}', 1)",
  );

  setUp(() {
    loads = 0;
    db = AppDatabase.inMemory();
  });
  tearDown(() => db.close());

  test('sans écriture : une seule lecture, résultat non modifiable', () async {
    expect(await users(db), [0]);
    final again = await users(db);
    expect(again, [0]);
    expect(loads, 1);
    expect(() => again.add(1), throwsUnsupportedError);
  });

  test('toute écriture est vue', () async {
    await users(db);
    await addUser(db);
    expect(await users(db), [1]);
    await db.transaction(() => addUser(db));
    expect(await users(db), [2]);
  });

  test('transaction annulée : ses écritures ne restent pas lues', () async {
    await users(db);
    await expectLater(
      db.transaction(() async {
        await addUser(db);
        expect(await users(db), [1]);
        throw StateError('annulation');
      }),
      throwsStateError,
    );
    expect(await users(db), [0]);
  });

  test('transaction imbriquée annulée, transaction externe validée', () async {
    await db.transaction(() async {
      await addUser(db);
      await expectLater(
        db.transaction(() async {
          await addUser(db);
          expect(await users(db), [2]);
          throw StateError('annulation');
        }, requireNew: true),
        throwsStateError,
      );
      expect(await users(db), [1]);
    });
    expect(await users(db), [1]);
  });

  test('écriture pendant la lecture : résultat non gardé', () async {
    await db.cachedRead('lent', () async {
      loads++;
      await addUser(db);
      return [0];
    });
    await db.cachedRead('lent', () async {
      loads++;
      return [1];
    });
    expect(loads, 2);
  });

  test('écriture d\'une autre connexion au même fichier', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    addTearDown(
      () => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false,
    );
    final dir = Directory.systemTemp.createTempSync('fa_cache');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/a.sqlite');
    final a = AppDatabase(NativeDatabase(file));
    addTearDown(a.close);
    expect(await users(a), [0]);
    final b = AppDatabase(NativeDatabase(file));
    addTearDown(b.close);
    await addUser(b);
    expect(await users(a), [1]);
  });
}
