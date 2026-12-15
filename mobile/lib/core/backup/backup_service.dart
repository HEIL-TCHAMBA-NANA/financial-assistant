import 'dart:io';

import 'package:financial_assistant/core/backup/backup_archive.dart';
import 'package:financial_assistant/core/backup/backup_reminder.dart';
import 'package:financial_assistant/core/backup/document_store.dart';
import 'package:financial_assistant/core/config/app_environment.dart';
import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/security/security_store.dart';

/// Création d'une sauvegarde depuis une session déverrouillée (US-117,
/// US-118, US-121). La copie chiffrée transite par un fichier temporaire de
/// l'application, supprimé dans tous les cas.
final class BackupService {
  BackupService({
    required this.db,
    required this.environment,
    required this.documents,
    required this.workDir,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final AppDatabase db;
  final AppEnvironment environment;
  final DocumentStore documents;
  final Future<Directory> Function() workDir;
  final DateTime Function() _clock;

  /// Nom proposé : variante et date, sans aucune donnée personnelle.
  String suggestedName() {
    final t = _clock();
    String two(int v) => v.toString().padLeft(2, '0');
    return 'financial-assistant-${environment.name}-'
        '${t.year}${two(t.month)}${two(t.day)}-${two(t.hour)}${two(t.minute)}'
        '.fabackup';
  }

  /// `null` : enregistrement annulé par le propriétaire.
  Future<BackupInfo?> create() async {
    final active = await SecurityStore(db).activeRecoveryKey();
    if (active == null || !active.confirmed) {
      throw const BackupException('NO_CONFIRMED_RECOVERY_KEY');
    }
    final dir = await workDir();
    final out = File('${dir.path}/backup.fabackup');
    try {
      final info = await BackupArchive.create(
        db: db,
        out: out,
        key: active.key,
        environment: environment,
      );
      final saved = await documents.save(out, suggestedName());
      if (!saved) return null;
      // Le fichier est enregistré : la sauvegarde a réussi même si la
      // trace du rappel (MNT-005) échouait ; le rappel resterait affiché.
      try {
        await recordBackupEvent(db, _clock());
      } on Exception {
        // Sans conséquence sur la sauvegarde elle-même.
      }
      return info;
    } finally {
      if (out.existsSync()) out.deleteSync();
    }
  }
}
