/// Fuseau de référence de la méthode budgétaire (date civile des
/// opérations, cycle du 9 au 8).
///
/// V0.1 : Africa/Douala seulement, à décalage fixe UTC+1, sans heure d'été
/// (heure d'Afrique de l'Ouest). Un fuseau à changement d'heure exigera une
/// base de fuseaux (décision ultérieure). La date civile est figée à la
/// saisie : un changement de fuseau ne réaffecte jamais l'historique.
final class CivilTimeZone {
  const CivilTimeZone._(this.id, this.offset);

  static const africaDouala = CivilTimeZone._(
    'Africa/Douala',
    Duration(hours: 1),
  );

  static const supported = {'Africa/Douala': africaDouala};

  final String id;
  final Duration offset;

  /// Date civile AAAA-MM-JJ de l'instant [instant] dans ce fuseau.
  String dateOf(DateTime instant) {
    final local = instant.toUtc().add(offset);
    String two(int v) => v.toString().padLeft(2, '0');
    return '${local.year.toString().padLeft(4, '0')}-${two(local.month)}-${two(local.day)}';
  }
}
