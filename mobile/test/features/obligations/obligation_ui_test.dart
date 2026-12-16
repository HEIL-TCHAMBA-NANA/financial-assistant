import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/obligations/domain/obligation.dart';
import 'package:financial_assistant/features/obligations/presentation/obligation_detail_screen.dart';
import 'package:financial_assistant/features/obligations/presentation/obligation_form_screen.dart';
import 'package:financial_assistant/features/obligations/presentation/obligations_card.dart';
import 'package:financial_assistant/features/obligations/presentation/obligations_screen.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

import '../../support/wallet_ui_harness.dart';

/// Dettes et prêts : écrans réels sur une base en mémoire. Données fictives.
void main() {
  late WalletUiHarness h;
  late String owner;

  setUp(() async {
    h = WalletUiHarness();
    owner = await h.service.bootstrap();
    await h.service.createWallet(
      ownerId: owner,
      idempotencyKey: 'ui-obl-wallet',
      label: 'Caisse',
      type: WalletType.cash,
      occurredAt: DateTime.now().toUtc(),
      opening: Money(50000, Currency.xaf),
    );
  });
  tearDown(() => h.close());

  Future<void> tap(WidgetTester tester, Finder f) async {
    if (f.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        f,
        200,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await h.settle(tester);
  }

  testWidgets('emprunter, rembourser une partie, tout régler', (tester) async {
    WalletUiHarness.phoneSize(tester);
    await tester.pumpWidget(h.app());
    await h.settle(tester);
    expect(find.textContaining('Je dois'), findsNothing);
    await tap(tester, find.byKey(const Key('dashboard-obligations')));
    await tap(tester, find.byKey(const Key('add-obligation')));
    await tap(tester, find.byKey(const Key('obl-submit')));
    expect(find.textContaining('supérieur à 0'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('obl-name')), 'Awa Fictive');
    await tester.enterText(find.byKey(const Key('obl-amount')), '10000');
    await tap(tester, find.byKey(const Key('obl-wallet')));
    await tap(tester, find.text('Caisse').last);
    await tap(tester, find.byKey(const Key('obl-submit')));
    await tap(tester, find.text('Awa Fictive'));

    await tap(tester, find.byKey(const Key('obl-pay')));
    expect(find.text('Rembourser ma dette'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('obl-amount')), '4000');
    await tester.enterText(find.byKey(const Key('obl-charges')), '100');
    await tap(tester, find.byKey(const Key('obl-wallet')));
    await tap(tester, find.text('Caisse').last);
    await tap(tester, find.byKey(const Key('obl-submit')));
    expect(
      tester.widget<Text>(find.byKey(const Key('obl-remaining'))).data,
      formatMoney(Money(6000, Currency.xaf)),
    );
    expect(find.textContaining('de frais'), findsOneWidget);

    await tap(tester, find.byKey(const Key('obl-pay')));
    await tap(tester, find.byKey(const Key('obl-all')));
    await tap(tester, find.byKey(const Key('obl-wallet')));
    await tap(tester, find.text('Caisse').last);
    await tap(tester, find.byKey(const Key('obl-submit')));
    expect(find.text('Réglé'), findsOneWidget);
    expect(find.byKey(const Key('obl-pay')), findsNothing);
  });

  testWidgets('prêt en retard rappelé sur l\'accueil ; perte puis annulation', (
    tester,
  ) async {
    final now = DateTime.now();
    final past = now.subtract(const Duration(days: 3));
    await h.obligations.create(
      ownerId: owner,
      idempotencyKey: 'ui-obl-loan',
      kind: ObligationKind.receivable,
      counterparty: 'Éric Exemple',
      amount: Money(5000, Currency.xaf),
      occurredAt: now.toUtc(),
      dueOn: CivilDay(past.year, past.month, past.day),
    );
    WalletUiHarness.phoneSize(tester);
    await tester.pumpWidget(h.app());
    await h.settle(tester);
    expect(find.textContaining('1 échéance dépassée'), findsOneWidget);
    await tap(tester, find.byKey(const Key('dashboard-obligations')));
    await tap(tester, find.text('Éric Exemple'));
    await tap(tester, find.byKey(const Key('obl-write-off')));
    await tap(tester, find.text('Passer en perte').last);
    expect(find.text('Passé en perte'), findsOneWidget);
    await tap(tester, find.byTooltip('Annuler l\'opération').first);
    await tap(tester, find.text('Annuler l\'opération').last);
    expect(find.textContaining('Échéance dépassée'), findsOneWidget);
    expect(find.byKey(const Key('obl-write-off')), findsOneWidget);
  });

  testWidgets('petit écran et grands caractères : aucun débordement', (
    tester,
  ) async {
    await h.obligations.create(
      ownerId: owner,
      idempotencyKey: 'ui-obl-long',
      kind: ObligationKind.debt,
      counterparty: 'Association fictive au nom particulièrement long',
      amount: Money(123456789, Currency.xaf),
      occurredAt: DateTime.now().toUtc(),
    );
    final id = (await h.obligations.report(owner)).items.single.id;
    tester.view
      ..physicalSize = const Size(720, 1280)
      ..devicePixelRatio = 2;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    for (final home in [
      const ObligationsScreen(),
      const ObligationFormScreen(),
      ObligationFormScreen(obligationId: id),
      ObligationDetailScreen(obligationId: id),
      const Scaffold(body: SingleChildScrollView(child: ObligationsCard())),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(h.app(home: home));
      await h.settle(tester);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$home');
    }
  });
}
