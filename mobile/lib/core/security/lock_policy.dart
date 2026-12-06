/// Délais de verrouillage en arrière-plan (ADR-081). Aucune valeur
/// « jamais » : le verrouillage ne peut pas être désactivé.
enum LockTimeout {
  immediate(0, 'Immédiatement'),
  s30(30, '30 secondes'),
  m1(60, '1 minute'),
  m2(120, '2 minutes'),
  m5(300, '5 minutes');

  const LockTimeout(this.seconds, this.label);

  final int seconds;
  final String label;

  static const defaultValue = LockTimeout.m1;

  /// Valeur enregistrée → délai ; une valeur inconnue ou altérée donne le
  /// délai par défaut, jamais un délai plus long.
  static LockTimeout fromStored(String? value) {
    final s = int.tryParse(value ?? '');
    for (final t in values) {
      if (t.seconds == s) return t;
    }
    return defaultValue;
  }

  Duration get duration => Duration(seconds: seconds);

  /// Faut-il verrouiller au retour après [away] passé en arrière-plan ?
  /// Le seuil est inclusif : 60 s d'absence avec un délai d'1 min verrouille.
  bool shouldLockAfter(Duration away) => away >= duration;
}
