import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import 'package:financial_assistant/core/backup/backup_reminder.dart';
import 'package:financial_assistant/core/backup/backup_service.dart';
import 'package:financial_assistant/core/backup/document_store.dart';
import 'package:financial_assistant/core/backup/recovery_copies.dart';
import 'package:financial_assistant/core/database/database_provider.dart';

/// Sélecteur de documents ; remplacé dans les tests.
final documentStoreProvider = Provider<DocumentStore>(
  (ref) => const AndroidDocumentStore(),
);

/// Dossier de travail temporaire (cache de l'application).
final backupWorkDirProvider = Provider<Future<Directory> Function()>(
  (ref) => getTemporaryDirectory,
);

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(
    db: ref.watch(appDatabaseProvider),
    environment: ref.watch(appEnvironmentProvider),
    documents: ref.watch(documentStoreProvider),
    workDir: ref.watch(backupWorkDirProvider),
  ),
);

/// Demande de restauration : la racine sécurisée verrouille la session et
/// ouvre le parcours de restauration, hors de toute base ouverte.
final restoreRequestProvider = Provider<void Function()>((ref) => () {});

/// Horloge du rappel de sauvegarde ; remplacée dans les tests.
final backupClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// Rappel de sauvegarde à afficher sur l'accueil (MNT-005).
final backupReminderProvider = FutureProvider<bool>((ref) async {
  final last = await lastBackupAt(ref.watch(appDatabaseProvider));
  return backupReminderDue(last, ref.watch(backupClockProvider)());
});

/// Copies de récupération (MNT-004) ; câblé dans `main.dart` sur le portier.
final recoveryCopyStoreProvider = Provider<RecoveryCopyStore>(
  (ref) => throw UnimplementedError('recoveryCopyStoreProvider'),
);

final recoveryCopiesProvider = FutureProvider.autoDispose<List<RecoveryCopy>>(
  (ref) => ref.watch(recoveryCopyStoreProvider).list(),
  // Échec affiché tout de suite, sans nouvel essai automatique.
  retry: (_, _) => null,
);
