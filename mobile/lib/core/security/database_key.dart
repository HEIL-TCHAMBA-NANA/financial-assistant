import 'dart:math';
import 'dart:typed_data';

/// Clé de la base (256 bits aléatoires, ADR-081).
///
/// N'existe en clair qu'en mémoire ; jamais journalisée : `toString` ne
/// révèle rien. Générée par `Random.secure()` (générateur du système).
final class DatabaseKey {
  DatabaseKey(Uint8List bytes) : _bytes = Uint8List.fromList(bytes) {
    if (bytes.length != length) throw ArgumentError('DATABASE_KEY_LENGTH');
  }

  factory DatabaseKey.generate([Random? random]) {
    final r = random ?? Random.secure();
    return DatabaseKey(
      Uint8List.fromList(List.generate(length, (_) => r.nextInt(256))),
    );
  }

  static const length = 32;

  final Uint8List _bytes;

  Uint8List get bytes => Uint8List.fromList(_bytes);

  /// Forme hexadécimale passée à `PRAGMA hexkey` (sqlite3mc).
  String get hex =>
      _bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

  /// Écrase la copie mémoire (au mieux : Dart peut avoir copié ailleurs).
  void wipe() => _bytes.fillRange(0, length, 0);

  bool sameAs(DatabaseKey other) {
    var diff = 0;
    for (var i = 0; i < length; i++) {
      diff |= _bytes[i] ^ other._bytes[i];
    }
    return diff == 0;
  }

  @override
  String toString() => 'DatabaseKey(<masquée>)';
}
