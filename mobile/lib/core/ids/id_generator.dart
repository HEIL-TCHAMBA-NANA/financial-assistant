import 'package:uuid/data.dart';
import 'package:uuid/rng.dart';
import 'package:uuid/uuid.dart';

/// Identifiants UUID v4 (ADR-065).
///
/// La source aléatoire est imposée à chaque appel ([CryptoRNG], fondé sur
/// `Random.secure()`) : le générateur par défaut du paquet `uuid` est une
/// variable globale modifiable, il n'est donc jamais utilisé implicitement.
abstract interface class IdGenerator {
  String newId();
}

final class SecureUuidGenerator implements IdGenerator {
  const SecureUuidGenerator();

  static const _uuid = Uuid();
  static const _options = V4Options(null, CryptoRNG());

  @override
  String newId() => _uuid.v4(config: _options);
}

/// Forme canonique attendue : minuscules, version 4, variante RFC 4122.
final uuidV4Pattern = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);
