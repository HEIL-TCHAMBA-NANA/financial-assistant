import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_budget_store.dart';
import 'package:financial_assistant/features/accounting/infrastructure/sqlite_accounting_ledger.dart';
import 'package:financial_assistant/features/wallets/application/wallet_service.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';
import 'package:financial_assistant/features/wallets/infrastructure/sqlite_wallet_repository.dart';

import '../../support/gen.dart';

/// Propriété (TEST-004, TEST-005, INV-005/006/033) : sur des suites
/// aléatoires de transferts (frais au départ ou à l'arrivée) et de frais
/// isolés, la trésorerie diminue exactement du total des frais, et chaque
/// solde égale un modèle indépendant.
void main() {
  test('trésorerie = ouvertures − frais (graine $propertySeed)', () async {
    final gen = Gen(propertySeed);
    for (var run = 0; run < 10; run++) {
      final db = AppDatabase.inMemory();
      try {
        final s = WalletService(
          ledger: SqliteAccountingLedger(db),
          budget: SqliteBudgetStore(db),
          repository: SqliteWalletRepository(db),
          unitOfWork: DriftUnitOfWork(db),
        );
        final owner = await s.bootstrap();
        final when = DateTime.utc(2026, 12, 6);
        final wallets = <Wallet>[];
        final model = <String, int>{};
        var opened = 0;
        for (var i = 0; i < 4; i++) {
          final opening = gen.intInRange(0, 100000);
          final w = await s.createWallet(
            ownerId: owner,
            idempotencyKey: 'p$run-w$i-key',
            label: 'Portefeuille $i',
            type: WalletType.values[i % WalletType.values.length],
            occurredAt: when,
            opening: Money(opening, Currency.xaf),
          );
          wallets.add(w);
          model[w.id] = opening;
          opened += opening;
        }
        var fees = 0;
        for (var step = 0; step < 30; step++) {
          final a = wallets[gen.intInRange(0, 3)];
          final b = wallets[gen.intInRange(0, 3)];
          final fee = gen.intInRange(0, 300);
          if (gen.intInRange(0, 4) == 0) {
            if (fee == 0) continue;
            await s.recordFee(
              ownerId: owner,
              idempotencyKey: 'p$run-s$step-fee',
              walletId: a.id,
              fee: Money(fee, Currency.xaf),
              occurredAt: when,
              confirmNegativeBalance: true,
            );
            model[a.id] = model[a.id]! - fee;
            fees += fee;
            continue;
          }
          if (a.id == b.id) continue;
          final amount = gen.intInRange(fee + 1, 20000);
          final deducted = gen.intInRange(0, 1) == 1;
          await s.transfer(
            ownerId: owner,
            idempotencyKey: 'p$run-s$step-tr',
            sourceWalletId: a.id,
            destinationWalletId: b.id,
            amount: Money(amount, Currency.xaf),
            fee: Money(fee, Currency.xaf),
            feeMode: deducted
                ? TransferFeeMode.deductedAtDestination
                : TransferFeeMode.addedAtSource,
            occurredAt: when,
            confirmNegativeBalance: true,
          );
          model[a.id] = model[a.id]! - (deducted ? amount : amount + fee);
          model[b.id] = model[b.id]! + (deducted ? amount - fee : amount);
          fees += fee;
        }
        for (final w in wallets) {
          expect(
            (await s.balance(w)).minor,
            model[w.id],
            reason: 'graine $propertySeed, exécution $run',
          );
        }
        expect(
          (await s.treasury(owner)).minor,
          BigInt.from(opened - fees),
          reason: 'graine $propertySeed, exécution $run',
        );
      } finally {
        await db.close();
      }
    }
  }, timeout: const Timeout(Duration(minutes: 3)));
}
