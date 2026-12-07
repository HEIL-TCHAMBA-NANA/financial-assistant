import 'dart:io';

import 'package:drift/native.dart';

import 'package:financial_assistant/core/config/app_environment.dart';
import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/database/encrypted_database.dart';
import 'package:financial_assistant/core/security/database_key.dart';
import 'package:financial_assistant/core/security/recovery_key.dart';

/// Échec de sauvegarde ou de restauration (V0.2 lot 3, ADR-085). Dans tous
/// les cas, la base courante n'est pas modifiée.
final class BackupException implements Exception {
  const BackupException(this.code);

  /// - `NO_CONFIRMED_RECOVERY_KEY` : clé de récupération absente ou non
  ///   confirmée ; aucune sauvegarde n'est produite.
  /// - `BACKUP_FAILED` : la copie n'a pas pu être écrite ou vérifiée.
  /// - `BACKUP_UNREADABLE` : mauvaise clé de récupération, ou fichier altéré
  ///   (l'authentification ChaCha20-Poly1305 ne distingue pas les deux).
  /// - `NOT_A_BACKUP` : fichier lisible mais qui n'est pas une sauvegarde.
  /// - `BACKUP_WRONG_ENVIRONMENT` : sauvegarde d'une autre variante
  ///   (développement ↔ production) : jamais mélangées.
  /// - `BACKUP_TOO_NEW` : schéma plus récent que l'application.
  /// - `BACKUP_CORRUPTED` : contrôle d'intégrité ou de cohérence échoué.
  /// - `RESTORE_FAILED` : la base restaurée n'a pas pu être installée.
  /// - `KEY_UNREADABLE` : le coffre de l'appareil est illisible ; il n'est
  ///   jamais écrasé.
  final String code;

  @override
  String toString() => 'BackupException($code)';
}

/// Résumé d'une sauvegarde vérifiée.
final class BackupInfo {
  const BackupInfo({
    required this.schemaVersion,
    required this.sizeBytes,
    required this.wallets,
    required this.transactions,
  });

  /// Version du schéma au moment de la sauvegarde (avant migration).
  final int schemaVersion;
  final int sizeBytes;
  final int wallets;
  final int transactions;
}

/// Sauvegarde portable (ADR-085, étude US-142) :
/// - copie complète et cohérente par `VACUUM INTO` (une seule transaction de
///   lecture : jamais de données partielles, AC-117-01) ;
/// - copie re-chiffrée avec la **clé de récupération** (`PRAGMA rekey` de
///   sqlite3mc, ChaCha20-Poly1305 : chiffrement authentifié, AC-118-01) ;
///   la clé de l'appareil n'est ni lue ni exportée ;
/// - marquée par variante (`application_id`) ;
/// - vérifiée en la rouvrant avec la seule clé de récupération.
abstract final class BackupArchive {
  /// `application_id` d'une sauvegarde, par variante (« FAD1 », « FAP1 »,
  /// « FAT1 »). Une base de travail garde 0.
  static int applicationId(AppEnvironment env) => switch (env) {
    AppEnvironment.dev => 0x46414431,
    AppEnvironment.prod => 0x46415031,
    AppEnvironment.test => 0x46415431,
  };

  static String _quote(String path) => "'${path.replaceAll("'", "''")}'";

  /// Écrit dans [out] une sauvegarde de [db] chiffrée par [key], puis la
  /// vérifie. [out] est remplacé s'il existe ; en cas d'échec, il est
  /// supprimé (fichier temporaire de l'application, jamais la base).
  static Future<BackupInfo> create({
    required AppDatabase db,
    required File out,
    required RecoveryKey key,
    required AppEnvironment environment,
  }) async {
    if (out.existsSync()) out.deleteSync();
    try {
      // Copie chiffrée avec la clé de la base, puis rattachée à la même
      // connexion (qui lui applique cette clé) pour changer sa clé.
      await db.customStatement('VACUUM INTO ${_quote(out.path)}');
      await db.customStatement(
        'ATTACH DATABASE ${_quote(out.path)} AS backup_copy',
      );
      try {
        await db.customStatement(
          'PRAGMA backup_copy.application_id = '
          '${applicationId(environment)}',
        );
        await db.customStatement("PRAGMA backup_copy.hexrekey = '${key.hex}'");
      } finally {
        await db.customStatement('DETACH DATABASE backup_copy');
      }
      if (EncryptedDatabase.isPlain(out)) {
        throw const BackupException('BACKUP_FAILED');
      }
      return await verify(file: out, key: key, environment: environment);
    } on Object {
      if (out.existsSync()) out.deleteSync();
      throw const BackupException('BACKUP_FAILED');
    }
  }

  /// Vérifie [file] sans le modifier : le travail se fait sur une copie
  /// temporaire, supprimée ensuite.
  static Future<BackupInfo> verify({
    required File file,
    required RecoveryKey key,
    required AppEnvironment environment,
  }) async {
    final work = File('${file.path}.verify');
    if (work.existsSync()) work.deleteSync();
    await file.copy(work.path);
    try {
      final (info, db) = await _openChecked(work, key, environment);
      await db.close();
      return info;
    } finally {
      if (work.existsSync()) work.deleteSync();
    }
  }

