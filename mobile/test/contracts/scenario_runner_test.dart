import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/money/allocation.dart';
import 'package:financial_assistant/core/money/money.dart';

/// Exécution des scénarios de référence par le moteur Dart (ADR-057).
/// Chaque `kind` doit avoir un exécuteur : un scénario n'est jamais ignoré.
typedef _Json = Map<String, Object?>;

final Map<String, Object? Function(_Json input)> _runners = {
  'money_add': _runMoneyAdd,
  'allocation': _runAllocation,
};

void main() {
  final files =
      Directory('../contracts/scenarios')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  for (final file in files) {
    final s = jsonDecode(file.readAsStringSync()) as _Json;
    test('${s['id']} — ${s['description']}', () {
      final runner = _runners[s['kind']];
      expect(runner, isNotNull, reason: 'aucun exécuteur pour ${s['kind']}');
      final expected = s['expected']! as _Json;
      final _Json actual;
      try {
        actual = runner!(s['input']! as _Json)! as _Json;
      } on MoneyException catch (e) {
        expect({'error': e.code.code}, expected);
        return;
      }
      expect(actual, expected);
    });
  }
}

Money _money(_Json m) =>
    Money.parse(m['amount']! as String, Currency(m['currency']! as String));

_Json _moneyJson(Money m) => {
  'amount': m.toDecimalString(),
  'currency': m.currency.code,
};

Object? _runMoneyAdd(_Json input) => {
  'result': _moneyJson(
    _money(input['left']! as _Json) + _money(input['right']! as _Json),
  ),
};

Object? _runAllocation(_Json input) {
  final rules = (input['rules']! as List<Object?>).cast<_Json>();
  final shares = allocateByBasisPoints(_money(input), [
    for (final r in rules) r['basis_points']! as int,
  ]);
  return {
    'allocations': [
      for (var i = 0; i < rules.length; i++)
        {
          'envelope': rules[i]['envelope'],
          'amount': shares[i].toDecimalString(),
        },
    ],
  };
}
