import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/config/app_environment.dart';
import 'package:financial_assistant/core/database/app_database.dart';

/// Environnement courant; remplaçable dans les tests.
final appEnvironmentProvider = Provider<AppEnvironment>(
  (ref) => AppEnvironment.current(),
);

/// Base unique de l'application, fermée à la destruction du conteneur.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.forEnvironment(ref.watch(appEnvironmentProvider));
  ref.onDispose(db.close);
  return db;
});
