/// Écriture CSV pour tableur (ADR-101) : UTF-8 avec BOM, « ; », CRLF.
library;

/// Texte libre qu'un tableur pourrait exécuter comme une formule.
final _formula = RegExp(r'^[=+\-@\t\r]');

/// Cellule de texte (donnée saisie par le propriétaire).
String csvText(String? value) {
  if (value == null) return '';
  return _quote(_formula.hasMatch(value) ? "'$value" : value);
}

String _quote(String v) =>
    v.contains(RegExp('[;"\r\n]')) ? '"${v.replaceAll('"', '""')}"' : v;

/// [rows] : cellules déjà protégées ([csvText]) ou entiers.
String csvDocument(List<String> header, Iterable<List<String>> rows) {
  final out = StringBuffer('\uFEFF');
  for (final r in [header, ...rows]) {
    out
      ..write(r.join(';'))
      ..write('\r\n');
  }
  return out.toString();
}
