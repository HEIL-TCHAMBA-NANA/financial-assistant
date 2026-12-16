import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/accounting/domain/account.dart';
import 'package:financial_assistant/features/accounting/domain/commands.dart';
import 'package:financial_assistant/features/accounting/infrastructure/sqlite_accounting_ledger.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';
import 'package:financial_assistant/core/ui/format.dart';

import '../../support/wallet_ui_harness.dart';

/// Parcours d'interface du lot 3 sur l'application complète et une base
/// réelle en mémoire. Données fictives uniquement.
final when = DateTime.utc(2026, 12, 6, 9);
String fcfa(int v) => formatXaf(BigInt.from(v));

void main() {
  late WalletUiHarness h;
  late String owner;
  var seq = 0;
  String key() => 'ui-test-${seq++}-key';

  setUp(() async {
    h = WalletUiHarness();
    owner = await h.service.bootstrap();
  });
  tearDown(() => h.close());

  Future<Wallet> seed(String label, int opening, {WalletType? type}) =>
      h.service.createWallet(
        ownerId: owner,
        idempotencyKey: key(),
        label: label,
        type: type ?? WalletType.cash,
        occurredAt: when,
        opening: Money(opening, Currency.xaf),
      );

  Future<void> open(WidgetTester tester) async {
    WalletUiHarness.phoneSize(tester);
    await tester.pumpWidget(h.app());
    await h.settle(tester);
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    if (find.text(text).evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        find.text(text),
        200,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await tester.ensureVisible(find.text(text).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(text).last);
    await h.settle(tester);
  }

  testWidgets('création : libellé Unicode et ouverture, affichés en FCFA', (
    tester,
  ) async {
    await open(tester);
    await tapText(tester, 'Nouveau portefeuille');
    await tester.enterText(find.byKey(const Key('wallet-label')), 'Épargne 💰');
    await tester.enterText(find.byKey(const Key('wallet-opening')), '40 000');
    await tapText(tester, 'Créer le portefeuille');
    expect(find.text('Trésorerie'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Épargne 💰'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Épargne 💰'), findsOneWidget);
    expect(find.text(fcfa(40000)), findsWidgets);
  });

  testWidgets('création : libellé vide refusé avec un message clair', (
    tester,
  ) async {
    await open(tester);
    await tapText(tester, 'Nouveau portefeuille');
    await tester.enterText(find.byKey(const Key('wallet-opening')), '12,5');
    await tapText(tester, 'Créer le portefeuille');
    expect(find.textContaining('Nombre entier de FCFA'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('wallet-opening')), '');
    await tapText(tester, 'Créer le portefeuille');
    expect(find.textContaining('de 1 à 60 caractères'), findsOneWidget);
    expect(await h.service.walletSummaries(owner), isEmpty);
  });

  testWidgets('transfert rendant la source négative : confirmation, puis '
      'alerte de rapprochement', (tester) async {
    await seed('Caisse', 1000);
    await seed('MoMo', 0, type: WalletType.mobileMoney);
    await open(tester);
    // La liste est sous les cartes d'accueil : on la fait défiler.
    await tester.scrollUntilVisible(
      find.text('MoMo'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tapText(tester, 'MoMo');
    await tapText(tester, 'Transfert / frais');
    await tester.tap(find.byKey(const Key('transfer-destination')));
    await h.settle(tester);
    await tapText(tester, 'Caisse');
    await tester.enterText(find.byKey(const Key('move-amount')), '500');
    await tester.enterText(find.byKey(const Key('move-fee')), '25');
    await h.settle(tester);
    expect(find.textContaining('Débité : ${fcfa(525)}'), findsOneWidget);
    await tapText(tester, 'Enregistrer');
    expect(find.text('Le solde deviendra négatif'), findsOneWidget);
    await tapText(tester, 'Confirmer l\'opération');
    // Retour au détail : solde négatif signalé, aucune correction.
    expect(find.text(fcfa(-525)), findsWidgets);
    expect(find.textContaining('rapprochement est nécessaire'), findsOneWidget);
    await tester.back();
    await h.settle(tester);
    expect(find.text('« MoMo » est négatif'), findsOneWidget);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 1000));
    await tester.pumpAndSettle();
    expect(find.text(fcfa(1000 - 25)), findsWidgets, reason: 'trésorerie');
  });

  testWidgets('rapprochement : cause recherchée exigée, ajustement confirmé', (
    tester,
  ) async {
    await seed('Caisse', 10000);
    await open(tester);
    await tapText(tester, 'Caisse');
    await tapText(tester, 'Rapprocher');
    await tester.enterText(find.byKey(const Key('observed-amount')), '9200');
    await tapText(tester, 'Comparer');
    expect(find.text(fcfa(-800)), findsOneWidget);
    final adjust = find.widgetWithText(FilledButton, 'Demander l\'ajustement');
    await tester.ensureVisible(adjust);
    expect(tester.widget<FilledButton>(adjust).onPressed, isNull);
    await tester.ensureVisible(find.byKey(const Key('cause-reviewed')));
    await tester.tap(find.byKey(const Key('cause-reviewed')));
    await h.settle(tester);
    await tester.tap(find.byKey(const Key('adjust-reason')));
    await h.settle(tester);
    await tapText(tester, 'Erreur de comptage');
    await tapText(tester, 'Demander l\'ajustement');
    expect(find.text('Confirmer l\'ajustement'), findsOneWidget);
    await tapText(tester, 'Ajuster');
    expect(find.text(fcfa(9200)), findsWidgets);
    expect(find.text('Ajustement de rapprochement (perte)'), findsOneWidget);
  });

  testWidgets('contrôle devenu obsolète : ajustement refusé avec explication', (
    tester,
  ) async {
    final cash = await seed('Caisse', 10000);
    final momo = await seed('MoMo', 0);
    await open(tester);
    await tapText(tester, 'Caisse');
    await tapText(tester, 'Rapprocher');
    await tester.enterText(find.byKey(const Key('observed-amount')), '9000');
    await tapText(tester, 'Comparer');
    // Une écriture touche la caisse pendant que l'écran est ouvert.
    await tester.runAsync(
      () => h.service.transfer(
        ownerId: owner,
        idempotencyKey: key(),
        sourceWalletId: cash.id,
        destinationWalletId: momo.id,
        amount: Money(1, Currency.xaf),
        occurredAt: when,
      ),
    );
    await tester.tap(find.byKey(const Key('cause-reviewed')));
    await h.settle(tester);
    await tester.tap(find.byKey(const Key('adjust-reason')));
    await h.settle(tester);
    await tapText(tester, 'Autre motif');
    await tapText(tester, 'Demander l\'ajustement');
    await tapText(tester, 'Ajuster');
    expect(find.textContaining('a changé depuis ce contrôle'), findsOneWidget);
  });

  testWidgets('archivage à solde nul, puis réactivation tracée', (
    tester,
  ) async {
    await seed('Ancienne caisse', 0);
    await open(tester);
    await tapText(tester, 'Ancienne caisse');
    await tester.tap(find.byKey(const Key('wallet-menu')));
    await h.settle(tester);
    await tapText(tester, 'Archiver');
    await tapText(tester, 'Archiver');
    expect(find.text('Archivé'), findsWidgets);
    await tester.back();
    await h.settle(tester);
    expect(find.text('Ancienne caisse'), findsNothing);
    await tester.tap(find.byTooltip('Portefeuilles archivés'));
    await h.settle(tester);
    expect(find.text('Ancienne caisse'), findsOneWidget);
    await tapText(tester, 'Réactiver');
    await tapText(tester, 'Réactiver');
    expect(find.text('Aucun portefeuille archivé.'), findsOneWidget);
  });

  testWidgets('renommage : nom changé, solde inchangé, ancien nom tracé', (
    tester,
  ) async {
    await seed('Caisse', 2500);
    await open(tester);
    await tapText(tester, 'Caisse');
    await tester.tap(find.byKey(const Key('wallet-menu')));
    await h.settle(tester);
    await tapText(tester, 'Renommer');
    expect(find.widgetWithText(TextField, 'Caisse'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('prompt-text')), 'Caisse');
    await tapText(tester, 'Renommer');
    expect(find.text('Ce portefeuille porte déjà ce nom.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('wallet-menu')));
    await h.settle(tester);
    await tapText(tester, 'Renommer');
    await tester.enterText(
      find.byKey(const Key('prompt-text')),
      'Caisse maison',
    );
    await tapText(tester, 'Renommer');
    expect(find.text('Caisse maison'), findsWidgets);
    expect(find.text(fcfa(2500)), findsWidgets);
    expect(
      find.text('Renommé : « Caisse » → « Caisse maison »'),
      findsOneWidget,
    );
  });

  testWidgets('archivage refusé si le solde n\'est pas nul', (tester) async {
    await seed('Caisse', 500);
    await open(tester);
    await tapText(tester, 'Caisse');
    await tester.tap(find.byKey(const Key('wallet-menu')));
    await h.settle(tester);
    await tapText(tester, 'Archiver');
    await tapText(tester, 'Archiver');
    expect(find.textContaining('Le solde doit être nul'), findsOneWidget);
  });

  testWidgets('carte liée : ajoutée sans numéro, trésorerie inchangée', (
    tester,
  ) async {
    await seed('MoMo', 20000, type: WalletType.mobileMoney);
    await open(tester);
    await tapText(tester, 'MoMo');
    await tapText(tester, 'Cartes liées (0)');
    await tester.tap(find.byTooltip('Ajouter une carte liée'));
    await h.settle(tester);
    expect(find.textContaining('Aucun numéro de carte'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('instrument-label')),
      'Carte virtuelle',
    );
    await tapText(tester, 'Ajouter');
    expect(find.text('Carte virtuelle'), findsOneWidget);
    expect(
      (await tester.runAsync(() => h.service.treasury(owner)))!.minor,
      BigInt.from(20000),
    );
  });

  testWidgets('correction du solde d\'ouverture par contre-passation', (
    tester,
  ) async {
    await seed('Caisse', 40000);
    await open(tester);
    await tapText(tester, 'Caisse');
    await tester.tap(find.byKey(const Key('wallet-menu')));
    await h.settle(tester);
    await tapText(tester, 'Corriger le solde d\'ouverture');
    await tapText(tester, 'Annuler l\'ouverture');
    expect(find.text('Contre-passation'), findsOneWidget);
    await tester.tap(find.byKey(const Key('wallet-menu')));
    await h.settle(tester);
    await tapText(tester, 'Saisir le solde d\'ouverture');
    await tester.enterText(find.byKey(const Key('prompt-amount')), '45000');
    await tapText(tester, 'Enregistrer');
    expect(find.text(fcfa(45000)), findsWidgets);
  });

  testWidgets('compte hérité sans portefeuille : signalé avec son solde', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final ledger = SqliteAccountingLedger(h.db);
      final orphan = await ledger.openAccount(
        ownerId: owner,
        function: AccountFunction.wallet,
        currency: Currency.xaf,
      );
      final income = (await ledger.ensureGenericAccounts(
        owner,
        Currency.xaf,
      ))[AccountFunction.generalIncome]!;
      await ledger.post(
        PostEntryCommand(
          ownerId: owner,
          idempotencyKey: 'orphan-ui-1',
          occurredAt: when,
          currency: Currency.xaf,
          lines: [
            PostingLine(
              accountId: orphan.id,
              side: PostingSide.debit,
              amount: Money(7500, Currency.xaf),
            ),
            PostingLine(
              accountId: income.id,
              side: PostingSide.credit,
              amount: Money(7500, Currency.xaf),
            ),
          ],
        ),
      );
    });
    await open(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('orphan-accounts')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('orphan-accounts')), findsOneWidget);
    expect(find.textContaining(fcfa(7500)), findsOneWidget);
  });
}
