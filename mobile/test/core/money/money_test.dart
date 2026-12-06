import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/money/money.dart';

import '../../support/gen.dart';

const xaf = Currency.xaf;
final eur = Currency('EUR');
const max = Money.maxAbsMinor;

Matcher throwsMoney(MoneyErrorCode code) =>
    throwsA(isA<MoneyException>().having((e) => e.code, 'code', code));

/// AC-007-01, AC-008-01, TEST-018, VAL-002, INV-002/003/016, ADR-052.
void main() {
  group('Money — US-007', () {
    test('537 XAF exact, devise obligatoire', () {
      final m = Money(537, xaf);
      expect(m.minor, 537);
      expect(m.currency, xaf);
      expect(m.toDecimalString(), '537');
    });

    test('borne 10^15 incluse, au-delà refusée', () {
      expect(Money(max, xaf).minor, max);
      expect(Money(-max, xaf).minor, -max);
      expect(
        () => Money(max + 1, xaf),
        throwsMoney(MoneyErrorCode.amountOutOfRange),
      );
      expect(
        () => Money(-max - 1, xaf),
        throwsMoney(MoneyErrorCode.amountOutOfRange),
      );
    });

    test('égalité par valeur et devise', () {
      expect(Money(5, xaf), Money(5, xaf));
      expect(Money(5, xaf).hashCode, Money(5, xaf).hashCode);
      expect(Money(5, xaf), isNot(Money(5, eur)));
      expect(Money(5, xaf), isNot(Money(6, xaf)));
    });

    test('codes devise : ISO à trois lettres majuscules', () {
      expect(Currency('XAF'), same(Currency.xaf));
      for (final bad in ['', 'xaf', 'XA', 'XAFF', 'X1F', ' XAF']) {
        expect(
          () => Currency(bad),
          throwsMoney(MoneyErrorCode.invalidCurrency),
          reason: bad,
        );
      }
    });

    test("le message d'erreur ne contient aucune valeur", () {
      try {
        Money(max + 1, xaf);
        fail('doit échouer');
      } on MoneyException catch (e) {
        expect(e.toString(), 'MoneyException(AMOUNT_OUT_OF_RANGE)');
      }
    });
  });

  group('parse / toDecimalString', () {
    test('formats valides', () {
      expect(Money.parse('0', xaf).minor, 0);
      expect(Money.parse('537', xaf).minor, 537);
      expect(Money.parse('-1000', xaf).minor, -1000);
      expect(Money.parse('1000000000000000', xaf).minor, max);
      expect(Money.parse('-1000000000000000', xaf).minor, -max);
    });

    test('formats refusés', () {
      for (final bad in [
        '',
        ' 5',
        '5 ',
        '+5',
        '05',
        '-0',
        '1.5',
        '1,5',
        '1e3',
        '5.0',
        '0x10',
        '١٢',
        '--5',
        '-',
        'abc',
        '99999999999999999999',
      ]) {
        expect(
          () => Money.parse(bad, xaf),
          throwsMoney(MoneyErrorCode.invalidAmountFormat),
          reason: bad,
        );
      }
    });

    test('hors borne refusé sans troncature', () {
      expect(
        () => Money.parse('1000000000000001', xaf),
        throwsMoney(MoneyErrorCode.amountOutOfRange),
      );
      expect(
        () => Money.parse('9999999999999999', xaf),
        throwsMoney(MoneyErrorCode.amountOutOfRange),
      );
    });
  });

  group('Arithmétique — US-008', () {
    test(
      '2 + 3 = 5',
      () => expect(Money(2, xaf) + Money(3, xaf), Money(5, xaf)),
    );

    test('soustraction et négation', () {
      expect(Money(2, xaf) - Money(5, xaf), Money(-3, xaf));
      expect(-Money(7, xaf), Money(-7, xaf));
      expect(Money(-7, xaf).abs(), Money(7, xaf));
    });

    test('devises différentes refusées (TEST-018)', () {
      final a = Money(2, xaf);
      final b = Money(3, eur);
      for (final op in <void Function()>[
        () => a + b,
        () => a - b,
        () => a.compareTo(b),
        () => a < b,
        () => MoneyAggregate.sum([a, b], xaf),
      ]) {
        expect(op, throwsMoney(MoneyErrorCode.currencyMismatch));
      }
    });

    test('dépassement signalé, jamais tronqué (VAL-002)', () {
      expect(
        () => Money(max, xaf) + Money(1, xaf),
        throwsMoney(MoneyErrorCode.amountOutOfRange),
      );
      expect(
        () => Money(-max, xaf) - Money(1, xaf),
        throwsMoney(MoneyErrorCode.amountOutOfRange),
      );
    });

    test('comparaisons', () {
      expect(Money(2, xaf) < Money(3, xaf), isTrue);
      expect(Money(3, xaf) >= Money(3, xaf), isTrue);
      expect(Money(-1, xaf).isNegative, isTrue);
      expect(Money.zero(xaf).isZero, isTrue);
    });
  });

  group('MoneyAggregate — agrégations exactes (ADR-063 révisé)', () {
    test('cumul au-delà de 10^15 conservé exactement', () {
      final big = Money(max, xaf);
      final total = MoneyAggregate.sum([big, big, big], xaf);
      expect(total.toDecimalString(), '3000000000000000');
      expect(total.isWithinMoneyRange, isFalse);
      expect(total.toMoney, throwsMoney(MoneyErrorCode.amountOutOfRange));
      expect((total - MoneyAggregate.sum([big, big], xaf)).toMoney(), big);
    });

    test('au-delà de 2^63 : aucun dépassement entier', () {
      // 10 000 lignes de 10^15 = 10^19 > 2^63 - 1 ≈ 9,22·10^18.
      final total = MoneyAggregate.sum(
        List.filled(10000, Money(max, xaf)),
        xaf,
      );
      expect(total.toDecimalString(), '10000000000000000000');
      expect(total.minor > BigInt.from(0x7FFFFFFFFFFFFFFF), isTrue);
    });

    test('intermédiaire hors borne, résultat ramené dans la borne', () {
      final big = Money(max, xaf);
      expect(MoneyAggregate.sum([big, big, -big], xaf).toMoney(), big);
      expect(MoneyAggregate.sum(const [], xaf), MoneyAggregate.zero(xaf));
    });

    test('devises différentes refusées', () {
      final a = MoneyAggregate.of(Money(1, xaf));
      final b = MoneyAggregate.of(Money(1, eur));
      expect(() => a + b, throwsMoney(MoneyErrorCode.currencyMismatch));
      expect(() => a - b, throwsMoney(MoneyErrorCode.currencyMismatch));
      expect(
        () => a.compareTo(b),
        throwsMoney(MoneyErrorCode.currencyMismatch),
      );
    });

    test('40 chiffres : limite de lecture seulement, pas de calcul', () {
      final huge = MoneyAggregate(BigInt.from(10).pow(50), xaf);
      final sum = huge + huge + MoneyAggregate.of(Money(max, xaf));
      expect(sum.toDecimalString(), '2${'0' * 34}1${'0' * 15}');
      expect(sum.toDecimalString().length, 51);
      expect((sum - huge - huge).toMoney(), Money(max, xaf));
      // Lecture d'une chaîne de plus de 40 chiffres refusée (entrée).
      expect(
        () => MoneyAggregate.parse(sum.toDecimalString(), xaf),
        throwsMoney(MoneyErrorCode.invalidAmountFormat),
      );
      expect(
        MoneyAggregate.parse('-${'9' * 40}', xaf).toDecimalString(),
        '-${'9' * 40}',
        reason: 'le signe ne compte pas dans les 40 chiffres',
      );
    });

    test('parse : format strict, longueur limitée', () {
      expect(
        MoneyAggregate.parse('-123456789012345678901234567890', xaf).minor,
        BigInt.parse('-123456789012345678901234567890'),
      );
      for (final bad in ['', '+1', '01', '-0', '1.0', ' 1', '1' * 41]) {
        expect(
          () => MoneyAggregate.parse(bad, xaf),
          throwsMoney(MoneyErrorCode.invalidAmountFormat),
          reason: bad,
        );
      }
      expect(MoneyAggregate.parse('1' * 40, xaf).toDecimalString(), '1' * 40);
    });
  });

  group('Propriétés (ADR-054)', () {
    final asBig = BigInt.from;
    final maxBig = BigInt.from(max);

    forAll<(int, int)>(
      'addition exacte ou erreur de borne, jamais de troncature',
      (g) => (g.amount(), g.amount()),
      (p) {
        final exact = asBig(p.$1) + asBig(p.$2);
        if (exact.abs() > maxBig) {
          expect(
            () => Money(p.$1, xaf) + Money(p.$2, xaf),
            throwsMoney(MoneyErrorCode.amountOutOfRange),
          );
        } else {
          final r = Money(p.$1, xaf) + Money(p.$2, xaf);
          expect(asBig(r.minor), exact);
          expect(Money(p.$2, xaf) + Money(p.$1, xaf), r, reason: 'commutatif');
          expect(r - Money(p.$2, xaf), Money(p.$1, xaf), reason: 'inverse');
        }
      },
      edgeCases: [
        for (final a in Gen.edgeAmounts)
          for (final b in Gen.edgeAmounts) (a, b),
      ],
    );

    forAll<List<int>>(
      'MoneyAggregate.sum égale la somme BigInt exacte, sans borne',
      (g) => [for (var i = 0; i < 1 + g.intInRange(0, 40); i++) g.amount()],
      (values) {
        final exact = values.fold(BigInt.zero, (t, v) => t + asBig(v));
        final money = [for (final v in values) Money(v, xaf)];
        final total = MoneyAggregate.sum(money, xaf);
        expect(total.minor, exact);
        expect(total.isWithinMoneyRange, exact.abs() <= maxBig);
        if (exact.abs() > maxBig) {
          expect(total.toMoney, throwsMoney(MoneyErrorCode.amountOutOfRange));
        } else {
          expect(asBig(total.toMoney().minor), exact);
        }
        final aggregate = MoneyAggregate.parse(total.toDecimalString(), xaf);
        expect(aggregate, total, reason: 'aller-retour décimal');
      },
    );

    forAll<int>('parse(toDecimalString(m)) == m', (g) => g.amount(), (v) {
      final m = Money(v, xaf);
      expect(Money.parse(m.toDecimalString(), xaf), m);
    }, edgeCases: Gen.edgeAmounts);
  });
}
