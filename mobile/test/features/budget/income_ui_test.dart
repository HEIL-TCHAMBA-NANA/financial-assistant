import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/income.dart';
import 'package:financial_assistant/features/budget/presentation/income_screen.dart';
import 'package:financial_assistant/features/budget/presentation/income_source_screen.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

import '../../support/wallet_ui_harness.dart';

/// Revenus et prévisions (V0.3 lot 2) : écrans réels sur une base en
/// mémoire. Données fictives.
void main() {
  late WalletUiHarness h;
  late String owner;
  late String income;

  setUp(() async {
    h = WalletUiHarness();
    owner = await h.service.bootstrap();
    final cash = await h.service.createWallet(
      ownerId: owner,
      idempotencyKey: 'ui-income-wallet',
      label: 'Caisse',
      type: WalletType.cash,
      occurredAt: DateTime.now().toUtc(),
    );
    income = await h.operations.recordIncome(
      ownerId: owner,
      idempotencyKey: 'ui-income-real',
      walletId: cash.id,
      amount: Money(10000, Currency.xaf),
      occurredAt: DateTime.now().toUtc(),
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

  testWidgets('source saisonnière, revenu attendu, puis reçu', (tester) async {
    WalletUiHarness.phoneSize(tester);
    await tester.pumpWidget(h.app());
    await h.settle(tester);
    await tap(tester, find.byKey(const Key('dashboard-cycle')));
    await tap(tester, find.byKey(const Key('open-income')));
    expect(find.text('Indéterminé'), findsWidgets);
    expect(find.text('Ajoutez d\'abord une source'), findsOneWidget);

    await tap(tester, find.byKey(const Key('add-source')));
    await tester.enterText(find.byKey(const Key('source-label')), 'Cours');
    await tap(tester, find.byKey(const Key('source-nature')));
    await tap(tester, find.text('Saisonnier').last);
    expect(find.text('septembre'), findsOneWidget);
    expect(find.text('mai'), findsOneWidget);
    await tap(tester, find.text('Enregistrer'));
    expect(
      find.textContaining('Saisonnier, de septembre à mai'),
      findsOneWidget,
    );

    await tap(tester, find.byKey(const Key('add-expected')));
    await tap(tester, find.text('Enregistrer'));
    expect(find.text('Saisissez un nombre entier positif.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('expected-amount')), '60000');
    await tap(tester, find.text('Enregistrer'));
    expect(find.textContaining('Cours · 60'), findsOneWidget);

    await tap(tester, find.byTooltip('Actions').first);
    await tap(tester, find.text('Reçu'));
    await tap(tester, find.byKey(Key('income-$income')));
    expect(find.text('Attendus déjà reçus'), findsOneWidget);
    expect(find.textContaining('écart −50'), findsOneWidget);
  });

  testWidgets('choisir la source d\'un revenu enregistré', (tester) async {
    await h.incomes.saveSource(
      ownerId: owner,
      idempotencyKey: 'ui-income-source',
      label: 'Salaire',
      nature: IncomeNature.regular,
    );
    WalletUiHarness.phoneSize(tester);
    await tester.pumpWidget(
      h.app(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => IncomeSourceScreen(transactionId: income),
              ),
            ),
            child: const Text('ouvrir'),
          ),
        ),
      ),
    );
    await h.settle(tester);
    await tap(tester, find.text('ouvrir'));
    await tap(tester, find.byKey(const Key('choose-Salaire')));
    final chosen = await tester.runAsync(
      () => h.incomes.incomeSource(owner, income),
    );
    expect(chosen!.sourceId, isNotNull);
  });

  testWidgets('téléphone étroit et grands caractères : aucun débordement', (
    tester,
  ) async {
    final source = await h.incomes.saveSource(
      ownerId: owner,
      idempotencyKey: 'ui-income-source',
      label: 'Développement informatique pour des clients réguliers',
      nature: IncomeNature.seasonal,
      season: const Season(9, 5),
    );
    final year = DateTime.now().year + 1;
    await h.incomes.saveExpected(
      ownerId: owner,
      idempotencyKey: 'ui-income-expected',
      sourceId: source,
      amountMinor: 999999999999,
      expectedOn: CivilDay(year, 7, 1),
    );
    tester.view
      ..physicalSize = const Size(720, 1280)
      ..devicePixelRatio = 2;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(h.app(home: const IncomeScreen()));
    await h.settle(tester);
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.byKey(const Key('add-source')), 200);
    expect(tester.takeException(), isNull);
  });
}