  /// Prépare la restauration : copie de [backup] dans [staging], ouverture
  /// avec [key], contrôles, migration éventuelle, puis re-chiffrement avec
  /// la clé de l'appareil [deviceKey] et vérification finale. La base
  /// courante n'est pas touchée ; [staging] est supprimé en cas d'échec.
  static Future<BackupInfo> stage({
    required File backup,
    required RecoveryKey key,
    required DatabaseKey deviceKey,
    required File staging,
    required AppEnvironment environment,
  }) async {
    if (staging.existsSync()) staging.deleteSync();
    await backup.copy(staging.path);
    try {
      final (info, db) = await _openChecked(staging, key, environment);
      try {
        await db.customStatement('PRAGMA application_id = 0');
        await db.customStatement("PRAGMA hexrekey = '${deviceKey.hex}'");
      } finally {
        await db.close();
      }
      final check = await EncryptedDatabase.openVerified(
        staging,
        deviceKey,
        background: false,
      );
      await check.close();
      return info;
    } on BackupException {
      if (staging.existsSync()) staging.deleteSync();
      rethrow;
    } on Object {
      if (staging.existsSync()) staging.deleteSync();
      throw const BackupException('RESTORE_FAILED');
    }
  }

  /// Installe [staging] à la place de [main]. L'ancienne base n'est jamais
  /// supprimée : elle est renommée en `<main>.before-restore-<instant>` et
  /// conservée (suppression définitive = décision du propriétaire).
  /// Renvoie le fichier conservé, s'il y en avait un.
  static Future<File?> install({
    required File staging,
    required File main,
    required DateTime now,
  }) async {
    for (final suffix in ['-journal', '-wal', '-shm']) {
      if (File('${main.path}$suffix').existsSync()) {
        throw const BackupException('RESTORE_FAILED');
      }
    }
    File? kept;
    if (main.existsSync()) {
      kept = File('${main.path}.before-restore-${now.millisecondsSinceEpoch}');
      await main.rename(kept.path);
    }
    try {
      await staging.rename(main.path);
    } on Object {
      if (kept != null && !main.existsSync()) await kept.rename(main.path);
      throw const BackupException('RESTORE_FAILED');
    }
    return kept;
  }

  /// Ouvre [file] (copie de travail) avec la clé de récupération et le
  /// contrôle. La connexion renvoyée est ouverte et migrée.
  static Future<(BackupInfo, AppDatabase)> _openChecked(
    File file,
    RecoveryKey key,
    AppEnvironment environment,
  ) async {
    int? appId;
    int? version;
    final db = AppDatabase(
      NativeDatabase(
        file,
        setup: (raw) {
          EncryptedDatabase.keyedSetup(key.hex)(raw);
          appId =
              raw.select('PRAGMA application_id').single.values.first as int;
          version =
              raw.select('PRAGMA user_version').single.values.first as int;
          if (appId != applicationId(environment)) {
            throw BackupException(
              const {0x46414431, 0x46415031, 0x46415431}.contains(appId)
                  ? 'BACKUP_WRONG_ENVIRONMENT'
                  : 'NOT_A_BACKUP',
            );
          }
          if (version! > AppDatabase.latestVersion) {
            throw const BackupException('BACKUP_TOO_NEW');
          }
          final check = raw.select('PRAGMA integrity_check');
          if (check.length != 1 || check.single.values.first != 'ok') {
            throw const BackupException('BACKUP_CORRUPTED');
          }
        },
      ),
    );
    try {
      // Première requête : clé, contrôles ci-dessus, puis migration.
      await db.customSelect('SELECT 1').get();
      await _checkConsistency(db);
      final info = BackupInfo(
        schemaVersion: version!,
        sizeBytes: file.lengthSync(),
        wallets: await _count(db, 'wallets'),
        transactions: await _count(db, 'transactions'),
      );
      return (info, db);
    } on Object catch (e) {
      await db.close();
      throw _map(e, opened: appId != null);
    }
  }

  static BackupException _map(Object e, {required bool opened}) {
    if (e is BackupException) return e;
    // Une exception levée dans `setup` est enveloppée par Drift.
    final text = '$e';
    for (final code in const [
      'BACKUP_WRONG_ENVIRONMENT',
      'NOT_A_BACKUP',
      'BACKUP_TOO_NEW',
      'BACKUP_CORRUPTED',
    ]) {
      if (text.contains(code)) return BackupException(code);
    }
    return BackupException(opened ? 'BACKUP_CORRUPTED' : 'BACKUP_UNREADABLE');
  }

  static Future<int> _count(AppDatabase db, String table) async =>
      (await db.customSelect('SELECT count(*) AS n FROM $table').getSingle())
          .read<int>('n');

  /// Cohérence comptable et budgétaire (AC-121-01) :
  /// - clés étrangères respectées ;
  /// - chaque écriture équilibrée (débits = crédits) ;
  /// - pour chaque portefeuille, somme des positions d'enveloppes = solde.
  static Future<void> _checkConsistency(AppDatabase db) async {
    Future<bool> empty(String sql) async =>
        (await db.customSelect(sql).get()).isEmpty;
    final ok =
        await empty('PRAGMA foreign_key_check') &&
        await empty(
          'SELECT entry_id FROM postings GROUP BY entry_id '
          "HAVING sum(CASE side WHEN 'DEBIT' THEN amount_minor "
          'ELSE -amount_minor END) <> 0',
        ) &&
        await empty(
          'SELECT w.id FROM wallets w '
          'WHERE coalesce((SELECT sum(l.amount_minor) FROM budget_lines l '
          '  WHERE l.wallet_id = w.id), 0) <> '
          "coalesce((SELECT sum(CASE p.side WHEN 'DEBIT' THEN p.amount_minor "
          '  ELSE -p.amount_minor END) FROM postings p '
          '  JOIN journal_entries e ON e.id = p.entry_id '
          '  JOIN transactions t ON t.id = e.transaction_id '
          "  WHERE p.account_id = w.account_id "
          "  AND t.status IN ('POSTED', 'REVERSED')), 0)",
        );
    if (!ok) throw const BackupException('BACKUP_CORRUPTED');
  }
}
