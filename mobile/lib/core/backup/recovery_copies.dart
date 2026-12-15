import 'dart:io';
import 'dart:isolate';

import 'package:sqlite3/sqlite3.dart';

import 'package:financial_assistant/core/database/encrypted_database.dart';
import 'package:financial_assistant/core/security/database_key.dart';
import 'package:financial_assistant/core/security/key_vault.dart';

/// Refus ou échec sur une copie de récupération. La base courante n'est
/// jamais concernée.
final class RecoveryCopyException implements Exception {
  const RecoveryCopyException(this.code);

  /// - `COPY_PROTECTED` : copie protégée (la plus récente, ou la plus
  ///   récente lisible) ; jamais supprimable depuis l'application.
  /// - `COPY_NOT_FOUND` : la copie n'existe plus.
  /// - `KEY_UNREADABLE` : clé de l'appareil indisponible ; l'état des copies
  ///   est inconnu, donc aucune suppression.
  /// - `DELETE_FAILED` : le système a refusé la suppression du fichier.
  final String code;

  @override
  String toString() => 'RecoveryCopyException($code)';
}

/// Ancienne base mise de côté par une restauration (ADR-085, ADR-088) :
/// chiffrée par la clé de ce téléphone, inutilisable ailleurs. À ne pas
/// confondre avec une sauvegarde portable (`.fabackup`).
final class RecoveryCopy {
  const RecoveryCopy({
    required this.instant,
    required this.sizeBytes,
    required this.schemaVersion,
    required this.protected,
  });

  /// Instant de la restauration (millisecondes UTC), repris du nom du
  /// fichier : il identifie la copie.
  final int instant;
  final int sizeBytes;

  /// `null` : illisible avec la clé de ce téléphone, ou endommagée.
  final int? schemaVersion;
  final bool protected;

  bool get readable => schemaVersion != null;
  DateTime get createdAt =>
      DateTime.fromMillisecondsSinceEpoch(instant, isUtc: true);
}

/// Consultation et suppression unitaire des copies de récupération
/// (MNT-004, politique P-1 validée, ADR-088). Aucune suppression n'est
/// automatique : [delete] n'est appelé que sur demande explicite.
final class RecoveryCopyStore {
  RecoveryCopyStore(this._gate);

  final Future<DatabaseGate> Function() _gate;

  /// Copies, de la plus récente à la plus ancienne. Chaque copie est
  /// ouverte en lecture seule : aucune migration, aucune écriture.
  Future<List<RecoveryCopy>> list() async {
    final gate = await _gate();
    final files = _files(gate.file);
    if (files.isEmpty) return const [];
    final DatabaseKey? key;
    try {
      key = await gate.vault.readDatabaseKey();
    } on KeyVaultException {
      throw const RecoveryCopyException('KEY_UNREADABLE');
    }
    if (key == null) throw const RecoveryCopyException('KEY_UNREADABLE');
    final instants = files.keys.toList()..sort((a, b) => b.compareTo(a));
    final paths = [for (final i in instants) files[i]!.path];
    final hex = key.hex;
    key.wipe();
    final versions = await _inspectAll(paths, hex);
    final newestReadable = versions.indexWhere((v) => v != null);
    return [
      for (final (i, instant) in instants.indexed)
        RecoveryCopy(
          instant: instant,
          sizeBytes: files[instant]!.lengthSync(),
          schemaVersion: versions[i],
          protected: i == 0 || i == newestReadable,
        ),
    ];
  }

  /// Supprime définitivement la copie [instant]. Les protections sont
  /// recalculées ici : l'état affiché à l'écran ne fait pas foi.
  Future<void> delete(int instant) async {
    final copy = (await list()).where((c) => c.instant == instant).firstOrNull;
    if (copy == null) throw const RecoveryCopyException('COPY_NOT_FOUND');
    if (copy.protected) throw const RecoveryCopyException('COPY_PROTECTED');
    final file = _files((await _gate()).file)[instant];
    if (file == null) throw const RecoveryCopyException('COPY_NOT_FOUND');
    try {
      await file.delete();
    } on FileSystemException {
      throw const RecoveryCopyException('DELETE_FAILED');
    }
  }

  /// Seuls les fichiers ordinaires nommés exactement
  /// `<base>.before-restore-<millisecondes>` sont retenus.
  static Map<int, File> _files(File main) {
    if (!main.parent.existsSync()) return const {};
    final prefix = '${main.uri.pathSegments.last}.before-restore-';
    final result = <int, File>{};
    for (final entity in main.parent.listSync(followLinks: false)) {
      if (entity is! File) continue;
      final name = entity.uri.pathSegments.last;
      if (!name.startsWith(prefix)) continue;
      final suffix = name.substring(prefix.length);
      if (!RegExp(r'^[1-9][0-9]{0,14}$').hasMatch(suffix)) continue;
      result[int.parse(suffix)] = entity;
    }
    return result;
  }

  static Future<List<int?>> _inspectAll(List<String> paths, String hex) =>
      Isolate.run(() => [for (final path in paths) _inspect(path, hex)]);

  /// Version du schéma, ou `null` si la copie est illisible ou endommagée
  /// (`quick_check` authentifie toutes les pages).
  static int? _inspect(String path, String hex) {
    Database? db;
    try {
      db = sqlite3.open(path, mode: OpenMode.readOnly);
      EncryptedDatabase.keyedSetup(hex)(db);
      final check = db.select('PRAGMA quick_check');
      if (check.length != 1 || check.single.values.first != 'ok') return null;
      return db.select('PRAGMA user_version').single.values.first as int;
    } on SqliteException {
      return null;
    } finally {
      db?.close();
    }
  }
}
