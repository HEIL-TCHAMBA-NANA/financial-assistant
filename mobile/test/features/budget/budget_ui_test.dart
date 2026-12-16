import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/budget/presentation/policy_screen.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

import '../../support/wallet_ui_harness.dart';

/// Parcours d'interface de V0.2 lot 1 (enveloppes) sur l'application
/// complète et une base réelle en mémoire. Données fictives uniquement.
String fcfa(int v) => formatXaf(BigInt.from(v));

void main() {
  late WalletUiHarness h;
  late String owner;
  late Wallet cash;
  var seq = 0;
  String key() => 'ui-budget-${seq++}-key';
  final past = DateTime.utc(2026, 11, 15, 10);

  setUp(() async {
    h = WalletUiHarness();
    owner = await h.service.bootstrap();
    cash = await h.service.createWallet(
      ownerId: owner,
      idempotencyKey: key(),
      label: 'Caisse',
      type: WalletType.cash,
      occurredAt: past,
      opening: Money(20000, Currency.xaf),
    );
  });
  tearDown(() => h.close());

  Future<Map<EnvelopeCode, int>> totals() async {
    final o = await h.budget.overview(owner);
    return {
      for (final b in o.envelopes)
        if (b.envelope.isMain) b.envelope.code: b.total.minor.toInt(),
    };
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await h.settle(tester);
  }

  Future<void> tapText(WidgetTester tester, String text) =>
      tap(tester, find.text(text).last);

  Future<void> openTab(WidgetTester tester, String tab) async {
    WalletUiHarness.phoneSize(tester);
    await tester.pumpWidget(h.app());
    await h.settle(tester);
    if (tab == 'Enveloppes') {
      await tester.tap(find.byKey(const Key('tab-planning')));
      await h.settle(tester);
    }
    await tester.tap(find.text(tab).last);
    await h.settle(tester);
  }

  testWidgets('onglet Enveloppes : solde existant non affecté, réaffectation '
      'vers Savings', (tester) async {
    await openTab(tester, 'Enveloppes');
    expect(find.text('Non affecté'), findsOneWidget);
    expect(find.text(fcfa(20000)), findsWidgets);
    expect(find.text('Savings'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Tithe'), 200);
    expect(find.text('Personal Usage'), findsOneWidget);

    await tap(tester, find.byKey(const Key('open-reallocate')));
    await tap(tester, find.byKey(const Key('realloc-wallet')));
    await tapText(tester, 'Caisse');
    await tap(tester, find.byKey(ValueKey('realloc-to-${cash.id}')));
    await tap(tester, find.textContaining('Savings (').last);
    await tester.enterText(find.byKey(const Key('realloc-amount')), '8000');
    await tap(tester, find.byKey(const Key('realloc-submit')));

    expect(find.text('Réaffectation enregistrée.'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Non affecté'), -200);
    expect(find.text(fcfa(12000)), findsWidgets, reason: 'reste non affecté');
    final t = await tester.runAsync(totals);
    expect(t![EnvelopeCode.savings], 8000);
    final o = await tester.runAsync(() => h.budget.overview(owner));
    expect(o!.inconsistentWallets, isEmpty);
  });

  testWidgets('revenu : répartition standard puis fonds affectés ; dépense '
      'sur une enveloppe choisie', (tester) async {
    await openTab(tester, 'Activité');
    await tap(tester, find.byKey(const Key('tab-add')));
    await tapText(tester, 'Revenu');
    await tap(tester, find.byKey(const Key('op-wallet')));
    await tapText(tester, 'Caisse');
    await tester.enterText(find.byKey(const Key('op-amount')), '10000');
    expect(find.text('Répartition standard'), findsOneWidget);
    await tapText(tester, 'Enregistrer');
    var t = await tester.runAsync(totals);
    expect(t![EnvelopeCode.savings], 4000);
    expect(t[EnvelopeCode.personalUsage], 3000);
    expect(t[EnvelopeCode.tithe], 1000);

    await tap(tester, find.byKey(const Key('tab-add')));
    await tapText(tester, 'Revenu');
    await tap(tester, find.byKey(const Key('op-wallet')));
    await tapText(tester, 'Caisse');
    await tester.enterText(find.byKey(const Key('op-amount')), '5000');
    await tapText(tester, 'Fonds affectés');
    await tapText(tester, 'Enregistrer');
    expect(
      find.text('Choisissez l\'enveloppe des fonds affectés.'),
      findsOneWidget,
    );
    await tap(tester, find.byKey(const Key('op-envelope')));
    await tapText(tester, 'Help');
    await tapText(tester, 'Enregistrer');
    t = await tester.runAsync(totals);
    expect(t![EnvelopeCode.help], 1000 + 5000);

    await tap(tester, find.byKey(const Key('tab-add')));
    await tap(tester, find.byKey(const Key('op-wallet')));
    await tapText(tester, 'Caisse');
    await tester.enterText(find.byKey(const Key('op-amount')), '700');
    expect(find.text('Personal Usage (par défaut)'), findsOneWidget);
    await tap(tester, find.byKey(const Key('op-envelope')));
    await tapText(tester, 'Tithe');
    await tapText(tester, 'Enregistrer');
    t = await tester.runAsync(totals);
    expect(t![EnvelopeCode.tithe], 1000 - 700);
    expect(t[EnvelopeCode.personalUsage], 3000);
  });

  testWidgets('politique : total contrôlé, nouvelle version non rétroactive', (
    tester,
  ) async {
    await openTab(tester, 'Enveloppes');
    await tap(tester, find.byKey(const Key('open-policy')));
    expect(find.textContaining('Version 1 en vigueur'), findsOneWidget);
    expect(find.text('Total : 100 %'), findsOneWidget);
    expect(
      find.text('Compensation cumulative des arrondis'),
      findsOneWidget,
      reason: 'affichée, désactivée en attente de validation',
    );

    await tester.enterText(find.byKey(const Key('policy-SAVINGS')), '50');
    await tester.pumpAndSettle();
    expect(find.text('Total : 110 %'), findsOneWidget);
    await tap(tester, find.byKey(const Key('policy-submit')));
    expect(find.textContaining('le total doit faire 100 %'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('policy-PERSONAL_USAGE')),
      '20',
    );
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(const Key('policy-submit')));
    await tapText(tester, 'Enregistrer');
    expect(find.text('Nouvelle version enregistrée.'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('policy-version')),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Version 2 en vigueur'), findsOneWidget);
    final active = await tester.runAsync(() => h.budget.activePolicy(owner));
    expect(active!.version, 2);
    expect(active.rules.first.basisPoints, 5000);
  });

  testWidgets('Savings : ajout, archivage refusé si non vide, archivage '
      'd\'une sous-enveloppe vide', (tester) async {
    final transition = (await h.budget.envelopes(owner))
        .firstWhere((e) => e.label == 'Transition');
    await h.budget.reallocate(
      ownerId: owner,
      idempotencyKey: key(),
      walletId: cash.id,
      fromEnvelopeId: null,
      toEnvelopeId: transition.id,
      amount: Money(1500, Currency.xaf),
    );
    await openTab(tester, 'Enveloppes');
    await tapText(tester, 'Savings');
    expect(find.text(fcfa(1500)), findsWidgets, reason: 'Savings au total');
    await tap(tester, find.byKey(const Key('archive-Transition')));
    expect(find.textContaining('contient encore de l\'argent'), findsOneWidget);
    expect(find.text('Transition (archivée)'), findsNothing);
    await tap(tester, find.byKey(const Key('add-sub-envelope')));
    await tester.enterText(find.byKey(const Key('envelope-label')), 'Voyage');
    await tapText(tester, 'Enregistrer');
    expect(find.text('Sous-enveloppe ajoutée.'), findsOneWidget);
    expect(find.text('Voyage'), findsOneWidget);
    await tap(tester, find.byKey(const Key('archive-Voyage')));
    expect(find.text('Sous-enveloppe archivée.'), findsOneWidget);
    expect(find.text('Voyage (archivée)'), findsOneWidget);
  });

  test('pourcentages : saisie sans virgule flottante', () {
    expect(parsePercentToBasisPoints('40'), 4000);
    expect(parsePercentToBasisPoints('12,5'), 1250);
    expect(parsePercentToBasisPoints('33.33'), 3333);
    expect(parsePercentToBasisPoints('0'), 0);
    expect(parsePercentToBasisPoints('100'), 10000);
    expect(parsePercentToBasisPoints('100,01'), isNull);
    expect(parsePercentToBasisPoints('1.234'), isNull);
    expect(parsePercentToBasisPoints('-5'), isNull);
    expect(parsePercentToBasisPoints(''), isNull);
    expect(formatBasisPoints(4000), '40 %');
    expect(formatBasisPoints(1250), '12,5 %');
    expect(formatBasisPoints(3333), '33,33 %');
    expect(formatBasisPoints(5), '0,05 %');
  });
}
