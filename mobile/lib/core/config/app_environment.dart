import 'package:flutter/services.dart' show appFlavor;

/// Environnements d'exécution (US-005, ADR-081).
///
/// `dev` et `prod` sont deux variantes Android distinctes
/// (`com.cloudnana.financialassistant.dev` et `com.cloudnana.financialassistant`) :
/// bacs à sable, bases, clés et réglages séparés. La variante est la seule
/// source de vérité : elle est fixée à la compilation (`--flavor`).
enum AppEnvironment {
  /// Développement : données fictives, captures d'écran permises,
  /// chiffrement de la base configurable (`DEV_DB_ENCRYPTED`).
  dev,

  /// Production : base toujours chiffrée, FLAG_SECURE, verrouillage
  /// impossible à désactiver.
  prod,

  /// Tests automatisés : base en mémoire uniquement, aucun fichier.
  test;

  /// Une valeur inconnue est refusée plutôt que remplacée silencieusement.
  static AppEnvironment fromName(String name) {
    for (final env in values) {
      if (env.name == name) return env;
    }
    throw ArgumentError.value(name, 'APP_ENV', 'environnement inconnu');
  }

  /// Variante Android → environnement. Sans variante (outils, `flutter
  /// test`), `dev`. `test` ne peut pas être une variante installée.
  static AppEnvironment fromFlavor(String? flavor) => switch (flavor) {
    null || 'dev' => dev,
    'prod' => prod,
    _ => throw ArgumentError.value(flavor, 'flavor', 'variante inconnue'),
  };

  static AppEnvironment current() => fromFlavor(appFlavor);

  /// Base chiffrée obligatoire ? Toujours en production ; en développement
  /// selon `--dart-define=DEV_DB_ENCRYPTED=false` (chiffrée par défaut).
  bool get databaseEncrypted => switch (this) {
    prod => true,
    dev => const bool.fromEnvironment('DEV_DB_ENCRYPTED', defaultValue: true),
    test => false,
  };

  /// Nom du fichier de base (sans extension), propre à chaque environnement.
  String get databaseName => switch (this) {
    prod => 'financial_assistant_prod',
    dev => 'financial_assistant_dev',
    test => throw StateError('TEST_HAS_NO_DATABASE_FILE'),
  };

  /// Le verrouillage peut-il être contourné quand l'appareil n'a aucun
  /// verrouillage d'écran ? Jamais en production.
  bool get allowsUnauthenticatedFallback => this == dev;
}
