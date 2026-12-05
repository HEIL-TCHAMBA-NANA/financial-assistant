import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/money/money.dart';

/// Générateur maison de tests de propriétés (ADR-054).
///
/// - Graine reproductible : `--dart-define=PROP_SEED=<n>` rejoue un échec;
///   sinon une graine fixe par défaut (tests déterministes en CI).
/// - Cas limites systématiquement essayés avant les valeurs aléatoires.
/// - En cas d'échec : graine, itération et entrée sont affichées.
const defaultSeed = 20261205;
const _seedOverride = int.fromEnvironment('PROP_SEED', defaultValue: -1);
const defaultRuns = 500;

int get propertySeed => _seedOverride >= 0 ? _seedOverride : defaultSeed;

final class Gen {
  Gen(int seed) : _random = Random(seed);

  final Random _random;

  static const max = Money.maxAbsMinor;

  /// Cas limites des montants (ADR-052, VAL-002).
  static const edgeAmounts = [
    0,
    1,
    -1,
    2,
    9,
    10,
    99,
    100,
    537,
    999,
    1000,
    9999,
    10000,
    max,
    -max,
    max - 1,
    -(max - 1),
    max ~/ 2,
    -(max ~/ 2),
  ];

  /// Entier uniforme dans [min, max] (bornes incluses, jusqu'à 2^53).
  int intInRange(int min, int max) {
    final span = max - min + 1;
    if (span <= 1 << 32) return min + _random.nextInt(span);
    // Grandes plages : deux tirages de 26 et 27 bits (2^53 couvre 2·10^15).
    final high = _random.nextInt(1 << 26);
    final low = _random.nextInt(1 << 27);
    return min + ((high << 27) | low) % span;
  }

  /// Montant mêlant petites valeurs réalistes et valeurs extrêmes.
  int amount({bool allowNegative = true}) {
    final lo = allowNegative ? -max : 0;
    return switch (_random.nextInt(4)) {
      0 => intInRange(allowNegative ? -100000 : 0, 100000),
      1 => intInRange(lo, max),
      2 =>
        (allowNegative && _random.nextBool() ? -1 : 1) *
            (max - _random.nextInt(1000)),
      _ =>
        edgeAmounts[_random.nextInt(edgeAmounts.length)].abs() *
            (allowNegative && _random.nextBool() ? -1 : 1),
    };
  }

  /// Liste de points de base valides (≥ 0, total 10000), 1 à [maxParts].
  List<int> basisPoints({int maxParts = 8}) {
    final parts = 1 + _random.nextInt(maxParts);
    final cuts = [for (var i = 0; i < parts - 1; i++) _random.nextInt(10001)]
      ..sort();
    final bounds = [0, ...cuts, 10000];
    return [for (var i = 0; i < parts; i++) bounds[i + 1] - bounds[i]];
  }
}

/// Exécute [property] sur les [edgeCases] puis sur [runs] entrées tirées.
/// Toute exception ou échec d'`expect` est réémis avec graine et entrée.
void forAll<T>(
  String description,
  T Function(Gen gen) generate,
  void Function(T input) property, {
  List<T> edgeCases = const [],
  int runs = defaultRuns,
}) {
  test('propriété : $description (graine $propertySeed)', () {
    final gen = Gen(propertySeed);
    final inputs = [
      for (final e in edgeCases) (label: 'cas limite', value: e),
      for (var i = 0; i < runs; i++)
        (label: 'itération $i', value: generate(gen)),
    ];
    for (final input in inputs) {
      try {
        property(input.value);
      } catch (error) {
        fail(
          'Échec de « $description » (${input.label}, graine $propertySeed) '
          'pour l\'entrée ${input.value}\n'
          'Rejouer : flutter test --dart-define=PROP_SEED=$propertySeed\n'
          '$error',
        );
      }
    }
  });
}
