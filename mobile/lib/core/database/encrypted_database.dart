import 'dart:io';

import 'package:drift/native.dart';

import 'package:financial_assistant/core/config/app_environment.dart';
import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/security/database_key.dart';
import 'package:financial_assistant/core/security/key_vault.dart';

/// Refus d'ouverture : aucune base n'est ouverte, aucune n'est créée en
/// clair à la place (ADR-081).
final class DatabaseGateException implements Exception {
  const DatabaseGateException(this.code);

  /// `KEY_MISSING` : une base existe mais aucune clé n'est disponible
  /// (Keystore effacé, réinstallation) ; seule une restauration aidera.
  /// `KEY_UNREADABLE` : le coffre ne peut pas lire la clé.
  /// `DATABASE_UNREADABLE` : mauvaise clé, fichier altéré ou corrompu.
  /// `PLAIN_DATABASE_REFUSED` : base en clair là où le chiffrement est exigé.
  /// `ENCRYPTED_DATABASE_UNEXPECTED` : base chiffrée, configuration en clair.
  /// `ENCRYPTION_NOT_APPLIED` : le fichier créé n'est pas chiffré.
  /// `CONVERSION_FAILED` : conversion dev en clair → chiffrée échouée.
  final String code;

  @override
  String toString() => 'DatabaseGateException($code)';
}

/// Fichiers SQLite chiffrés par SQLite3 Multiple Ciphers (ChaCha20-Poly1305).
abstract final class EncryptedDatabase {
  static const _plainHeader = 'SQLite format 3\u0000';

  /// Pages déchiffrées gardées en mémoire : 32 Mo (défaut SQLite : 2 Mo).
  /// Au-delà du cache, chaque lecture déchiffre de nouveau la page : une
  /// base de trois ans devenait plusieurs fois plus lente (ADR-102). Le
  /// cache disparaît avec la connexion, au verrouillage.
  static const _cacheSize = 'PRAGMA cache_size = -32768';

  /// L'en-tête est-il celui d'une base SQLite en clair ?
  static bool isPlain(File file) {
    if (!file.existsSync() || file.lengthSync() < 16) return false;
    final raf = file.openSync();
    try {
      return String.fromCharCodes(raf.readSync(16)) == _plainHeader;
    } finally {
      raf.closeSync();
    }
  }

  /// Réglages appliqués à chaque connexion chiffrée, **avant toute lecture
  /// du fichier** (une instruction exécutée avant la clé lirait l'en-tête
  /// chiffré et échouerait) :
  /// 1. algorithme imposé : ChaCha20-Poly1305 (authentification des pages) ;
  /// 2. clé de 256 bits passée en hexadécimal ;
  /// 3. le moteur doit être sqlite3mc : un SQLite ordinaire aurait ignoré
  ///    `PRAGMA hexkey` et écrirait en clair ; `sqlite3mc_version()` échoue
  ///    alors et l'ouverture est refusée avant toute écriture ;
  /// 4. fichiers temporaires en mémoire seulement ;
  /// 5. lecture immédiate : une mauvaise clé échoue ici.
  static DatabaseSetup keyedSetup(String hexKey) => (db) {
    db.execute("PRAGMA cipher = 'chacha20'");
    db.execute("PRAGMA hexkey = '$hexKey'");
    db.execute('SELECT sqlite3mc_version()');
    db.execute('PRAGMA temp_store = MEMORY');
    db.execute(_cacheSize);
    db.execute('SELECT count(*) FROM sqlite_master');
  };

  static DatabaseSetup get _plainSetup => (db) {
    db.execute('PRAGMA temp_store = MEMORY');
    db.execute(_cacheSize);
  };

  /// Connexion Drift sur [file] (isolat d'arrière-plan). [key] nul : en clair.
  static AppDatabase open(
    File file,
    DatabaseKey? key, {
    bool background = true,
  }) {
    final setup = key == null ? _plainSetup : keyedSetup(key.hex);
    return AppDatabase(
      background
          ? NativeDatabase.createInBackground(file, setup: setup)
          : NativeDatabase(file, setup: setup),
    );
  }

