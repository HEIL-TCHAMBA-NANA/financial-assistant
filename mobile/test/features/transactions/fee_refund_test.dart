import 'package:drift/drift.dart' show Variable;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/accounting/domain/transaction_kind.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/budget/domain/statistics.dart';
import 'package:financial_assistant/features/transactions/domain/category.dart';
import 'package:financial_assistant/features/transactions/domain/operation.dart';
import 'package:financial_assistant/features/transactions/presentation/operation_detail_screen.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

import '../../support/wallet_ui_harness.dart';

Money m(int v) => Money(v, Currency.xaf);
BigInt n(int v) => BigInt.from(v);

Matcher refused(OperationErrorCode code) =>
    throwsA(isA<OperationException>().having((e) => e.code, 'code', code));

/// Remboursement de frais (US-149, AC-149-01, ADR-101). Données fictives.
void main() {
  late WalletUiHarness h;
  late String owner;
  late Wallet cash;
  late Wallet bank;
  var seq = 0;
  String key() => 'fee-key-${(seq++).toString().padLeft(6, '0')}';
  final at = DateTime.now().toUtc();

  Future<Wallet> wallet(String label) => h.service.createWallet(
    ownerId: owner,
    idempotencyKey: key(),
    label: label,
    type: WalletType.cash,
    occurredAt: at,
    opening: m(100000),
  );

  setUp(() async {
    h = WalletUiHarness();
    owner = await h.service.bootstrap();
    await h.operations.ensureDefaultCategories(owner);
    cash = await wallet('Caisse');
    bank = await wallet('Banque');
  });
  tearDown(() => h.close());

  Future<String> transfer({String? feeEnvelopeId, String? envelopeId}) async =>
      (await h.service.transfer(
        ownerId: owner,
        idempotencyKey: key(),
        sourceWalletId: cash.id,
        destinationWalletId: bank.id,
        amount: m(10000),
        fee: m(500),
        occurredAt: at,
        envelopeId: envelopeId,
        feeEnvelopeId: feeEnvelopeId,
      )).transactionId;

  Future<String> expense({int fee = 300, String? category}) =>
      h.operations.recordExpense(
        ownerId: owner,
        idempotencyKey: key(),
        walletId: cash.id,
        amount: m(2000),
        occurredAt: at,
        fee: fee == 0 ? null : m(fee),
        categoryId: category,
      );

  Future<String> refund(String original, int amount, {String? withKey}) =>
      h.operations.recordFeeRefund(
        ownerId: owner,
        idempotencyKey: withKey ?? key(),
        originalTransactionId: original,
        walletId: cash.id,
        amount: m(amount),
        occurredAt: at,
      );

  Future<void> cancel(String id) => h.operations.cancel(
    ownerId: owner,
    idempotencyKey: key(),
    transactionId: id,
  );

  Future<CycleStats> stats() async =>
      (await h.statistics.report(owner)).cycles.last;

  Future<Map<String, int>> account(String id) async => {
    for (final r
        in await h.db
            .customSelect(
              'SELECT a.function AS f, '
              "sum(CASE p.side WHEN 'DEBIT' THEN p.amount_minor "
              'ELSE -p.amount_minor END) AS n FROM postings p '
              'JOIN journal_entries e ON e.id = p.entry_id '
              'JOIN accounts a ON a.id = p.account_id '
              'WHERE e.transaction_id = ? GROUP BY a.function',
              variables: [Variable(id)],
            )
            .get())
      r.read<String>('f'): r.read<int>('n'),
  };

  Future<String?> envelopeOf(String id) async =>
      (await h.db
              .customSelect(
                'SELECT l.envelope_id AS e FROM budget_lines l '
                'JOIN budget_movements m ON m.id = l.movement_id '
                'WHERE m.transaction_id = ?',
                variables: [Variable(id)],
              )
              .getSingle())
          .read<String?>('e');

  test('AC-149-01 : diminue FEES, lié à l\'origine, aucun revenu', () async {
    final origin = await transfer();
    final id = await refund(origin, 200);
    expect(await account(id), {'WALLET': 200, 'FEES': -200});
    final item = (await h.operations.detail(owner, id)).item;
    expect(item.kind, TransactionKind.feeRefund);
    expect(item.refundOf, origin);
    final s = await stats();
    expect(s.income, BigInt.zero);
    expect(s.byCategory, {const FeeSpending(): n(300)});
    final d = await h.operations.detail(owner, origin);
    expect(d.fees, m(500));
    expect(d.feesRemaining, m(300));
    expect(d.feeRefunds.single.transactionId, id);
  });

  test('plafond : frais d\'origine moins remboursements actifs', () async {
    final origin = await transfer();
    final first = await refund(origin, 400);
    await expectLater(
      refund(origin, 101),
      refused(OperationErrorCode.refundExceedsRemaining),
    );
    await refund(origin, 100);
    await cancel(first);
    await refund(origin, 400);
    await expectLater(
      refund(origin, 1),
      refused(OperationErrorCode.refundExceedsRemaining),
    );
  });

  test('plafond aussi tenu par la base, sans le service', () async {
    final origin = await transfer();
    final id = await refund(origin, 500);
    final other = await expense(fee: 600);
    final otherRefund = await refund(other, 600);
    await expectLater(
      h.db.customStatement(
        'INSERT INTO fee_refunds (transaction_id, owner_id, refund_of) '
        'VALUES (?, ?, ?)',
        [origin, owner, other],
      ),
      throwsA(predicate((e) => '$e'.contains('FEE_REFUND_INVALID'))),
    );
    await expectLater(
      h.db.customStatement(
        "UPDATE transactions SET status = 'REVERSED', reversed_at = 1 "
        'WHERE id = ?',
        [origin],
      ),
      throwsA(predicate((e) => '$e'.contains('HAS_ACTIVE_REFUNDS'))),
    );
    for (final sql in [
      "UPDATE fee_refunds SET refund_of = '$other' "
          "WHERE transaction_id = '$id'",
      "DELETE FROM fee_refunds WHERE transaction_id = '$otherRefund'",
    ]) {
      await expectLater(
        h.db.customStatement(sql),
        throwsA(predicate((e) => '$e'.contains('EVENT_IMMUTABLE'))),
      );
    }
  });

  test(
    'origines refusées : sans frais, revenu, annulée, remboursement',
    () async {
      final noFee = await expense(fee: 0);
      final income = await h.operations.recordIncome(
        ownerId: owner,
        idempotencyKey: key(),
        walletId: cash.id,
        amount: m(1000),
        occurredAt: at,
      );
      final cancelled = await transfer();
      await cancel(cancelled);
      final alreadyRefund = await refund(await transfer(), 10);
      for (final id in [noFee, income, cancelled, alreadyRefund, 'inconnu']) {
        await expectLater(
          refund(id, 10),
          refused(OperationErrorCode.refundTargetInvalid),
          reason: id,
        );
      }
    },
  );

  test('frais isolés remboursables ; rejeu sans double effet', () async {
    final fee = (await h.service.recordFee(
      ownerId: owner,
      idempotencyKey: key(),
      walletId: cash.id,
      fee: m(250),
      occurredAt: at,
    )).transactionId;
    final k = key();
    final id = await refund(fee, 250, withKey: k);
    expect(await refund(fee, 250, withKey: k), id);
    expect((await h.service.balance(cash)).minor, 100000);
    await expectLater(
      refund(fee, 249, withKey: k),
      refused(OperationErrorCode.idempotencyConflict),
    );
  });

  test('origine protégée tant que le remboursement est actif', () async {
    final origin = await expense();
    final id = await refund(origin, 300);
    await expectLater(
      cancel(origin),
      refused(OperationErrorCode.hasActiveRefunds),
    );
    await expectLater(
      h.operations.correct(
        ownerId: owner,
        idempotencyKey: key(),
        transactionId: origin,
        walletId: cash.id,
        amount: m(1),
        occurredAt: at,
      ),
      refused(OperationErrorCode.hasActiveRefunds),
    );
    await cancel(id);
    await cancel(origin);
    expect((await h.service.balance(cash)).minor, 100000);
    expect((await stats()).expenses, BigInt.zero);
  });

  test('dépense classée : le remboursement suit sa catégorie', () async {
    final food = (await h.operations.categories(owner))
        .firstWhere((c) => c.kind == CategoryKind.expense);
    await refund(await expense(category: food.id), 300);
    expect((await stats()).byCategory, {CategorySpending(food.id): n(2000)});
  });

  test('l\'argent revient à l\'enveloppe qui a payé les frais', () async {
    final envelopes = await h.service.envelopes(owner);
    String id(EnvelopeCode c) => envelopes.firstWhere((e) => e.code == c).id;
    final help = id(EnvelopeCode.help);
    final origin = await transfer(
      envelopeId: id(EnvelopeCode.personalUsage),
      feeEnvelopeId: help,
    );
    expect(await envelopeOf(await refund(origin, 500)), help);
    final spent = await expense();
    expect(
      await envelopeOf(await refund(spent, 300)),
      id(EnvelopeCode.personalUsage),
    );
  });

  testWidgets('parcours : détail, formulaire, reste remboursable', (
    tester,
  ) async {
    WalletUiHarness.phoneSize(tester);
    late String origin;
    await tester.runAsync(() async => origin = await transfer());
    await tester.pumpWidget(h.app());
    await h.settle(tester);
    await tester.tap(find.byKey(const Key('tab-activity')));
    await h.settle(tester);
    await tester.tap(find.text('Transfert').first);
    await h.settle(tester);
    expect(find.byType(OperationDetailScreen), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('refund-fees')), 200);
    await tester.tap(find.byKey(const Key('refund-fees')));
    await h.settle(tester);
    expect(find.text('Remboursement de frais'), findsOneWidget);
    expect(find.byKey(const Key('op-category')), findsNothing);
    // Le portefeuille qui avait payé est déjà proposé.
    expect(
      find.descendant(
        of: find.byKey(const Key('op-wallet')),
        matching: find.text('Caisse'),
      ),
      findsOneWidget,
    );
    await tester.enterText(find.byKey(const Key('op-amount')), '500');
    await tester.tap(find.text('Enregistrer'));
    await h.settle(tester);
    expect(find.byKey(const Key('refund-fees')), findsNothing);
    await tester.runAsync(() async {
      final d = await h.operations.detail(owner, origin);
      expect(d.feesRemaining, m(0));
    });
  });
}
