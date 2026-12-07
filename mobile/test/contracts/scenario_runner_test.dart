import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/core/money/allocation.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/core/security/recovery_key.dart';
import 'package:financial_assistant/features/budget/application/budget_service.dart';
import 'package:financial_assistant/features/budget/application/cycle_service.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/cycle_ledger.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_cycle_store.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_budget_store.dart';
import 'package:financial_assistant/features/accounting/domain/account.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_error.dart';
import 'package:financial_assistant/features/accounting/domain/canonical_payload.dart';
import 'package:financial_assistant/features/accounting/domain/commands.dart';
import 'package:financial_assistant/features/accounting/infrastructure/sqlite_accounting_ledger.dart';
import 'package:financial_assistant/features/transactions/application/operations_service.dart';
import 'package:financial_assistant/features/transactions/domain/operation.dart';
import 'package:financial_assistant/features/transactions/infrastructure/sqlite_operations_repository.dart';
import 'package:financial_assistant/features/wallets/application/wallet_service.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';
import 'package:financial_assistant/features/wallets/domain/wallet_error.dart';
import 'package:financial_assistant/features/wallets/infrastructure/sqlite_wallet_repository.dart';

/// Exécution des scénarios de référence par le moteur Dart (ADR-057).
/// Chaque `kind` doit avoir un exécuteur : un scénario n'est jamais ignoré.
typedef _Json = Map<String, Object?>;

final Map<String, Future<Object?> Function(_Json input)> _runners = {
  'money_add': _runMoneyAdd,
  'money_sum': _runMoneySum,
  'allocation': _runAllocation,
  'ledger': _runLedger,
  'canonical_hash': _runCanonicalHash,
  'wallet_ops': _runWalletOps,
  'operations': _runOperations,
  'envelopes': _runEnvelopes,
  'cycles': _runCycles,
  'recovery_key_encode': _runRecoveryEncode,
  'recovery_key_parse': _runRecoveryParse,
};

Uint8List _hex(String h) => Uint8List.fromList([
  for (var i = 0; i < h.length; i += 2)
    int.parse(h.substring(i, i + 2), radix: 16),
]);

Future<Object?> _runRecoveryEncode(_Json input) async {
  final k = RecoveryKey(_hex(input['key_hex']! as String));
  return {
    'encoded': k.encoded,
    'display': k.display,
    'fingerprint': k.fingerprint,
  };
}

Future<Object?> _runRecoveryParse(_Json input) async => {
  'results': [
    for (final text in (input['cases']! as List).cast<String>())
      switch (_tryParse(text)) {
        final RecoveryKey k => {'key_hex': k.hex},
        InvalidCharacter(:final position) => {
          'error': 'INVALID_CHARACTER',
          'position': position,
        },
        WrongLength(:final actual) => {
          'error': 'WRONG_LENGTH',
          'length': actual,
        },
        ChecksumMismatch() => {'error': 'CHECKSUM_MISMATCH'},
        _ => throw StateError('unreachable'),
      },
  ],
};

Object _tryParse(String text) {
  try {
    return RecoveryKey.parse(text);
  } on RecoveryKeyError catch (e) {
    return e;
  }
}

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

