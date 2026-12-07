import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import 'package:financial_assistant/core/backup/backup_service.dart';
import 'package:financial_assistant/core/backup/document_store.dart';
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
