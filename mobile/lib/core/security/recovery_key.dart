import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Erreurs de saisie d'une clé de récupération (plan du lot 5, §3).
sealed class RecoveryKeyError implements Exception {
  const RecoveryKeyError();
}

/// Caractère hors alphabet. [position] : rang (1 à 55) parmi les caractères
/// significatifs, tirets et espaces ignorés ; [group] : groupe de 5 (1 à 11).
final class InvalidCharacter extends RecoveryKeyError {
  const InvalidCharacter(this.position, this.character);

  final int position;
  final String character;

  int get group => (position - 1) ~/ RecoveryKey.groupSize + 1;
}

/// Nombre de caractères significatifs différent de 55.
final class WrongLength extends RecoveryKeyError {
  const WrongLength(this.actual);

  final int actual;
}

/// Somme de contrôle (ou bits de remplissage) incorrecte : faute de frappe
/// probable.
final class ChecksumMismatch extends RecoveryKeyError {
  const ChecksumMismatch();
}

/// Clé de récupération portable : 256 bits aléatoires, indépendants de
/// l'appareil (ADR-081).
///
/// Format affiché : 32 octets de clé + 2 octets de somme de contrôle (début
/// du SHA-256 de la clé), soit 272 bits, encodés en base32 de Crockford
/// (55 caractères, 3 bits de remplissage nuls), présentés en 11 groupes de 5
/// séparés par des tirets. Uniquement des primitives standard.
final class RecoveryKey {
  RecoveryKey(Uint8List bytes) : _bytes = Uint8List.fromList(bytes) {
    if (bytes.length != keyLength) throw ArgumentError('RECOVERY_KEY_LENGTH');
  }

  factory RecoveryKey.generate([Random? random]) {
    final r = random ?? Random.secure();
    return RecoveryKey(
      Uint8List.fromList(List.generate(keyLength, (_) => r.nextInt(256))),
    );
  }

  static const keyLength = 32;
  static const checksumLength = 2;
  static const encodedLength = 55;
  static const groupSize = 5;
  static const groupCount = 11;

  /// Alphabet de Crockford : sans I, L, O, U.
  static const alphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

  final Uint8List _bytes;

  Uint8List get bytes => Uint8List.fromList(_bytes);

  /// Forme hexadécimale (clé sqlite3mc de la copie de sauvegarde).
  String get hex =>
      _bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

  /// Empreinte publique (16 caractères hexadécimaux) : identifie la clé
  /// d'une sauvegarde sans rien révéler d'utile (SHA-256 avec séparation de
  /// domaine, tronqué à 64 bits).
  String get fingerprint => sha256
      .convert([
        ...utf8.encode('financial-assistant/recovery-fp/v1:'),
        ..._bytes,
      ])
      .toString()
      .substring(0, 16);

  /// 55 caractères sans séparateur.
  String get encoded {
    final checksum = sha256.convert(_bytes).bytes.sublist(0, checksumLength);
    return _encode([..._bytes, ...checksum]);
  }

  /// 11 groupes de 5 caractères.
  List<String> get groups => [
    for (var i = 0; i < groupCount; i++)
      encoded.substring(i * groupSize, (i + 1) * groupSize),
  ];

  /// Présentation : `XXXXX-XXXXX-…`.
  String get display => groups.join('-');

  /// Lit une saisie. Majuscules et minuscules équivalentes ; espaces et
  /// tirets ignorés ; I et L lus 1, O lu 0. Lève un [RecoveryKeyError].
  static RecoveryKey parse(String input) {
    final normalized = normalize(input);
    if (normalized.length != encodedLength) {
      // La position d'un caractère invalide n'a de sens que si la longueur
      // est bonne ; on signale toutefois d'abord un caractère invalide.
      _checkAlphabet(normalized);
      throw WrongLength(normalized.length);
    }
    _checkAlphabet(normalized);
    final all = _decode(normalized);
    if (all == null) throw const ChecksumMismatch();
    final key = Uint8List.fromList(all.sublist(0, keyLength));
    final expected = sha256.convert(key).bytes.sublist(0, checksumLength);
    if (all[keyLength] != expected[0] || all[keyLength + 1] != expected[1]) {
      throw const ChecksumMismatch();
    }
    return RecoveryKey(key);
  }

  /// Saisie → caractères significatifs, en majuscules, avec les
  /// substitutions de Crockford.
  static String normalize(String input) {
    final b = StringBuffer();
    for (final rune in input.toUpperCase().runes) {
      final c = String.fromCharCode(rune);
      if (c == '-' || c.trim().isEmpty) continue;
      b.write(switch (c) {
        'I' || 'L' => '1',
        'O' => '0',
        _ => c,
      });
    }
    return b.toString();
  }

  /// Vérifie un groupe saisi lors de la confirmation (rang 1 à 11).
  bool groupMatches(int group, String input) =>
      normalize(input) == groups[group - 1];

  static void _checkAlphabet(String s) {
    for (var i = 0; i < s.length; i++) {
      if (!alphabet.contains(s[i])) throw InvalidCharacter(i + 1, s[i]);
    }
  }

  static String _encode(List<int> data) {
    final out = StringBuffer();
    var buffer = 0;
    var bits = 0;
    for (final byte in data) {
      buffer = (buffer << 8) | byte;
      bits += 8;
      while (bits >= 5) {
        bits -= 5;
        out.write(alphabet[(buffer >> bits) & 31]);
      }
      buffer &= (1 << bits) - 1;
    }
    if (bits > 0) out.write(alphabet[(buffer << (5 - bits)) & 31]);
    return out.toString();
  }

  /// `null` si les bits de remplissage ne sont pas nuls.
  static List<int>? _decode(String s) {
    final out = <int>[];
    var buffer = 0;
    var bits = 0;
    for (var i = 0; i < s.length; i++) {
      buffer = (buffer << 5) | alphabet.indexOf(s[i]);
      bits += 5;
      if (bits >= 8) {
        bits -= 8;
        out.add((buffer >> bits) & 0xff);
      }
      buffer &= (1 << bits) - 1;
    }
    if (buffer != 0) return null;
    return out;
  }

  @override
  String toString() => 'RecoveryKey(<masquée>)';
}
