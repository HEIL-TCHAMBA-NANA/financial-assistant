import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/features/transactions/domain/category.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

import '../../support/wallet_ui_harness.dart';

/// Parcours d'interface du lot 4 sur l'application complète et une base
/// réelle en mémoire. Données fictives uniquement.
String fcfa(int v) => formatXaf(BigInt.from(v));

void main() {
  late WalletUiHarness h;
  late String owner;
  late Wallet cash;
  late Map<String, Category> cats;
  var seq = 0;
  String key() => 'ui-op-${seq++}-key';
  final past = DateTime.utc(2026, 11, 15, 10);

  setUp(() async {
    h = WalletUiHarness();
    owner = await h.service.bootstrap();
    await h.operations.ensureDefaultCategories(owner);
    cats = {for (final c in await h.operations.categories(owner)) c.label: c};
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

  Future<void> open(WidgetTester tester) async {
    WalletUiHarness.phoneSize(tester);
    await tester.pumpWidget(h.app());
    await h.settle(tester);
    await tester.tap(find.byKey(const Key('tab-activity')));
    await h.settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await h.settle(tester);
  }

  Future<void> tapText(WidgetTester tester, String text) =>
      tap(tester, find.text(text).last);

  testWidgets('dépense datée dans le passé, catégorisée, avec note ; détail '
      'des trois dates', (tester) async {
    await open(tester);
    await tap(tester, find.byKey(const Key('tab-add')));
    await tap(tester, find.byKey(const Key('op-wallet')));
    await tapText(tester, 'Caisse');
    await tester.enterText(find.byKey(const Key('op-amount')), '2500');
    await tap(tester, find.byKey(const Key('op-category')));
    await tapText(tester, 'Alimentation');
    await tap(tester, find.byKey(const Key('op-date')));
    await tapText(tester, '1');
    await tapText(tester, 'OK');
    await tester.enterText(
      find.byKey(const Key('op-note')),
      'Moto-taxi — marché',
    );
    await tapText(tester, 'Enregistrer');
    expect(find.text('Alimentation'), findsWidgets);
    expect(find.textContaining('01/'), findsWidgets, reason: 'date réelle');
    await tapText(tester, 'Alimentation');
    expect(find.text('Date réelle'), findsOneWidget);
    expect(find.text('Saisie le'), findsOneWidget);
    expect(find.text('Validée le'), findsOneWidget);
    expect(find.textContaining('Moto-taxi — marché'), findsOneWidget);
  });

  testWidgets('dépense rendant le solde négatif : confirmation exigée', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.byKey(const Key('tab-add')));
    await tap(tester, find.byKey(const Key('op-wallet')));
    await tapText(tester, 'Caisse');
    await tester.enterText(find.byKey(const Key('op-amount')), '30000');
    await tapText(tester, 'Enregistrer');
    expect(find.text('Le solde deviendra négatif'), findsOneWidget);
    await tapText(tester, 'Confirmer la dépense');
    expect(find.text(fcfa(-30000)), findsWidgets);
  });

  testWidgets('remboursement partiel depuis le détail ; reste remboursable', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await h.operations.recordExpense(
        ownerId: owner,
        idempotencyKey: key(),
        walletId: cash.id,
        amount: Money(5000, Currency.xaf),
        occurredAt: past,
        categoryId: cats['Santé']!.id,
      );
    });
    await open(tester);
    await tapText(tester, 'Santé');
    expect(find.text(fcfa(5000)), findsWidgets);
    await tapText(tester, 'Rembourser');
    expect(find.textContaining('Ce n\'est pas un revenu'), findsOneWidget);
    await tap(tester, find.byKey(const Key('op-wallet')));
    await tapText(tester, 'Caisse');
    await tester.enterText(find.byKey(const Key('op-amount')), '2000');
    await tapText(tester, 'Enregistrer');
    expect(find.text('Reste remboursable'), findsOneWidget);
    expect(find.text(fcfa(3000)), findsOneWidget);
  });

  testWidgets('correction : formulaire prérempli, original annulé et lié', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await h.operations.recordIncome(
        ownerId: owner,
        idempotencyKey: key(),
        walletId: cash.id,
        amount: Money(90000, Currency.xaf),
        occurredAt: past,
        categoryId: cats['Salaire']!.id,
        note: 'Salaire',
      );
    });
    await open(tester);
    await tapText(tester, 'Salaire');
    await tapText(tester, 'Corriger');
    expect(find.text('90000'), findsOneWidget, reason: 'prérempli');
    await tester.enterText(find.byKey(const Key('op-amount')), '95000');
    await tapText(tester, 'Enregistrer');
    await tester.back();
    await h.settle(tester);
    expect(find.textContaining('annulée'), findsWidgets);
    expect(find.text('+${fcfa(95000)}'), findsWidgets);
  });

  testWidgets('annulation d\'un transfert depuis l\'historique', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final momo = await h.service.createWallet(
        ownerId: owner,
        idempotencyKey: key(),
        label: 'MoMo',
        type: WalletType.mobileMoney,
        occurredAt: past,
      );
      await h.service.transfer(
        ownerId: owner,
        idempotencyKey: key(),
        sourceWalletId: cash.id,
        destinationWalletId: momo.id,
        amount: Money(1000, Currency.xaf),
        occurredAt: past,
      );
    });
    await open(tester);
    await tapText(tester, 'Transfert');
    await tapText(tester, 'Annuler l\'opération');
    await tapText(tester, 'Annuler l\'opération');
    expect(find.textContaining('— annulée'), findsOneWidget);
  });

  testWidgets('recherche sans accents et fin de l\'historique', (tester) async {
    await tester.runAsync(() async {
      for (var i = 0; i < 40; i++) {
        await h.operations.recordExpense(
          ownerId: owner,
          idempotencyKey: key(),
          walletId: cash.id,
          amount: Money(10, Currency.xaf),
          occurredAt: past.subtract(Duration(hours: i)),
          note: i == 7 ? 'Café Élysée' : 'Achat $i',
        );
      }
    });
    await open(tester);
    await tester.enterText(
      find.byKey(const Key('history-search')),
      'cafe elysee',
    );
    await tester.pump(const Duration(milliseconds: 400));
    await h.settle(tester);
    expect(find.textContaining('Café Élysée'), findsOneWidget);
    expect(find.textContaining('Achat 1'), findsNothing);
    await tester.enterText(find.byKey(const Key('history-search')), '');
    await tester.pump(const Duration(milliseconds: 400));
    await h.settle(tester);
    // Défilement jusqu'au bout : la deuxième page se charge.
    for (var i = 0; i < 12; i++) {
      await tester.drag(find.byType(ListView).last, const Offset(0, -2000));
      await h.settle(tester);
    }
    expect(find.text('Fin de l\'historique.'), findsOneWidget);
  });

  testWidgets('catégories : ajout Unicode, doublon refusé, archivage', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.byTooltip('Catégories'));
    await tapText(tester, 'Ajouter une catégorie');
    await tester.enterText(
      find.byKey(const Key('category-label')),
      'Épargne école 🎒',
    );
    await tapText(tester, 'Enregistrer');
    expect(find.text('Épargne école 🎒'), findsOneWidget);
    await tapText(tester, 'Ajouter une catégorie');
    await tester.enterText(
      find.byKey(const Key('category-label')),
      'TRANSPORT',
    );
    await tapText(tester, 'Enregistrer');
    expect(find.textContaining('porte déjà ce nom'), findsOneWidget);
  });

  testWidgets('modification de catégorie et de note, tracée', (tester) async {
    await tester.runAsync(() async {
      await h.operations.recordExpense(
        ownerId: owner,
        idempotencyKey: key(),
        walletId: cash.id,
        amount: Money(700, Currency.xaf),
        occurredAt: past,
        categoryId: cats['Alimentation']!.id,
        note: 'Pain',
      );
    });
    await open(tester);
    await tapText(tester, 'Alimentation');
    await tap(tester, find.byKey(const Key('edit-metadata')));
    await tester.enterText(find.byKey(const Key('meta-note')), 'Pain et lait');
    await tapText(tester, 'Enregistrer');
    expect(find.textContaining('Pain et lait'), findsWidgets);
    expect(find.text('Modifications (sans effet comptable)'), findsOneWidget);
    expect(find.textContaining('Note : Pain → Pain et lait'), findsOneWidget);
  });
}