/// Suite de commandes de portefeuilles sur une base neuve ; résultat par
/// commande (`OK`, statut d'un contrôle, ou code d'erreur), soldes finaux,
/// trésorerie et portefeuilles en alerte.
Future<Object?> _runWalletOps(_Json input) async {
  final db = AppDatabase.inMemory();
  try {
    final s = WalletService(
      ledger: SqliteAccountingLedger(db),
      budget: SqliteBudgetStore(db),
      repository: SqliteWalletRepository(db),
      unitOfWork: DriftUnitOfWork(db),
    );
    final owner = await s.bootstrap();
    final currency = Currency(input['currency']! as String);
    final when = DateTime.utc(2026, 12, 6, 10);
    final wallets = <String, String>{};
    final checks = <String, String>{};
    final results = <String>[];
    Money money(Object? v) => Money.parse(v! as String, currency);
    for (final c in (input['commands']! as List<Object?>).cast<_Json>()) {
      final key = c['key']! as String;
      final confirm = c['confirm_negative'] == true;
      try {
        switch (c['op']) {
          case 'create_wallet':
            final w = await s.createWallet(
              ownerId: owner,
              idempotencyKey: key,
              label: c['label']! as String,
              type: WalletType.fromCode(c['type']! as String),
              occurredAt: when,
              opening: c['opening'] == null ? null : money(c['opening']),
            );
            wallets[c['ref']! as String] = w.id;
            results.add('OK');
          case 'transfer':
            await s.transfer(
              ownerId: owner,
              idempotencyKey: key,
              sourceWalletId: wallets[c['from']]!,
              destinationWalletId: wallets[c['to']]!,
              amount: money(c['amount']),
              fee: money(c['fee']),
              feeMode: c['fee_mode'] == 'DEDUCTED_AT_DESTINATION'
                  ? TransferFeeMode.deductedAtDestination
                  : TransferFeeMode.addedAtSource,
              occurredAt: when,
              confirmNegativeBalance: confirm,
            );
            results.add('OK');
          case 'fee':
            await s.recordFee(
              ownerId: owner,
              idempotencyKey: key,
              walletId: wallets[c['wallet']]!,
              fee: money(c['fee']),
              occurredAt: when,
              confirmNegativeBalance: confirm,
            );
            results.add('OK');
          case 'record_opening':
            await s.recordOpening(
              ownerId: owner,
              idempotencyKey: key,
              walletId: wallets[c['wallet']]!,
              amount: money(c['amount']),
              occurredAt: when,
            );
            results.add('OK');
          case 'reverse_opening':
            await s.reverseOpening(
              ownerId: owner,
              idempotencyKey: key,
              walletId: wallets[c['wallet']]!,
              occurredAt: when,
            );
            results.add('OK');
          case 'check':
            final r = await s.checkBalance(
              ownerId: owner,
              idempotencyKey: key,
              walletId: wallets[c['wallet']]!,
              observed: money(c['observed']),
            );
            checks[c['ref']! as String] = r.id;
            results.add(r.status.code);
          case 'adjust':
            await s.adjustBalance(
              ownerId: owner,
              idempotencyKey: key,
              reconciliationId: checks[c['check']]!,
              reason: AdjustmentReason.fromCode(c['reason']! as String),
              causeReviewed: c['cause_reviewed'] == true,
              confirmed: c['confirmed'] == true,
              note: c['note'] as String?,
            );
            results.add('OK');
          case 'archive':
            await s.archiveWallet(
              ownerId: owner,
              idempotencyKey: key,
              walletId: wallets[c['wallet']]!,
            );
            results.add('OK');
          case 'reactivate':
            await s.reactivateWallet(
              ownerId: owner,
              idempotencyKey: key,
              walletId: wallets[c['wallet']]!,
            );
            results.add('OK');
          case 'add_instrument':
            await s.addInstrument(
              ownerId: owner,
              idempotencyKey: key,
              walletId: wallets[c['wallet']]!,
              kind: InstrumentKind.fromCode(c['kind']! as String),
              label: c['label']! as String,
            );
            results.add('OK');
          default:
            throw StateError('opération inconnue : ${c['op']}');
        }
      } on WalletException catch (e) {
        results.add(e.code.code);
      } on AccountingException catch (e) {
        results.add(e.code.code);
      }
    }
    final alerts = {
      for (final a in await s.walletsNeedingReconciliation(owner)) a.wallet.id,
    };
    return {
      'results': results,
      'balances': {
        for (final e in wallets.entries)
          e.key: (await s.balance(await s.wallet(owner, e.value)))
              .toDecimalString(),
      },
      'treasury': (await s.treasury(owner)).toDecimalString(),
      'alerts': [
        for (final e in wallets.entries)
          if (alerts.contains(e.value)) e.key,
      ],
    };
  } finally {
    await db.close();
  }
}

