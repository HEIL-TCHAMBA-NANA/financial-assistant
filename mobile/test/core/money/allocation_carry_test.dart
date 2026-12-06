import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/money/allocation.dart';
import 'package:financial_assistant/core/money/money.dart';

/// Compensation cumulative des arrondis (US-144) : propriétés.
void main() {
  const policy = [4000, 3000, 1000, 1000, 1000];
  final xaf = Currency.xaf;

  test('premier revenu identique à la méthode simple (restes nuls)', () {
    final r = allocateWithCarry(Money(537, xaf), policy, [0, 0, 0, 0, 0]);
    expect(r.shares.map((m) => m.minor), [215, 161, 54, 54, 53]);
    expect(r.fellBack, isFalse);
  });

  test('propriétés sur 300 suites aléatoires de 60 revenus (graine fixe)', () {
    final rnd = Random(144);
    var fallbacks = 0;
    for (var run = 0; run < 300; run++) {
      // Politique aléatoire totalisant 10 000.
      final cuts = [for (var i = 0; i < 4; i++) rnd.nextInt(10001)]..sort();
      final bps = [
        cuts[0],
        cuts[1] - cuts[0],
        cuts[2] - cuts[1],
        cuts[3] - cuts[2],
        10000 - cuts[3],
      ];
      var residuals = List<int>.filled(5, 0);
      var cumulative = BigInt.zero;
      final given = List<BigInt>.filled(5, BigInt.zero);
      for (var n = 0; n < 60; n++) {
        final amount = rnd.nextBool()
            ? rnd.nextInt(10)
            : rnd.nextInt(2000000) + 1;
        final r = allocateWithCarry(Money(amount, xaf), bps, residuals);
        if (r.fellBack) {
          fallbacks++;
          break;
        }
        expect(r.shares.fold<int>(0, (t, m) => t + m.minor), amount);
        expect(r.shares.every((m) => !m.isNegative), isTrue);
        expect(r.residuals.fold<int>(0, (t, x) => t + x), 0);
        cumulative += BigInt.from(amount);
        for (var i = 0; i < 5; i++) {
          given[i] += BigInt.from(r.shares[i].minor);
          // Écart cumulé exact : |10000·donné − cumul·bps| < 10000.
          final gap =
              given[i] * BigInt.from(10000) - cumulative * BigInt.from(bps[i]);
          expect(gap.abs() < BigInt.from(10000), isTrue, reason: 'run $run');
        }
        residuals = r.residuals;
      }
    }
    expect(fallbacks, 0, reason: 'aucun repli observé');
  });

  test('restes invalides : repli explicite sur la méthode simple', () {
    final r = allocateWithCarry(Money(100, xaf), policy, [1, 0, 0, 0, 0]);
    expect(r.fellBack, isTrue);
    expect(r.shares.map((m) => m.minor), [40, 30, 10, 10, 10]);
  });

  test('compensation effective : 3 revenus de 1 FCFA répartis sur 3 '
      'enveloppes différentes', () {
    var res = List<int>.filled(5, 0);
    final got = <List<int>>[];
    for (var i = 0; i < 3; i++) {
      final r = allocateWithCarry(Money(1, xaf), policy, res);
      got.add(r.shares.map((m) => m.minor).toList());
      res = r.residuals;
    }
    // Sans report, Savings recevrait les 3 unités.
    expect(got[0], [1, 0, 0, 0, 0]);
    expect(got.map((g) => g[0]).reduce((a, b) => a + b), lessThan(3));
  });
}
