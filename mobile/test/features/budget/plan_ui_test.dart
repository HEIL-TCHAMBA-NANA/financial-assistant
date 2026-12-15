import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

import '../../support/wallet_ui_harness.dart';

/// Budget du cycle (V0.3 lot 1) sur l'application complète et une base
/// réelle en mémoire. Horloge fixée, données fictives.
void main() {
  late WalletUiHarness h;
  late String owner;
  late Wallet cash;
  final now = DateTime.utc(2026, 11, 20, 10);

  setUp(() async {
    h = WalletUiHarness(clock: () => now);
    owner = await h.service.bootstrap();
    cash = await h.service.createWallet(
      ownerId: owner,
      idempotencyKey: 'ui-plan-wallet',
      label: 'Caisse',
      type: WalletType.cash,
      occurredAt: DateTime.utc(2026, 11, 15, 10),
      opening: Money(20000, Currency.xaf),
    );
  });
  tearDown(() => h.close());

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await h.settle(tester);
  }

  Future<void> scrollTo(WidgetTester tester, Finder f, double delta) async {
    await tester.scrollUntilVisible(
      f,
      delta,
      scrollable: find.byType(Scrollable).first,
    );
    await h.settle(tester);
  }

  Future<void> fill(WidgetTester tester, String amount, String cap) async {
    await tester.enterText(find.byKey(const Key('plan-amount')), amount);
    await tester.enterText(find.byKey(const Key('plan-cap')), cap);
    await tap(tester, find.text('Enregistrer'));
  }

  Future<void> openPlan(WidgetTester tester) async {
    WalletUiHarness.phoneSize(tester);
    await tester.pumpWidget(h.app());
    await h.settle(tester);
    await tap(tester, find.byKey(const Key('dashboard-plan')));
  }

  testWidgets('prévoir une enveloppe et une catégorie ; total par catégorie '
      'trop élevé refusé ; retirer', (tester) async {
    await openPlan(tester);
    expect(find.textContaining('ne déplace pas d\'argent'), findsOneWidget);

    final usage = find.byKey(const Key('plan-Personal Usage'));
    await tap(tester, usage);
    await fill(tester, 'abc', '');
    expect(find.textContaining('montants entiers'), findsOneWidget);
    await fill(tester, '10000', '9000');
    expect(find.textContaining('prévu 10'), findsOneWidget);

    await tap(tester, find.byKey(const Key('plan-add-Personal Usage')));
    await tap(tester, find.byKey(const Key('pick-Transport')));
    await fill(tester, '12000', '');
    expect(find.textContaining('dépasse le montant prévu'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));

    await tap(tester, find.byKey(const Key('plan-add-Personal Usage')));
    await tap(tester, find.byKey(const Key('pick-Transport')));
    await fill(tester, '4000', '');
    final transport = find.byKey(const Key('plan-Personal Usage › Transport'));
    expect(transport, findsOneWidget);

    await tap(tester, usage);
    await tap(tester, find.byKey(const Key('plan-remove')));
    expect(transport, findsNothing);
    expect(find.byKey(const Key('plan-add-Personal Usage')), findsNothing);
  });

  testWidgets('plafond atteint : alerte expliquée sur l\'accueil et dans le '
      'budget ; seuils réglables', (tester) async {
    await openPlan(tester);
    await tap(tester, find.byKey(const Key('plan-Personal Usage')));
    await fill(tester, '1000', '1000');
    await tester.runAsync(
      () => h.operations.recordExpense(
        ownerId: owner,
        idempotencyKey: 'ui-plan-expense',
        walletId: cash.id,
        amount: Money(700, Currency.xaf),
        occurredAt: DateTime.utc(2026, 11, 18, 10),
        confirmNegativeBalance: true,
      ),
    );
    await tap(tester, find.byKey(const Key('plan-thresholds')));
    await tester.enterText(find.byKey(const Key('threshold-warning')), '60');
    await tester.enterText(find.byKey(const Key('threshold-limit')), '70');
    await tap(tester, find.text('Enregistrer'));
    await scrollTo(tester, find.byKey(const Key('alert-Personal Usage')), -200);
    expect(find.byKey(const Key('alert-Personal Usage')), findsOneWidget);
    expect(find.textContaining('plafond atteint (70 %)'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await h.settle(tester);
    expect(
      find.descendant(
        of: find.byKey(const Key('dashboard-plan')),
        matching: find.textContaining('plafond atteint (70 %)'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('cycle suivant : reprendre le dernier budget', (tester) async {
    await openPlan(tester);
    await tap(tester, find.byKey(const Key('plan-Help')));
    await fill(tester, '3000', '');
    await tap(tester, find.text('Suivant'));
    expect(find.textContaining('9 déc. 2026'), findsOneWidget);
    expect(find.textContaining('prévu 3'), findsNothing);
    await scrollTo(tester, find.byKey(const Key('plan-copy')), -200);
    await tap(tester, find.byKey(const Key('plan-copy')));
    await scrollTo(tester, find.byKey(const Key('plan-Help')), 200);
    expect(find.textContaining('prévu 3'), findsOneWidget);
    expect(find.byKey(const Key('plan-copy')), findsNothing);
  });
}