/// Opérations ordinaires (lot 4) : résultats, soldes des portefeuilles,
/// totaux des comptes génériques, dates civiles.
Future<Object?> _runOperations(_Json input) async {
  final db = AppDatabase.inMemory();
  try {
    final ledger = SqliteAccountingLedger(db);
    final wallets = WalletService(
      ledger: ledger,
      budget: SqliteBudgetStore(db),
      repository: SqliteWalletRepository(db),
      unitOfWork: DriftUnitOfWork(db),
    );
    final ops = OperationsService(
      ledger: ledger,
      budget: SqliteBudgetStore(db),
      wallets: wallets,
      repository: SqliteOperationsRepository(db),
      unitOfWork: DriftUnitOfWork(db),
    );
    final owner = await wallets.bootstrap();
    await ops.ensureDefaultCategories(owner);
    final cats = {for (final c in await ops.categories(owner)) c.label: c.id};
    final currency = Currency(input['currency']! as String);
    Money money(Object? v) => Money.parse(v! as String, currency);
    DateTime at(Object? v) => DateTime.fromMillisecondsSinceEpoch(
      int.parse(v! as String),
      isUtc: true,
    );
    final walletIds = <String, String>{};
    final txs = <String, String>{};
    final results = <String>[];
    for (final c in (input['commands']! as List<Object?>).cast<_Json>()) {
      final key = c['key']! as String;
      try {
        switch (c['op']) {
          case 'create_wallet':
            walletIds[c['ref']! as String] = (await wallets.createWallet(
              ownerId: owner,
              idempotencyKey: key,
              label: c['label']! as String,
              type: WalletType.fromCode(c['type']! as String),
              occurredAt: DateTime.utc(2026, 12, 1),
              opening: money(c['opening']),
            )).id;
          case 'income':
            txs[c['ref']! as String] = await ops.recordIncome(
              ownerId: owner,
              idempotencyKey: key,
              walletId: walletIds[c['wallet']]!,
              amount: money(c['amount']),
              occurredAt: at(c['occurred_at_ms']),
              categoryId: cats[c['category']],
              note: c['note'] as String?,
            );
          case 'expense':
            txs[c['ref']! as String] = await ops.recordExpense(
              ownerId: owner,
              idempotencyKey: key,
              walletId: walletIds[c['wallet']]!,
              amount: money(c['amount']),
              fee: money(c['fee']),
              occurredAt: at(c['occurred_at_ms']),
              categoryId: cats[c['category']],
              confirmNegativeBalance: c['confirm_negative'] == true,
            );
          case 'refund':
            txs[c['ref']! as String] = await ops.recordRefund(
              ownerId: owner,
              idempotencyKey: key,
              expenseTransactionId: txs[c['expense']]!,
              walletId: walletIds[c['wallet']]!,
              amount: money(c['amount']),
              occurredAt: at(c['occurred_at_ms']),
            );
          case 'correct':
            txs[c['ref']! as String] = await ops.correct(
              ownerId: owner,
              idempotencyKey: key,
              transactionId: txs[c['target']]!,
              walletId: walletIds[c['wallet']]!,
              amount: money(c['amount']),
              occurredAt: at(c['occurred_at_ms']),
            );
          case 'cancel':
            await ops.cancel(
              ownerId: owner,
              idempotencyKey: key,
              transactionId: txs[c['target']]!,
            );
          default:
            throw StateError('opération inconnue : ${c['op']}');
        }
        results.add('OK');
      } on OperationException catch (e) {
        results.add(e.code.code);
      } on AccountingException catch (e) {
        results.add(e.code.code);
      }
    }
    final generic = await ledger.ensureGenericAccounts(owner, currency);
    Future<String> total(AccountFunction f) async =>
        (await ledger.balanceOf(owner, generic[f]!.id)).toDecimalString();
    final dates = <String, String?>{
      for (final ref in (input['check_dates']! as List<Object?>).cast<String>())
        ref: (await ops.detail(owner, txs[ref]!)).item.occurredOn,
    };
    return {
      'results': results,
      'balances': {
        for (final e in walletIds.entries)
          e.key: (await wallets.balance(await wallets.wallet(owner, e.value)))
              .toDecimalString(),
      },
      'income_total': await total(AccountFunction.generalIncome),
      'expense_total': await total(AccountFunction.generalExpense),
      'fees_total': await total(AccountFunction.fees),
      'occurred_on': dates,
    };
  } finally {
    await db.close();
  }
}

/// Enveloppes et répartition (V0.2 lot 1, ADR-083). Une enveloppe se
/// désigne par son code (`SAVINGS`…) ou, pour une sous-enveloppe, par
/// `SAVINGS/<libellé>` ; `null` désigne la position non affectée ou, selon
/// la commande, le choix par défaut.
Future<Object?> _runEnvelopes(_Json input) => _runBudget(input);

/// Cycle financier (V0.2 lot 2, ADR-084, D-1 à D-4) : mêmes commandes que
/// `envelopes`, plus une horloge réglable (`set_now`), une date par
/// commande (`date`), `close_cycle` et `change_start_day`.
Future<Object?> _runCycles(_Json input) => _runBudget(input, cycles: true);

DateTime _dayAt(String d) {
  final c = CivilDay.parse(d);
  return DateTime.utc(c.year, c.month, c.day, 10);
}

