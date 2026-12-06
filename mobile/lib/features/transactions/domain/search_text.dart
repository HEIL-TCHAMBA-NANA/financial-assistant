/// Représentation de recherche, distincte du texte original qui n'est
/// jamais modifié (ADR-070) : minuscules, accents latins retirés (formes
/// précomposées et accents combinants), espaces regroupés.
///
/// Portée V0.1 : alphabet latin. Les autres écritures (arabe, chinois…)
/// sont seulement mises en minuscules quand cela a un sens ; la clé est
/// recalculable si la règle évolue.
String searchKey(String text) {
  final out = StringBuffer();
  var lastSpace = false;
  for (final rune in text.toLowerCase().runes) {
    if (rune >= 0x0300 && rune <= 0x036F) continue; // accents combinants
    final mapped = _fold[rune];
    final chunk = mapped ?? String.fromCharCode(rune);
    final isSpace = chunk.trim().isEmpty;
    if (isSpace) {
      if (!lastSpace && out.isNotEmpty) out.write(' ');
      lastSpace = true;
    } else {
      out.write(chunk);
      lastSpace = false;
    }
  }
  return out.toString().trimRight();
}

final Map<int, String> _fold = {
  for (final e in const {
    'a': 'àáâãäåāăą',
    'c': 'çćĉċč',
    'd': 'ďđ',
    'e': 'èéêëēĕėęě',
    'g': 'ĝğġģ',
    'h': 'ĥħ',
    'i': 'ìíîïĩīĭįı',
    'j': 'ĵ',
    'k': 'ķ',
    'l': 'ĺļľŀł',
    'n': 'ñńņňŉ',
    'o': 'òóôõöøōŏő',
    'r': 'ŕŗř',
    's': 'śŝşš',
    't': 'ţťŧ',
    'u': 'ùúûüũūŭůűų',
    'w': 'ŵ',
    'y': 'ýÿŷ',
    'z': 'źżž',
  }.entries)
    for (final r in e.value.runes) r: e.key,
  'œ'.runes.first: 'oe',
  'æ'.runes.first: 'ae',
  'ß'.runes.first: 'ss',
};
