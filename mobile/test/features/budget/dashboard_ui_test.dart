import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

import '../../support/wallet_ui_harness.dart';

/// Tableau de bord minimal (US-082, RM-022, D-5) : concorde avec les
/// registres (AC-082-01). Données fictives.
void main() {
  String fcfa(int v) => formatXaf(BigInt.from(v));

  late WalletUiHarness h;
  late String owner;
  setUp(() async {
    h = WalletUiHarness();
    owner = await h.service.bootstrap();
    await () async {
      final cash = await h.service.createWallet(
        ownerId: owner,
        idempotencyKey: 'dashboard-key-0001',
        label: 'Caisse',
        type: WalletType.cash,
        occurredAt: DateTime.utc(2026, 11, 15, 10),
        opening: Money(20000, Currency.xaf),
      );
      // Répartition standard : 4000 / 3000 / 1000 / 1000 / 1000.
      await h.operations.recordIncome(
        ownerId: owner,
        idempotencyKey: 'dashboard-key-0002',
        walletId: cash.id,
        amount: Money(10000, Currency.xaf),
        occurredAt: DateTime.utc(2026, 11, 16, 10),
      );
      // Dépense sur Help au-delà de sa part : déficit compté.
      final help = (await h.budget.envelopes(owner))
          .firstWhere((e) => e.code == EnvelopeCode.help);
      await h.operations.recordExpense(
        ownerId: owner,
        idempotencyKey: 'dashboard-key-0003',
        walletId: cash.id,
        amount: Money(1500, Currency.xaf),
        occurredAt: DateTime.utc(2026, 11, 17, 10),
        envelopeId: help.id,
      );
    }();
  });
  tearDown(() => h.close());

  testWidgets('trésorerie comptable et disponible courant distingués, '
      'concordants avec les registres', (tester) async {
    WalletUiHarness.phoneSize(tester);
    await tester.pumpWidget(h.app());
    await h.settle(tester);

    // Disponible : 3000 + 1000 + (1000 − 1500) = 3500.
    final available = find.byKey(const Key('dashboard-available'));
    expect(
      find.descendant(of: available, matching: find.text(fcfa(3500))),
      findsOneWidget,
    );
    final split = tester.widget<Text>(find.byKey(const Key('dashboard-split')));
    expect(split.data, contains('Protégé (Savings) ${fcfa(4000)}'));
    expect(split.data, contains('réservé (dîme) ${fcfa(1000)}'));
    expect(split.data, contains('non affecté ${fcfa(20000)}'));
    expect(split.data, contains('trésorerie comptable ${fcfa(28500)}'));

    final o = (await tester.runAsync(() => h.budget.overview(owner)))!;
    final treasury = (await tester.runAsync(() => h.service.treasury(owner)))!;
    expect(o.treasury.minor, treasury.minor, reason: 'AC-082-01');
    expect(
      o.available.minor +
          o.savingsTotal.minor +
          o.tithe.minor +
          o.unassignedTotal.minor,
      treasury.minor,
    );
    expect(find.byKey(const Key('dashboard-cycle')), findsOneWidget);
  });
}
