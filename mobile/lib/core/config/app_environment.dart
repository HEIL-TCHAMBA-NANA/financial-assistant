/// Environnements d'exécution autorisés (US-005).
///
/// Aucun environnement « production » n'existe tant que l'étude de
/// chiffrement et de restauration (US-142, ADR-053) n'est pas validée :
/// seules des données fictives sont permises.
enum AppEnvironment {
  /// Application lancée sur un appareil ou émulateur, données fictives.
  dev,

  /// Tests automatisés : base en mémoire uniquement, aucun fichier.
  test;

  /// Lit `--dart-define=APP_ENV=<nom>`; `dev` par défaut.
  ///
  /// Une valeur inconnue est refusée plutôt que remplacée silencieusement.
  static AppEnvironment fromName(String name) {
    for (final env in values) {
      if (env.name == name) return env;
    }
    throw ArgumentError.value(name, 'APP_ENV', 'environnement inconnu');
  }

  static AppEnvironment current() =>
      fromName(const String.fromEnvironment('APP_ENV', defaultValue: 'dev'));
}
