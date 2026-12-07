import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Validation structurelle des scénarios de référence (ADR-057, US-143).
/// Aucun calcul métier ici : le moteur arrive en V0.1.
final _maxAbs = BigInt.from(10).pow(15);
final _decimal = RegExp(r'^-?(0|[1-9][0-9]*)$');
const _kinds = {
  'cycles',
  'envelopes',
  'operations',
  'wallet_ops',
  'money_add',
  'money_sum',
  'allocation',
  'ledger',
  'canonical_hash',
  'recovery_key_encode',
  'recovery_key_parse',
};
const _errors = {
  'CURRENCY_MISMATCH',
  'AMOUNT_OUT_OF_RANGE',
  'INVALID_AMOUNT_FORMAT',
  'INVALID_CURRENCY',
  'INVALID_BASIS_POINTS',
  'NEGATIVE_AMOUNT',
  'NON_CANONICAL_VALUE',
};

/// Résultats admis pour une commande d'un scénario `ledger`.
const _ledgerResults = {
  'POSTED',
  'REPLAYED',
  'CURRENCY_MISMATCH',
  'ENTRY_TOO_FEW_POSTINGS',
  'ENTRY_TOO_MANY_POSTINGS',
  'ENTRY_UNBALANCED',
  'INVALID_POSTING_AMOUNT',
  'BALANCE_OUT_OF_RANGE',
  'IDEMPOTENCY_CONFLICT',
  'ALREADY_REVERSED',
  'NOT_REVERSIBLE',
  'TRANSACTION_NOT_FOUND',
  'ACCOUNT_ARCHIVED',
};

/// Agrégats (totaux, soldes) : chaîne décimale exacte, non bornée
/// (ADR-063), au plus 40 chiffres.
final _aggregate = RegExp(r'^-?(0|[1-9][0-9]{0,39})$');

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
      if (expected['total'] case final String total) {
        expect(_aggregate.hasMatch(total), isTrue, reason: name);
      }
      if (s['kind'] == 'ledger') _checkLedger(s, name);
      if (s['kind'] == 'wallet_ops') {
        final commands =
            (s['input']! as Map<String, Object?>)['commands']! as List<Object?>;
        expect(
          (expected['results']! as List<Object?>),
          hasLength(commands.length),
          reason: name,
        );
        for (final b
            in (expected['balances']! as Map<String, Object?>).values) {
          expect(_aggregate.hasMatch(b! as String), isTrue, reason: name);
        }
        expect(
          _aggregate.hasMatch(expected['treasury']! as String),
          isTrue,
          reason: name,
        );
        expect(expected['alerts'], isA<List<Object?>>(), reason: name);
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

/// Scénario `ledger` : un résultat par commande, un solde par compte.
void _checkLedger(Map<String, Object?> s, String name) {
  final input = s['input']! as Map<String, Object?>;
  final expected = s['expected']! as Map<String, Object?>;
  final commands = input['commands']! as List<Object?>;
  final results = expected['results']! as List<Object?>;
  expect(results, hasLength(commands.length), reason: name);
  for (final r in results) {
    expect(_ledgerResults, contains(r), reason: name);
  }
  final refs = {
    for (final a in (input['accounts']! as List<Object?>))
      (a! as Map<String, Object?>)['ref'],
  };
  final balances = expected['balances']! as Map<String, Object?>;
  expect(balances.keys.toSet(), refs, reason: '$name : un solde par compte');
  for (final b in balances.values) {
    expect(_aggregate.hasMatch(b! as String), isTrue, reason: name);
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
