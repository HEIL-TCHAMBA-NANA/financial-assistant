import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/config/app_environment.dart';
import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/database/encrypted_database.dart';
import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/core/security/database_key.dart';
import 'package:financial_assistant/features/accounting/infrastructure/sqlite_accounting_ledger.dart';
import 'package:financial_assistant/features/wallets/application/wallet_service.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';
import 'package:financial_assistant/features/wallets/infrastructure/sqlite_wallet_repository.dart';

import '../../support/memory_key_vault.dart';

/// Chiffrement réel de la base (ADR-081, REAL_DATA_READINESS S2, S3, F3),
/// sur le moteur SQLite3 Multiple Ciphers compilé pour l'hôte.
/// Données fictives uniquement.
const marker = 'MARQUEUR-FICTIF-7Q3Z';

WalletService _service(AppDatabase db) => WalletService(
  ledger: SqliteAccountingLedger(db),
  repository: SqliteWalletRepository(db),
  unitOfWork: DriftUnitOfWork(db),
);

Future<String> _seed(AppDatabase db) async {
  final s = _service(db);
  final owner = await s.bootstrap();
  await s.createWallet(
    ownerId: owner,
    idempotencyKey: 'enc-seed-0001',
    label: marker,
    type: WalletType.cash,
    occurredAt: DateTime.utc(2026, 11, 1),
    opening: Money(4200, Currency.xaf),
  );
  return owner;
}

bool _containsAscii(List<int> bytes, String text) {
  final needle = ascii.encode(text);
  outer:
  for (var i = 0; i + needle.length <= bytes.length; i++) {
    for (var j = 0; j < needle.length; j++) {
      if (bytes[i + j] != needle[j]) continue outer;
    }
    return true;
  }
  return false;
}

String _digest(File f) => sha256.convert(f.readAsBytesSync()).toString();

