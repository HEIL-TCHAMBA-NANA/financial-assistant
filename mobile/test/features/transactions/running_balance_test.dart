import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/transactions/domain/operation.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

import '../../support/gen.dart';
import '../../support/wallet_ui_harness.dart';

/// Solde après chaque opération (ADR-102) : identique, ligne par ligne, au
/// cumul refait ici, avec dates mélangées, annulations, pages et filtres.
void main() {
  test('cumul de l\'historique (graine $propertySeed)', () async {
    final gen = Gen(propertySeed);
    final start = DateTime.utc(2026, 11, 1, 12);
    var now = start;
    final h = WalletUiHarness(clock: () => now, operationsClock: () => now);
    addTearDown(h.db.close);
    Money m(int v) => Money(v, Currency.xaf);
    final owner = await h.service.bootstrap();
    await h.operations.ensureDefaultCategories(owner);
    Future<String> wallet(String label) async => (await h.service.createWallet(
      ownerId: owner,
      idempotencyKey: 'porte-${label.replaceAll(' ', '-')}',
      label: label,
      type: WalletType.cash,
      occurredAt: start,
      opening: m(5000),
    )).id;
    final a = await wallet('Fictif A');
    final b = await wallet('Fictif B');
    now = DateTime.utc(2026, 12, 1, 12);
    for (var i = 0; i < 90; i++) {
      now = now.add(const Duration(seconds: 1));
      // Dates réelles dans le désordre, souvent identiques.
      final at = start.add(Duration(days: gen.intInRange(1, 20)));
      final amount = m(gen.intInRange(1, 900));
      switch (i % 4) {
        case 0:
          await h.operations.recordIncome(
            ownerId: owner,
            idempotencyKey: 'op-cle-$i',
            walletId: a,
            amount: amount,
            occurredAt: at,
          );
        case 1:
          await h.service.transfer(
            ownerId: owner,
            idempotencyKey: 'op-cle-$i',
            sourceWalletId: i % 8 == 1 ? a : b,
            destinationWalletId: i % 8 == 1 ? b : a,
            amount: amount,
            fee: m(5),
            occurredAt: at,
            confirmNegativeBalance: true,
          );
        default:
          final id = await h.operations.recordExpense(
            ownerId: owner,
            idempotencyKey: 'op-cle-$i',
            walletId: i.isEven ? a : b,
            amount: amount,
            occurredAt: at,
            note: i % 3 == 0 ? 'repère' : null,
            confirmNegativeBalance: true,
          );
          if (i % 10 == 2) {
            await h.operations.cancel(
              ownerId: owner,
              idempotencyKey: 'annule-$i',
              transactionId: id,
            );
          }
      }
    }

    Future<List<HistoryItem>> all(HistoryFilter filter, int limit) async {
      final out = <HistoryItem>[];
      HistoryCursor? cursor;
      do {
        final page = await h.operations.history(
          owner,
          filter: filter,
          after: cursor,
          limit: limit,
        );
        out.addAll(page.items);
        cursor = page.next;
      } while (cursor != null);
      return out;
    }

    for (final w in [a, b]) {
      // Référence : mouvements de l'historique complet, sans filtre.
      final expected = <String, BigInt>{};
      var sum = BigInt.zero;
      for (final i in (await all(const HistoryFilter(), 500)).reversed) {
        for (final move in i.movements.where((x) => x.walletId == w)) {
          sum += BigInt.from(move.amount.minor);
          expected[i.transactionId] = sum;
        }
      }
      expect(expected.length, greaterThan(40));
      for (final filter in [
        HistoryFilter(walletId: w),
        HistoryFilter(walletId: w, text: 'repère'),
        HistoryFilter(walletId: w, from: '2026-11-06', to: '2026-11-12'),
      ]) {
        for (final limit in [1, 7, 500]) {
          final items = await all(filter, limit);
          expect(items, isNotEmpty);
          for (final i in items) {
            expect(i.walletBalanceAfter!.minor, expected[i.transactionId]);
          }
        }
      }
      final balance = (await h.service.walletSummaries(owner))
          .firstWhere((s) => s.wallet.id == w)
          .balance;
      expect(sum, BigInt.from(balance.minor));
    }
  });
}
