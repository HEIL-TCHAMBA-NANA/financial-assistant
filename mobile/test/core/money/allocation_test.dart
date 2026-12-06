import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/money/allocation.dart';
import 'package:financial_assistant/core/money/money.dart';

import '../../support/gen.dart';

const xaf = Currency.xaf;

/// Politique de référence : Savings 40, Personal Usage 30, Personal Help 10,
/// Help 10, Tithe 10 (FINANCIAL_METHODOLOGY).
const reference = [4000, 3000, 1000, 1000, 1000];

List<int> allocate(int amount, List<int> bps) => [
  for (final m in allocateByBasisPoints(Money(amount, xaf), bps)) m.minor,
];

Matcher throwsMoney(MoneyErrorCode code) =>
    throwsA(isA<MoneyException>().having((e) => e.code, 'code', code));

/// AC-015-01, TEST-001/002/003, INV-012/017, ADR-052, ADR-054.
void main() {
  group('Scénarios de référence', () {
    test('537 → 215/161/54/54/53 (AC-015-01, TEST-002)', () {
      expect(allocate(537, reference), [215, 161, 54, 54, 53]);
    });

    test('60000 → 24000/18000/6000/6000/6000 (TEST-001)', () {
      expect(allocate(60000, reference), [24000, 18000, 6000, 6000, 6000]);
    });

    test('1 FCFA déterministe : va au plus grand reste (TEST-003)', () {
      expect(allocate(1, reference), [1, 0, 0, 0, 0]);
      expect(allocate(1, reference), allocate(1, reference));
    });

    test('0 → toutes les parts nulles', () {
      expect(allocate(0, reference), [0, 0, 0, 0, 0]);
    });

    test('égalité de restes départagée par l\'ordre stable', () {
      expect(allocate(2, [3334, 3333, 3333]), [1, 1, 0]);
      expect(allocate(1, [5000, 5000]), [1, 0]);
    });

    test('borne maximale : produit au-delà de 64 bits, calcul exact', () {
      expect(allocate(Money.maxAbsMinor, reference), [
        400000000000000,
        300000000000000,
        100000000000000,
        100000000000000,
        100000000000000,
      ]);
      expect(allocate(Money.maxAbsMinor, [1, 9999]), [
        100000000000,
        999900000000000,
      ]);
    });

    test('la devise est conservée', () {
      final eur = Currency('EUR');
      expect(
        allocateByBasisPoints(Money(10, eur), [
          5000,
          5000,
        ]).map((m) => m.currency),
        everyElement(eur),
      );
    });
  });

  group('Erreurs (INV-012)', () {
    test('points de base invalides', () {
      for (final bad in [
        <int>[],
        [9999],
        [10001],
        [5000, 4999],
        [10000, -1, 1],
        [-10000, 20000],
      ]) {
        expect(
          () => allocate(100, bad),
          throwsMoney(MoneyErrorCode.invalidBasisPoints),
          reason: '$bad',
        );
      }
    });

    test('montant négatif refusé', () {
      expect(
        () => allocate(-1, reference),
        throwsMoney(MoneyErrorCode.negativeAmount),
      );
    });
  });

  group('Propriétés (ADR-054)', () {
    forAll<(int, List<int>)>(
      'conservation, parts ≥ 0, écart < 1, déterminisme',
      (g) => (g.amount(allowNegative: false), g.basisPoints()),
      (p) {
        final (amount, bps) = p;
        final parts = allocate(amount, bps);
        expect(parts, hasLength(bps.length));
        expect(
          parts.fold<int>(0, (t, v) => t + v),
          amount,
          reason: 'conservation exacte (INV-017)',
        );
        for (var i = 0; i < parts.length; i++) {
          expect(parts[i], greaterThanOrEqualTo(0));
          // |part × 10000 − montant × bps| < 10000, en BigInt.
          final diff =
              BigInt.from(parts[i]) * BigInt.from(10000) -
              BigInt.from(amount) * BigInt.from(bps[i]);
          expect(
            diff.abs() < BigInt.from(10000),
            isTrue,
            reason: 'écart < 1 unité pour la part $i',
          );
          if (bps[i] == 0) expect(parts[i], 0, reason: 'taux nul, part nulle');
        }
        expect(allocate(amount, bps), parts, reason: 'déterministe');
      },
      edgeCases: [
        for (final a in Gen.edgeAmounts.where((a) => a >= 0))
          for (final b in const [
            [10000],
            [5000, 5000],
            [3334, 3333, 3333],
            reference,
            [1, 9999],
            [0, 10000],
            [9999, 0, 1],
            [1, 1, 1, 1, 9996],
          ])
            (a, b),
      ],
    );
  });
}
