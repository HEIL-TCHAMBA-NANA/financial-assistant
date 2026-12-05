import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'package:financial_assistant/core/config/app_environment.dart';

part 'app_database.g.dart';

/// Base SQLite locale (Drift).
///
/// V0.0 : infrastructure uniquement, aucune table métier. Les tables sont
/// ajoutées par les stories de V0.1 avec une migration versionnée
/// (DATABASE_DESIGN : « schéma créé par version »).
@DriftDatabase(tables: [])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Ouvre la base adaptée à l'environnement.
  ///
  /// `test` : toujours en mémoire, jamais de fichier (AC-005-01).
  /// `dev` : fichier distinct `financial_assistant_dev`, données fictives.
  factory AppDatabase.forEnvironment(AppEnvironment env) => switch (env) {
    AppEnvironment.test => AppDatabase.inMemory(),
    AppEnvironment.dev => AppDatabase(
      driftDatabase(name: 'financial_assistant_dev'),
    ),
  };

  /// Base volatile isolée, utilisée par les tests.
  factory AppDatabase.inMemory() => AppDatabase(NativeDatabase.memory());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      // Intégrité référentielle obligatoire (DATABASE_DESIGN).
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