Future<Object?> _runBudget(_Json input, {bool cycles = false}) async {
  final db = AppDatabase.inMemory();
  try {
    var now = DateTime.utc(2026, 12, 2, 10);
    final ledger = SqliteAccountingLedger(db);
    final store = SqliteBudgetStore(db, clock: () => now);
    final wallets = WalletService(
      ledger: ledger,
      budget: store,
      repository: SqliteWalletRepository(db),
      unitOfWork: DriftUnitOfWork(db),
    );
    final ops = OperationsService(
      ledger: ledger,
      budget: store,
      wallets: wallets,
      repository: SqliteOperationsRepository(db),
      unitOfWork: DriftUnitOfWork(db),
    );
    final budget = BudgetService(
      repository: store,
      ledger: ledger,
      wallets: wallets,
      unitOfWork: DriftUnitOfWork(db),
      clock: () => now,
    );
    final cycleService = CycleService(
      cycles: SqliteCycleStore(db),
      budget: store,
      ledger: ledger,
      unitOfWork: DriftUnitOfWork(db),
      clock: () => now,
    );
    final owner = await wallets.bootstrap();
    final currency = Currency(input['currency']! as String);
    Money money(Object? v) => Money.parse(v! as String, currency);
    Money? optMoney(Object? v) => v == null ? null : money(v);
    String name(Envelope e) => e.isMain ? e.code.code : 'SAVINGS/${e.label}';
    Future<String?> env(Object? ref) async {
      if (ref == null) return null;
      for (final e in await store.envelopes(owner)) {
        if (name(e) == ref) return e.id;
      }
      throw StateError('enveloppe inconnue : $ref');
    }

    final walletIds = <String, String>{};
    final txs = <String, String>{};
    final results = <String>[];
    for (final c in (input['commands']! as List<Object?>).cast<_Json>()) {
      final key = c['key'] as String? ?? '';
      final at = c['date'] is String ? _dayAt(c['date']! as String) : now;
      try {
        switch (c['op']) {
          case 'set_now' when cycles:
            now = _dayAt(c['date']! as String);
          case 'close_cycle' when cycles:
            await cycleService.close(
              ownerId: owner,
              idempotencyKey: key,
              cycleStart: CivilDay.parse(c['start']! as String),
              sweeps: [
                for (final w in (c['sweeps']! as List<Object?>).cast<_Json>())
                  (
                    walletId: walletIds[w['wallet']]!,
                    envelopeId: (await env(w['envelope']))!,
                    amountMinor: int.parse(w['amount']! as String),
                  ),
              ],
              overrunCauses: {
                for (final MapEntry(:key, :value)
                    in ((c['causes'] ?? const <String, Object?>{})
                            as Map<String, Object?>)
                        .entries)
                  (await env(key))!: OverrunCause.fromCode(value! as String),
              },
            );
          case 'change_start_day' when cycles:
            await cycleService.changeStartDay(
              ownerId: owner,
              idempotencyKey: key,
              startDay: c['day']! as int,
            );
          case 'create_wallet':
            walletIds[c['ref']! as String] = (await wallets.createWallet(
              ownerId: owner,
              idempotencyKey: key,
              label: c['label']! as String,
              type: WalletType.fromCode(c['type']! as String),
              occurredAt: cycles ? at : DateTime.utc(2026, 12, 1),
              opening: optMoney(c['opening']),
            )).id;
          case 'income':
            txs[c['ref']! as String] = await ops.recordIncome(
              ownerId: owner,
              idempotencyKey: key,
              walletId: walletIds[c['wallet']]!,
              amount: money(c['amount']),
              occurredAt: at,
              earmarkedEnvelopeId: await env(c['earmarked']),
            );
          case 'expense':
            txs[c['ref']! as String] = await ops.recordExpense(
              ownerId: owner,
              idempotencyKey: key,
              walletId: walletIds[c['wallet']]!,
              amount: money(c['amount']),
              fee: optMoney(c['fee']),
              occurredAt: at,
              envelopeId: await env(c['envelope']),
              confirmNegativeBalance: c['confirm_negative'] == true,
              derogationReason: c['derogation'] as String?,
            );
          case 'refund':
            txs[c['ref']! as String] = await ops.recordRefund(
              ownerId: owner,
              idempotencyKey: key,
              expenseTransactionId: txs[c['expense']]!,
              walletId: walletIds[c['wallet']]!,
              amount: money(c['amount']),
              occurredAt: at,
            );
          case 'correct':
            txs[c['ref']! as String] = await ops.correct(
              ownerId: owner,
              idempotencyKey: key,
              transactionId: txs[c['target']]!,
              walletId: walletIds[c['wallet']]!,
              amount: money(c['amount']),
              occurredAt: at,
              envelopeId: await env(c['envelope']),
              derogationReason: c['derogation'] as String?,
            );
          case 'cancel':
            await ops.cancel(
              ownerId: owner,
              idempotencyKey: key,
              transactionId: txs[c['target']]!,
            );
          case 'transfer':
            await wallets.transfer(
              ownerId: owner,
              idempotencyKey: key,
              sourceWalletId: walletIds[c['from']]!,
              destinationWalletId: walletIds[c['to']]!,
              amount: money(c['amount']),
              fee: optMoney(c['fee']),
              feeMode: c['fee_mode'] == 'DEDUCTED_AT_DESTINATION'
                  ? TransferFeeMode.deductedAtDestination
                  : TransferFeeMode.addedAtSource,
              occurredAt: at,
              envelopeId: await env(c['envelope']),
              feeEnvelopeId: await env(c['fee_envelope']),
              confirmNegativeBalance: c['confirm_negative'] == true,
              derogationReason: c['derogation'] as String?,
            );
          case 'fee':
            await wallets.recordFee(
              ownerId: owner,
              idempotencyKey: key,
              walletId: walletIds[c['wallet']]!,
              fee: money(c['fee']),
              occurredAt: at,
              envelopeId: await env(c['envelope']),
              confirmNegativeBalance: c['confirm_negative'] == true,
              derogationReason: c['derogation'] as String?,
            );
          case 'reallocate':
            await budget.reallocate(
              ownerId: owner,
              idempotencyKey: key,
              walletId: walletIds[c['wallet']]!,
              fromEnvelopeId: await env(c['from']),
              toEnvelopeId: await env(c['to']),
              amount: money(c['amount']),
              derogationReason: c['derogation'] as String?,
            );
          case 'change_policy':
            final rules = (c['rules']! as Map<String, Object?>);
            await budget.changePolicy(
              ownerId: owner,
              idempotencyKey: key,
              basisPoints: {
                for (final MapEntry(:key, :value) in rules.entries)
                  (await env(key))!: value! as int,
              },
            );
          default:
            throw StateError('opération inconnue : ${c['op']}');
        }
        results.add('OK');
      } on BudgetException catch (e) {
        results.add(e.code.code);
      } on OperationException catch (e) {
        results.add(e.code.code);
      } on WalletException catch (e) {
        results.add(e.code.code);
      } on AccountingException catch (e) {
        results.add(e.code.code);
      }
    }
    final o = await budget.overview(owner);
    final byId = {for (final b in o.envelopes) b.envelope.id: b.envelope};
    final positions = <String, Map<String, String>>{};
    for (final MapEntry(key: ref, value: id) in walletIds.entries) {
      final p = <String, String>{};
      final u = o.unassigned[id];
      if (u != null && u.minor != BigInt.zero) {
        p['UNASSIGNED'] = u.toDecimalString();
      }
      for (final b in o.envelopes) {
        final v = b.byWallet[id];
        if (v != null && v.minor != BigInt.zero) {
          p[name(byId[b.envelope.id]!)] = v.toDecimalString();
        }
      }
      positions[ref] = p;
    }
    return {
      'results': results,
      'balances': {
        for (final e in walletIds.entries)
          e.key: (await wallets.balance(await wallets.wallet(owner, e.value)))
              .toDecimalString(),
      },
      'positions': positions,
      'savings_total': o.savingsTotal.toDecimalString(),
      'consistent': o.inconsistentWallets.isEmpty,
      if (cycles) ...await _cycleOutput(cycleService, owner, byId, name),
    };
  } finally {
    await db.close();
  }
}

