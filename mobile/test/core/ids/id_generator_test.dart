import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/data.dart';
import 'package:uuid/rng.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';

/// ADR-065 : UUID v4, source cryptographique imposée.
void main() {
  const gen = SecureUuidGenerator();

  test('format UUID v4 canonique (version 4, variante RFC 4122)', () {
    for (var i = 0; i < 1000; i++) {
      expect(gen.newId(), matches(uuidV4Pattern));
    }
  });

  test('aucune collision sur 20 000 identifiants', () {
    final ids = {for (var i = 0; i < 20000; i++) gen.newId()};
    expect(ids, hasLength(20000));
  });

  test('indépendant du générateur global du paquet uuid', () {
    final previous = V4State.random;
    addTearDown(() => V4State.random = previous);
    // Un générateur global prévisible ne doit avoir aucun effet.
    V4State.random = MathRNG(seed: 1);
    final a = gen.newId();
    V4State.random = MathRNG(seed: 1);
    final b = gen.newId();
    expect(a, isNot(b));
  });
}