void main() {
  late Directory dir;
  late File file;
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('fa_enc_');
    file = File('${dir.path}/base.sqlite');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  test('le moteur est SQLite3 Multiple Ciphers, algorithme ChaCha20', () async {
    final db = EncryptedDatabase.open(file, DatabaseKey.generate());
    final row = await db
        .customSelect('SELECT sqlite3mc_version() AS v')
        .getSingle();
    expect(row.read<String>('v'), startsWith('SQLite3 Multiple Ciphers'));
    final cipher = await db.customSelect('PRAGMA cipher').getSingle();
    expect(cipher.data.values.single, 'chacha20');
    await db.close();
  });

  test('fichier illisible sans clé : en-tête et contenu chiffrés', () async {
    final key = DatabaseKey.generate();
    final db = await EncryptedDatabase.openVerified(file, key);
    await _seed(db);
    await db.close();
    final bytes = file.readAsBytesSync();
    expect(EncryptedDatabase.isPlain(file), isFalse);
    expect(_containsAscii(bytes, 'SQLite format 3'), isFalse);
    expect(_containsAscii(bytes, marker), isFalse, reason: 'libellé');
    expect(_containsAscii(bytes, 'CREATE TABLE'), isFalse, reason: 'schéma');
  });

  test('journal de transaction et WAL chiffrés ; aucun fichier temporaire', () async {
    final key = DatabaseKey.generate();
    var db = await EncryptedDatabase.openVerified(file, key, background: false);
    await _seed(db);
    // Transaction ouverte : le journal (-journal) existe sur le disque.
    try {
      await db.transaction(() async {
        await db.customStatement(
          "CREATE TABLE scratch (t TEXT); INSERT INTO scratch VALUES ('$marker')",
        );
        final names = dir
            .listSync()
            .map((e) => e.uri.pathSegments.last)
            .toSet();
        final journal = File('${file.path}-journal');
        expect(journal.existsSync(), isTrue, reason: 'journal présent');
        expect(_containsAscii(journal.readAsBytesSync(), marker), isFalse);
        expect(_containsAscii(journal.readAsBytesSync(), 'SQLite'), isFalse);
        expect(
          names.difference({'base.sqlite', 'base.sqlite-journal'}),
          isEmpty,
          reason: 'temp_store = MEMORY : aucun autre fichier',
        );
        throw StateError('rollback');
      });
    } on StateError {
      // Annulation voulue : le journal est restauré.
    }
    // Mode WAL : les pages du WAL sont chiffrées elles aussi.
    await db.customStatement('PRAGMA journal_mode = WAL');
    await db.customStatement(
      "CREATE TABLE scratch2 (t TEXT); INSERT INTO scratch2 VALUES ('$marker')",
    );
    final wal = File('${file.path}-wal');
    expect(wal.existsSync(), isTrue);
    expect(_containsAscii(wal.readAsBytesSync(), marker), isFalse);
    await db.customStatement('PRAGMA journal_mode = DELETE');
    await db.close();
    db = await EncryptedDatabase.openVerified(file, key);
    final n = await db
        .customSelect('SELECT count(*) AS n FROM scratch2')
        .getSingle();
    expect(n.read<int>('n'), 1);
    await db.close();
  });

  test('mauvaise clé : refus net, fichier inchangé', () async {
    final key = DatabaseKey.generate();
    final db = await EncryptedDatabase.openVerified(file, key);
    await _seed(db);
    await db.close();
    final before = _digest(file);
    await expectLater(
      EncryptedDatabase.openVerified(file, DatabaseKey.generate()),
      throwsA(
        isA<DatabaseGateException>().having(
          (e) => e.code,
          'code',
          'DATABASE_UNREADABLE',
        ),
      ),
    );
    expect(_digest(file), before);
  });

  test('base ouverte sans clé : refus (jamais de lecture en clair)', () async {
    final db = await EncryptedDatabase.openVerified(
      file,
      DatabaseKey.generate(),
    );
    await _seed(db);
    await db.close();
    await expectLater(
      EncryptedDatabase.openVerified(file, null),
      throwsA(isA<DatabaseGateException>()),
    );
  });

  test('altération d\'octets : erreur d\'authentification, aucune lecture '
      'silencieuse', () async {
    final key = DatabaseKey.generate();
    final db = await EncryptedDatabase.openVerified(file, key);
    await _seed(db);
    await db.close();
    final bytes = file.readAsBytesSync();
    expect(bytes.length, greaterThan(4096 * 3));
    // Un octet modifié au milieu de la troisième page.
    bytes[4096 * 2 + 1000] ^= 0x01;
    file.writeAsBytesSync(bytes);
    await expectLater(
      EncryptedDatabase.openVerified(file, key),
      throwsA(isA<DatabaseGateException>()),
    );
  });

  test('migrations v1 → dernière version sur une base chiffrée', () async {
    final key = DatabaseKey.generate();
    final db = await EncryptedDatabase.openVerified(file, key);
    final v = await db.customSelect('PRAGMA user_version').getSingle();
    expect(v.data.values.single, AppDatabase.latestVersion);
    await _seed(db);
    final ok = await db.customSelect('PRAGMA integrity_check').getSingle();
    expect(ok.data.values.single, 'ok');
    await db.close();
  });

  group('DatabaseGate', () {
    late MemoryKeyVault vault;
    setUp(() => vault = MemoryKeyVault());

    DatabaseGate gate(AppEnvironment env, {bool? encrypted}) => DatabaseGate(
      environment: env,
      vault: vault,
      file: file,
      encrypted: encrypted,
    );

    test(
      'production : clé créée, enregistrée, base chiffrée dès la création',
      () async {
        final db = await gate(AppEnvironment.prod).unlock();
        await _seed(db);
        await db.close();
        expect(vault.writes, 1);
        expect(vault.stored, isNotNull);
        expect(EncryptedDatabase.isPlain(file), isFalse);
        // Réouverture : même clé, données présentes.
        final again = await gate(AppEnvironment.prod).unlock();
        final n = await again
            .customSelect('SELECT count(*) AS n FROM wallets')
            .getSingle();
        expect(n.read<int>('n'), 1);
        await again.close();
        expect(vault.writes, 1, reason: 'aucune nouvelle clé');
      },
    );

    test('production : impossible de désactiver le chiffrement', () {
      expect(
        () => gate(AppEnvironment.prod, encrypted: false),
        throwsStateError,
      );
      expect(AppEnvironment.prod.databaseEncrypted, isTrue);
    });

    test(
      'production : base existante sans clé (Keystore effacé) → KEY_MISSING, '
      'aucune base recréée, fichier intact',
      () async {
        final db = await gate(AppEnvironment.prod).unlock();
        await _seed(db);
        await db.close();
        final before = _digest(file);
        vault.stored = null;
        await expectLater(
          gate(AppEnvironment.prod).unlock(),
          throwsA(
            isA<DatabaseGateException>().having(
              (e) => e.code,
              'code',
              'KEY_MISSING',
            ),
          ),
        );
        expect(_digest(file), before);
        expect(vault.stored, isNull, reason: 'aucune clé de remplacement');
      },
    );

    test(
      'production : coffre illisible → KEY_UNREADABLE, rien de créé',
      () async {
        vault.unreadable = true;
        await expectLater(
          gate(AppEnvironment.prod).unlock(),
          throwsA(
            isA<DatabaseGateException>().having(
              (e) => e.code,
              'code',
              'KEY_UNREADABLE',
            ),
          ),
        );
        expect(file.existsSync(), isFalse);
      },
    );

    test(
      'production : écriture de clé impossible → aucune base créée',
      () async {
        vault.failWrites = true;
        await expectLater(
          gate(AppEnvironment.prod).unlock(),
          throwsA(isA<DatabaseGateException>()),
        );
        expect(file.existsSync(), isFalse);
      },
    );

    test(
      'production : base en clair refusée, jamais convertie ni ouverte',
      () async {
        final plain = EncryptedDatabase.open(file, null);
        await _seed(plain);
        await plain.close();
        final before = _digest(file);
        await expectLater(
          gate(AppEnvironment.prod).unlock(),
          throwsA(
            isA<DatabaseGateException>().having(
              (e) => e.code,
              'code',
              'PLAIN_DATABASE_REFUSED',
            ),
          ),
        );
        expect(_digest(file), before);
        expect(vault.stored, isNull);
      },
    );

    test(
      'production : mauvaise clé dans le coffre → refus, fichier intact',
      () async {
        final db = await gate(AppEnvironment.prod).unlock();
        await _seed(db);
        await db.close();
        final before = _digest(file);
        vault.stored = DatabaseKey.generate();
        await expectLater(
          gate(AppEnvironment.prod).unlock(),
          throwsA(
            isA<DatabaseGateException>().having(
              (e) => e.code,
              'code',
              'DATABASE_UNREADABLE',
            ),
          ),
        );
        expect(_digest(file), before);
      },
    );

    test('développement : base en clair du lot 4 (v4) chiffrée une fois, '
        'données conservées, puis migrée en v5', () async {
      // Base v4 en clair : schéma complet, puis retrait des objets v5.
      final plain = AppDatabase(NativeDatabase(file));
      await _seed(plain);
      for (final name in AppDatabase.v5Entities.reversed) {
        final type = name.startsWith('trg_')
            ? 'TRIGGER'
            : name.startsWith('uq_')
            ? 'INDEX'
            : 'TABLE';
        await plain.customStatement('DROP $type $name');
      }
      await plain.customStatement('PRAGMA user_version = 4');
      await plain.close();
      expect(EncryptedDatabase.isPlain(file), isTrue);
      final db = await gate(AppEnvironment.dev, encrypted: true).unlock();
      final rows = await db.customSelect('SELECT label FROM wallets').get();
      expect(rows.single.read<String>('label'), marker);
      final v = await db.customSelect('PRAGMA user_version').getSingle();
      expect(v.data.values.single, AppDatabase.latestVersion);
      await db.customSelect('SELECT count(*) FROM recovery_keys').get();
      await db.close();
      expect(EncryptedDatabase.isPlain(file), isFalse);
      expect(_containsAscii(file.readAsBytesSync(), marker), isFalse);
      expect(File('${file.path}.encrypting').existsSync(), isFalse);
    });

    test('développement en clair (DEV_DB_ENCRYPTED=false) : coffre inutilisé ; '
        'base chiffrée refusée', () async {
      final db = await gate(AppEnvironment.dev, encrypted: false).unlock();
      await _seed(db);
      await db.close();
      expect(EncryptedDatabase.isPlain(file), isTrue);
      expect(vault.writes, 0);
      file.deleteSync();
      final enc = await gate(AppEnvironment.dev, encrypted: true).unlock();
      await enc.close();
      await expectLater(
        gate(AppEnvironment.dev, encrypted: false).unlock(),
        throwsA(
          isA<DatabaseGateException>().having(
            (e) => e.code,
            'code',
            'ENCRYPTED_DATABASE_UNEXPECTED',
          ),
        ),
      );
    });

    test(
      'conversion interrompue (journal présent) : original intact',
      () async {
        final plain = AppDatabase(NativeDatabase(file));
        await _seed(plain);
        await plain.close();
        File('${file.path}-journal').writeAsBytesSync(Uint8List(10));
        final before = _digest(file);
        await expectLater(
          gate(AppEnvironment.dev, encrypted: true).unlock(),
          throwsA(
            isA<DatabaseGateException>().having(
              (e) => e.code,
              'code',
              'CONVERSION_FAILED',
            ),
          ),
        );
        expect(_digest(file), before);
      },
    );
  });

  test('environnements : fichiers distincts ; variante inconnue refusée', () {
    expect(
      AppEnvironment.dev.databaseName,
      isNot(AppEnvironment.prod.databaseName),
    );
    expect(AppEnvironment.fromFlavor('prod'), AppEnvironment.prod);
    expect(AppEnvironment.fromFlavor('dev'), AppEnvironment.dev);
    expect(AppEnvironment.fromFlavor(null), AppEnvironment.dev);
    expect(() => AppEnvironment.fromFlavor('test'), throwsArgumentError);
    expect(AppEnvironment.prod.allowsUnauthenticatedFallback, isFalse);
  });

  test('la clé n\'apparaît jamais dans sa représentation textuelle', () {
    final k = DatabaseKey.generate();
    expect(k.toString(), isNot(contains(k.hex)));
    expect(k.toString(), contains('masquée'));
  });
}
