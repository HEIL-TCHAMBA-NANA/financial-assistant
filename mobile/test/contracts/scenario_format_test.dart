import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Validation structurelle des scénarios de référence (ADR-057, US-143).
/// Aucun calcul métier ici : le moteur arrive en V0.1.
final _maxAbs = BigInt.from(10).pow(15);
final _decimal = RegExp(r'^-?(0|[1-9][0-9]*)$');
const _kinds = {'money_add', 'allocation'};
const _errors = {
  'CURRENCY_MISMATCH',
  'AMOUNT_OUT_OF_RANGE',
  'INVALID_AMOUNT_FORMAT',
  'INVALID_CURRENCY',
  'INVALID_BASIS_POINTS',
  'NEGATIVE_AMOUNT',
};

void main() {
  final dir = Directory('../contracts/scenarios');
  final files =
      dir
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  test('des scénarios existent', () => expect(files, isNotEmpty));

  test('les identifiants sont uniques', () {
    final ids = [for (final f in files) _load(f)['id']];
    expect(ids.toSet(), hasLength(ids.length));
  });

  for (final file in files) {
    final name = file.uri.pathSegments.last;
    test('format de $name', () {
      final s = _load(file);
      expect(s['format_version'], 1);
      expect('${s['id']}.json', name, reason: 'id = nom du fichier');
      expect(_kinds, contains(s['kind']));
      expect(s['description'], isA<String>());
      expect(s['references'], isA<List<Object?>>());
      expect(s['input'], isA<Map<String, Object?>>());
      final expected = s['expected'] as Map<String, Object?>;
      if (expected.containsKey('error')) {
        expect(_errors, contains(expected['error']));
      }
      _checkAmounts(s, name);
      if (s['kind'] == 'allocation' && !expected.containsKey('error')) {
        _checkAllocationConsistency(s);
      }
    });
  }
}

Map<String, Object?> _load(File f) =>
    jsonDecode(f.readAsStringSync()) as Map<String, Object?>;

/// Tout champ `amount` est une chaîne décimale entière bornée.
void _checkAmounts(Object? node, String where) {
  if (node is Map<String, Object?>) {
    node.forEach((key, value) {
      if (key == 'amount') {
        expect(value, isA<String>(), reason: '$where : amount en chaîne');
        expect(_decimal.hasMatch(value! as String), isTrue, reason: where);
        expect(
          BigInt.parse(value as String).abs() <= _maxAbs,
          isTrue,
          reason: '$where : borne 10^15',
        );
      } else {
        _checkAmounts(value, where);
      }
    });
  } else if (node is List<Object?>) {
    for (final item in node) {
      _checkAmounts(item, where);
    }
  }
}

/// Cohérence interne : 10000 points de base et conservation du montant.
void _checkAllocationConsistency(Map<String, Object?> s) {
  final input = s['input']! as Map<String, Object?>;
  final rules = (input['rules']! as List<Object?>).cast<Map<String, Object?>>();
  final bps = rules.fold<int>(0, (t, r) => t + (r['basis_points']! as int));
  expect(bps, 10000);

  final expected = s['expected']! as Map<String, Object?>;
  final allocations = (expected['allocations']! as List<Object?>)
      .cast<Map<String, Object?>>();
  expect(
    [for (final a in allocations) a['envelope']],
    [for (final r in rules) r['envelope']],
    reason: 'même ordre stable',
  );
  final total = allocations.fold<BigInt>(
    BigInt.zero,
    (t, a) => t + BigInt.parse(a['amount']! as String),
  );
  expect(total, BigInt.parse(input['amount']! as String));
}
