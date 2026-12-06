import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/money/allocation.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/accounting/domain/account.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_error.dart';
import 'package:financial_assistant/features/accounting/domain/canonical_payload.dart';
import 'package:financial_assistant/features/accounting/domain/commands.dart';
import 'package:financial_assistant/features/accounting/infrastructure/sqlite_accounting_ledger.dart';

/// Exécution des scénarios de référence par le moteur Dart (ADR-057).
/// Chaque `kind` doit avoir un exécuteur : un scénario n'est jamais ignoré.
typedef _Json = Map<String, Object?>;

final Map<String, Future<Object?> Function(_Json input)> _runners = {
  'money_add': _runMoneyAdd,
  'money_sum': _runMoneySum,
  'allocation': _runAllocation,
  'ledger': _runLedger,
  'canonical_hash': _runCanonicalHash,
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
    test('${s['id']} — ${s['description']}', () async {
      final runner = _runners[s['kind']];
      expect(runner, isNotNull, reason: 'aucun exécuteur pour ${s['kind']}');
      final expected = s['expected']! as _Json;
      final _Json actual;
      try {
        actual = (await runner!(s['input']! as _Json))! as _Json;
      } on MoneyException catch (e) {
        expect({'error': e.code.code}, expected);
        return;
      }
      expect(actual, expected);
    });
  }
}

Money _money(_Json m, [Currency? fallback]) => Money.parse(
  m['amount']! as String,
  m['currency'] == null ? fallback! : Currency(m['currency']! as String),
);

_Json _moneyJson(Money m) => {
  'amount': m.toDecimalString(),
  'currency': m.currency.code,
};

Future<Object?> _runMoneyAdd(_Json input) async => {
  'result': _moneyJson(
    _money(input['left']! as _Json) + _money(input['right']! as _Json),
  ),
};

Future<Object?> _runMoneySum(_Json input) async {
  final currency = Currency(input['currency']! as String);
  final values = [
    for (final v in (input['values']! as List<Object?>).cast<_Json>())
      _money(v, currency),
  ];
  return {'total': MoneyAggregate.sum(values, currency).toDecimalString()};
}

Future<Object?> _runAllocation(_Json input) async {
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

Future<Object?> _runCanonicalHash(_Json input) async {
  // Les clés listées dans `text_keys` portent du texte libre (ADR-070).
  final textKeys = {
    for (final k in (input['text_keys'] as List<Object?>? ?? const []))
      k! as String,
  };
  final payload =
      _canonicalInput(input['payload']!, textKeys)! as Map<String, Object>;
  try {
    return {
      'canonical': canonicalJson(payload),
      'sha256': payloadHash(payload),
    };
  } on ArgumentError {
    // Refus (non-ASCII, nombre, clé invalide) : code partagé avec Python.
    return {'error': 'NON_CANONICAL_VALUE'};
  }
}

/// JSON décodé → structure typée attendue par `canonicalJson`.
Object? _canonicalInput(Object? v, Set<String> textKeys, [String? key]) =>
    switch (v) {
      Map<String, Object?>() => <String, Object>{
        for (final e in v.entries)
          e.key: _canonicalInput(e.value, textKeys, e.key)!,
      },
      List<Object?>() => <Object>[
        for (final x in v) _canonicalInput(x, textKeys, key)!,
      ],
      String() when textKeys.contains(key) => CanonicalText(v),
      _ => v,
    };

/// Rejoue une suite de commandes sur une base en mémoire neuve; renvoie le
/// résultat de chaque commande et le solde final de chaque compte.
Future<Object?> _runLedger(_Json input) async {
  final db = AppDatabase.inMemory();
  try {
    final ledger = SqliteAccountingLedger(db);
    final currency = Currency(input['currency']! as String);
    final owner = await ledger.createOwner();
    final accounts = <String, Account>{};
    for (final a in (input['accounts']! as List<Object?>).cast<_Json>()) {
      accounts[a['ref']! as String] = await ledger.openAccount(
        ownerId: owner,
        function: AccountFunction.fromCode(a['function']! as String),
        currency: currency,
      );
    }
    final txByKey = <String, String>{};
    final results = <String>[];
    final when = DateTime.utc(2026, 12, 6, 10);
    for (final c in (input['commands']! as List<Object?>).cast<_Json>()) {
      final key = c['key']! as String;
      try {
        final r = switch (c['op']) {
          'post' => await ledger.post(
            PostEntryCommand(
              ownerId: owner,
              idempotencyKey: key,
              occurredAt: when,
              currency: currency,
              lines: [
                for (final l in (c['lines']! as List<Object?>).cast<_Json>())
                  PostingLine(
                    accountId: accounts[l['account']]!.id,
                    side: PostingSide.fromCode(l['side']! as String),
                    amount: _money(l, currency),
                  ),
              ],
            ),
          ),
          'reverse' => await ledger.reverse(
            ReverseTransactionCommand(
              ownerId: owner,
              idempotencyKey: key,
              transactionId: txByKey[c['target']]!,
              occurredAt: when,
            ),
          ),
          final op => throw StateError('opération inconnue : $op'),
        };
        txByKey[key] = r.transactionId;
        results.add(r.replayed ? 'REPLAYED' : 'POSTED');
      } on AccountingException catch (e) {
        results.add(e.code.code);
      } on MoneyException catch (e) {
        results.add(e.code.code);
      }
    }
    return {
      'results': results,
      'balances': {
        for (final e in accounts.entries)
          e.key: (await ledger.balanceOf(owner, e.value.id)).toDecimalString(),
      },
    };
  } finally {
    await db.close();
  }
}