  /// Ouvre, applique les migrations et contrôle toutes les pages
  /// (`quick_check` : une page altérée fait échouer l'authentification
  /// Poly1305). En cas d'échec, la connexion est fermée.
  static Future<AppDatabase> openVerified(
    File file,
    DatabaseKey? key, {
    bool background = true,
  }) async {
    final db = open(file, key, background: background);
    try {
      final rows = await db.customSelect('PRAGMA quick_check').get();
      if (rows.length != 1 || rows.single.data.values.first != 'ok') {
        throw const DatabaseGateException('DATABASE_UNREADABLE');
      }
    } on Object {
      await db.close();
      throw const DatabaseGateException('DATABASE_UNREADABLE');
    }
    return db;
  }

  /// Chiffre une base de développement en clair (ADR-081, données
  /// fictives) : travail sur une copie, vérification, puis remplacement
  /// atomique. En cas d'échec, l'original est intact.
  static Future<void> encryptPlainCopy(File file, DatabaseKey key) async {
    for (final suffix in ['-journal', '-wal']) {
      if (File('${file.path}$suffix').existsSync()) {
        throw const DatabaseGateException('CONVERSION_FAILED');
      }
    }
    final tmp = File('${file.path}.encrypting');
    if (tmp.existsSync()) tmp.deleteSync();
    await file.copy(tmp.path);
    try {
      final hex = key.hex;
      final plain = AppDatabase(
        NativeDatabase(
          tmp,
          setup: (db) {
            db.execute("PRAGMA cipher = 'chacha20'");
            db.execute('SELECT sqlite3mc_version()');
            db.execute("PRAGMA hexrekey = '$hex'");
          },
        ),
      );
      // Drift n'exécute pas de migration avant `setup` : la clé est posée
      // sur la copie avant toute écriture applicative.
      await plain.customSelect('SELECT 1').get();
      await plain.close();
      if (isPlain(tmp)) throw const DatabaseGateException('CONVERSION_FAILED');
      final check = await openVerified(tmp, key, background: false);
      await check.close();
      await tmp.rename(file.path);
    } on Object {
      if (tmp.existsSync()) tmp.deleteSync();
      throw const DatabaseGateException('CONVERSION_FAILED');
    }
  }
}

/// Décide comment ouvrir la base d'un environnement (ADR-081) :
/// - production : toujours chiffrée ; jamais de création par-dessus une base
///   existante sans clé ; jamais de base en clair ;
/// - développement : chiffrée par défaut (base en clair des lots précédents
///   convertie une fois) ou en clair si `DEV_DB_ENCRYPTED=false` ;
/// - test : base en mémoire.
final class DatabaseGate {
  DatabaseGate({
    required this.environment,
    required this.vault,
    required this.file,
    bool? encrypted,
  }) : encrypted = encrypted ?? environment.databaseEncrypted {
    if (environment == AppEnvironment.prod && !this.encrypted) {
      throw StateError('PROD_MUST_BE_ENCRYPTED');
    }
  }

  final AppEnvironment environment;
  final KeyVault vault;
  final File file;
  final bool encrypted;

  Future<AppDatabase> unlock() async {
    final exists = file.existsSync();
    final plain = EncryptedDatabase.isPlain(file);
    if (!encrypted) {
      if (exists && !plain) {
        throw const DatabaseGateException('ENCRYPTED_DATABASE_UNEXPECTED');
      }
      return EncryptedDatabase.openVerified(file, null);
    }
    if (plain && environment != AppEnvironment.dev) {
      throw const DatabaseGateException('PLAIN_DATABASE_REFUSED');
    }
    DatabaseKey? key;
    try {
      key = await vault.readDatabaseKey();
    } on KeyVaultException {
      throw const DatabaseGateException('KEY_UNREADABLE');
    }
    if (key == null) {
      if (exists && !plain) throw const DatabaseGateException('KEY_MISSING');
      key = DatabaseKey.generate();
      try {
        await vault.storeDatabaseKey(key);
      } on KeyVaultException {
        throw const DatabaseGateException('KEY_UNREADABLE');
      }
    }
    try {
      if (plain) await EncryptedDatabase.encryptPlainCopy(file, key);
      final db = await EncryptedDatabase.openVerified(file, key);
      if (EncryptedDatabase.isPlain(file)) {
        await db.close();
        throw const DatabaseGateException('ENCRYPTION_NOT_APPLIED');
      }
      return db;
    } finally {
      key.wipe();
    }
  }
}
