import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/config/app_environment.dart';
import 'package:financial_assistant/core/database/app_database.dart';

/// Environnement courant ; remplaçable dans les tests.
final appEnvironmentProvider = Provider<AppEnvironment>(
  (ref) => AppEnvironment.current(),
);

/// Base de l'application.
///
/// En `dev` et `prod`, la base n'existe que dans une session déverrouillée :
/// la racine sécurisée (`app/secure_root.dart`) remplace ce fournisseur par
/// la base ouverte avec sa clé, puis la ferme au verrouillage. Hors session,
/// toute lecture est refusée (`DATABASE_LOCKED`). En `test`, base en mémoire.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  if (ref.watch(appEnvironmentProvider) != AppEnvironment.test) {
    throw StateError('DATABASE_LOCKED');
  }
  final db = AppDatabase.inMemory();
  ref.onDispose(db.close);
  return db;
});