Future<_Json> _cycleOutput(
  CycleService service,
  String owner,
  Map<String, Envelope> byId,
  String Function(Envelope) name,
) async {
  String envName(String? id) => id == null ? 'UNASSIGNED' : name(byId[id]!);
  _Json line(ClosureLine l) => {
    'opening': '${l.opening}',
    'inflows': '${l.inflows}',
    'outflows': '${l.outflows}',
    'closing': '${l.closing}',
    if (l.toSavings != BigInt.zero) 'to_savings': '${l.toSavings}',
    if (l.retained != BigInt.zero) 'retained': '${l.retained}',
    if (l.overrunCause != null) 'cause': l.overrunCause!.code,
  };
  final closures = await service.closures(owner);
  final current = await service.report(owner);
  final closable = await service.closableCycle(owner);
  return {
    'closures': [
      for (final k in closures)
        {
          'cycle': '${k.cycle}',
          'lines': {for (final l in k.lines) envName(l.envelopeId): line(l)},
        },
    ],
    'current': {
      'cycle': '${current.cycle}',
      'late_movements': {for (final f in current.late) f.movementId}.length,
      'tithe_reminder': current.titheReminder,
      'rows': {
        for (final MapEntry(:key, :value) in current.rows.entries)
          envName(key): line(value),
      },
    },
    'closable': closable == null ? null : '$closable',
    'derogations': [
      for (final d in await service.derogations(owner))
        {'amount': '${d.amountMinor}', 'reason': d.reason},
    ],
  };
}
