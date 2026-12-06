import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Représentation canonique d'une commande et empreinte (ADR-068).
///
/// Format, reproductible à l'identique en Python :
/// - JSON compact, sans espace; objets à clés triées (ordre des unités de
///   code, identique à l'ordre Unicode puisque les clés sont ASCII);
/// - valeurs admises : objet, liste, chaîne. Aucun nombre JSON (montants et
///   dates en chaînes décimales), aucun booléen, aucun `null`;
/// - clés `^[a-z][a-z0-9_]*$`; chaînes en ASCII imprimable (0x20–0x7E),
///   seuls `"` et `\` sont échappés;
/// - empreinte : SHA-256 des octets UTF-8, hexadécimal minuscule.
/// Équivalent Python : `json.dumps(v, sort_keys=True, separators=(",", ":"),
/// ensure_ascii=True)` puis `hashlib.sha256(...).hexdigest()`.
String canonicalJson(Object value) {
  final out = StringBuffer();
  _write(out, value);
  return out.toString();
}

String payloadHash(Map<String, Object> payload) =>
    sha256.convert(utf8.encode(canonicalJson(payload))).toString();

final _keyPattern = RegExp(r'^[a-z][a-z0-9_]*$');

void _write(StringBuffer out, Object value) {
  switch (value) {
    case String():
      _writeString(out, value);
    case List<Object>():
      out.write('[');
      for (var i = 0; i < value.length; i++) {
        if (i > 0) out.write(',');
        _write(out, value[i]);
      }
      out.write(']');
    case Map<String, Object>():
      final keys = value.keys.toList()..sort();
      out.write('{');
      for (var i = 0; i < keys.length; i++) {
        final key = keys[i];
        if (!_keyPattern.hasMatch(key)) {
          throw ArgumentError.value(key, 'key', 'clé non canonique');
        }
        if (i > 0) out.write(',');
        _writeString(out, key);
        out.write(':');
        _write(out, value[key]!);
      }
      out.write('}');
    default:
      throw ArgumentError('type non canonique : ${value.runtimeType}');
  }
}

void _writeString(StringBuffer out, String value) {
  out.write('"');
  for (final unit in value.codeUnits) {
    if (unit < 0x20 || unit > 0x7E) {
      throw ArgumentError('caractère non canonique');
    }
    if (unit == 0x22 || unit == 0x5C) out.write(r'\');
    out.writeCharCode(unit);
  }
  out.write('"');
}
