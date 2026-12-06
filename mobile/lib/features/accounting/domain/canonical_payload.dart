import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Représentation canonique d'une commande et empreinte (ADR-068).
///
/// Format, reproductible à l'identique en Python :
/// - JSON compact, sans espace; objets à clés triées (ordre des unités de
///   code, identique à l'ordre Unicode puisque les clés sont ASCII);
/// - valeurs admises : objet, liste, chaîne technique, [CanonicalText].
///   Aucun nombre JSON (montants et dates en chaînes décimales), aucun
///   booléen, aucun `null`;
/// - clés `^[a-z][a-z0-9_]*$`;
/// - chaîne **technique** (identifiant, code, montant, date) : ASCII
///   imprimable (0x20–0x7E) seulement, seuls `"` et `\` sont échappés;
/// - **texte libre** ([CanonicalText] : libellé, description, motif) : tout
///   texte Unicode valide, conservé tel quel (aucune normalisation NFC/NFD),
///   échappé comme `ensure_ascii=True` de Python (ADR-070);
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

/// Texte libre inclus dans une charge canonique (ADR-070).
///
/// Le texte n'est ni normalisé ni rogné : « é » précomposé (NFC) et
/// « e » + accent combinant (NFD) donnent des empreintes différentes, comme
/// le contenu enregistré reste celui saisi. Seul un substitut UTF-16 isolé
/// (texte Unicode invalide) est refusé.
final class CanonicalText {
  const CanonicalText(this.value);

  final String value;

  @override
  bool operator ==(Object other) =>
      other is CanonicalText && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

final _keyPattern = RegExp(r'^[a-z][a-z0-9_]*$');

void _write(StringBuffer out, Object value) {
  switch (value) {
    case String():
      _writeString(out, value);
    case CanonicalText():
      _writeText(out, value.value);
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

/// Échappement identique à `json.dumps(..., ensure_ascii=True)` de Python :
/// formes courtes pour `\b \f \n \r \t`, `\"` et `\\`, et `\uXXXX`
/// (hexadécimal minuscule, unité de code UTF-16) pour tout le reste hors de
/// 0x20–0x7E, DEL compris; une paire de substitution reste une paire.
void _writeText(StringBuffer out, String value) {
  final units = value.codeUnits;
  out.write('"');
  for (var i = 0; i < units.length; i++) {
    final unit = units[i];
    if (unit >= 0xD800 && unit <= 0xDBFF) {
      final next = i + 1 < units.length ? units[i + 1] : -1;
      if (next < 0xDC00 || next > 0xDFFF) {
        throw ArgumentError('substitut UTF-16 isolé');
      }
    } else if (unit >= 0xDC00 && unit <= 0xDFFF) {
      final previous = i > 0 ? units[i - 1] : -1;
      if (previous < 0xD800 || previous > 0xDBFF) {
        throw ArgumentError('substitut UTF-16 isolé');
      }
    }
    switch (unit) {
      case 0x22:
        out.write(r'\"');
      case 0x5C:
        out.write(r'\\');
      case 0x08:
        out.write(r'\b');
      case 0x0C:
        out.write(r'\f');
      case 0x0A:
        out.write(r'\n');
      case 0x0D:
        out.write(r'\r');
      case 0x09:
        out.write(r'\t');
      default:
        if (unit >= 0x20 && unit <= 0x7E) {
          out.writeCharCode(unit);
        } else {
          out.write(r'\u');
          out.write(unit.toRadixString(16).padLeft(4, '0'));
        }
    }
  }
  out.write('"');
}
