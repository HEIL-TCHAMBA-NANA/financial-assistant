import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

import '../support/wallet_ui_harness.dart';

/// Captures des écrans du lot 3 (données fictives), produites seulement à la
/// demande : `flutter test test/screenshots --dart-define=SCREENSHOTS=true`.
/// Polices réelles (Roboto, Material Icons) chargées depuis le SDK Flutter.
const _enabled = bool.fromEnvironment('SCREENSHOTS');
const _out = '../docs/screenshots/v0.1-lot3';

Future<void> _loadFonts() async {
  final fonts =
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  Future<ByteData> read(String f) async =>
      ByteData.sublistView(await File('$fonts/$f').readAsBytes());
  final roboto = FontLoader('Roboto')
    ..addFont(read('Roboto-Regular.ttf'))
    ..addFont(read('Roboto-Medium.ttf'))
    ..addFont(read('Roboto-Bold.ttf'));
  await roboto.load();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(read('MaterialIcons-Regular.otf'))).load();
}

void main() {
  final when = DateTime.utc(2026, 12, 6, 9);

  testWidgets('captures des écrans', skip: !_enabled, (tester) async {
    await tester.runAsync(_loadFonts);
    WalletUiHarness.phoneSize(tester);
    final h = WalletUiHarness();
    addTearDown(h.close);
    final s = h.service;
    late Wallet caisse;
    late Wallet momo;
    late Wallet banque;
    await tester.runAsync(() async {
      final o = await s.bootstrap();
      var n = 0;
      String k() => 'shot-${n++}-key';
      caisse = await s.createWallet(
        ownerId: o,
        idempotencyKey: k(),
        label: 'Caisse maison',
        type: WalletType.cash,
        occurredAt: when,
        opening: Money(45000, Currency.xaf),
      );
      momo = await s.createWallet(
        ownerId: o,
        idempotencyKey: k(),
        label: 'Orange Money',
        type: WalletType.mobileMoney,
        occurredAt: when,
        opening: Money(12000, Currency.xaf),
      );
      banque = await s.createWallet(
        ownerId: o,
        idempotencyKey: k(),
        label: 'Banque — épargne',
        type: WalletType.bankAccount,
        occurredAt: when,
        opening: Money(150000, Currency.xaf),
      );
      final vide = await s.createWallet(
        ownerId: o,
        idempotencyKey: k(),
        label: 'Ancienne tirelire',
        type: WalletType.other,
        occurredAt: when,
      );
      await s.transfer(
        ownerId: o,
        idempotencyKey: k(),
        sourceWalletId: caisse.id,
        destinationWalletId: momo.id,
        amount: Money(10000, Currency.xaf),
        fee: Money(100, Currency.xaf),
        occurredAt: when.add(const Duration(hours: 1)),
      );
      await s.recordFee(
        ownerId: o,
        idempotencyKey: k(),
        walletId: momo.id,
        fee: Money(25000, Currency.xaf),
        occurredAt: when.add(const Duration(hours: 2)),
        confirmNegativeBalance: true,
      );
      await s.addInstrument(
        ownerId: o,
        idempotencyKey: k(),
        walletId: momo.id,
        kind: InstrumentKind.virtualCard,
        label: 'Carte virtuelle Orange',
      );
      await s.archiveWallet(ownerId: o, idempotencyKey: k(), walletId: vide.id);
    });

    final boundary = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key: boundary, child: h.app()));
    await h.settle(tester);

    Future<void> shot(String name) async {
      await h.settle(tester);
      await tester.runAsync(() async {
        final ro =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await ro.toImage(pixelRatio: 2.625);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        final f = File('$_out/$name.png');
        await f.parent.create(recursive: true);
        await f.writeAsBytes(png!.buffer.asUint8List());
      });
    }

    Future<void> tap(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await h.settle(tester);
    }

    await shot('01-portefeuilles');
    await tap(find.text('Nouveau portefeuille'));
    await tester.enterText(
      find.byKey(const Key('wallet-label')),
      'Tontine du quartier',
    );
    await tester.enterText(find.byKey(const Key('wallet-opening')), '20000');
    await shot('02-creation');
    await tester.pageBack();
    await h.settle(tester);
    await tap(find.text('Orange Money'));
    await shot('03-detail-historique');
    await tap(find.text('Transfert / frais'));
    await tap(find.byKey(const Key('transfer-destination')));
    await tap(find.text('Caisse maison').last);
    await tester.enterText(find.byKey(const Key('move-amount')), '5000');
    await tester.enterText(find.byKey(const Key('move-fee')), '50');
    await shot('04-transfert');
    await tap(find.text('Enregistrer'));
    await shot('05-confirmation-solde-negatif');
    await tap(find.text('Annuler'));
    await tester.pageBack();
    await h.settle(tester);
    await tap(find.text('Rapprocher'));
    await tester.enterText(find.byKey(const Key('observed-amount')), '0');
    await tap(find.text('Comparer'));
    await shot('06-rapprochement-ecart');
    await tester.pageBack();
    await h.settle(tester);
    await tap(find.textContaining('Cartes liées'));
    await shot('07-cartes-liees');
    await tester.pageBack();
    await h.settle(tester);
    await tester.pageBack();
    await h.settle(tester);
    await tap(find.byTooltip('Portefeuilles archivés'));
    await shot('08-archives');
    expect(banque.label, isNotEmpty);
    expect(caisse.label, isNotEmpty);
  });

  testWidgets('captures des écrans du lot 4', skip: !_enabled, (tester) async {
    await tester.runAsync(_loadFonts);
    WalletUiHarness.phoneSize(tester);
    final h = WalletUiHarness();
    addTearDown(h.close);
    late String expenseId;
    await tester.runAsync(() async {
      final o = await h.service.bootstrap();
      await h.operations.ensureDefaultCategories(o);
      final c = {
        for (final x in await h.operations.categories(o)) x.label: x.id,
      };
      var n = 0;
      String k() => 'shot4-${n++}-key';
      final caisse = await h.service.createWallet(
        ownerId: o,
        idempotencyKey: k(),
        label: 'Caisse maison',
        type: WalletType.cash,
        occurredAt: when,
        opening: Money(60000, Currency.xaf),
      );
      final momo = await h.service.createWallet(
        ownerId: o,
        idempotencyKey: k(),
        label: 'Orange Money',
        type: WalletType.mobileMoney,
        occurredAt: when,
        opening: Money(15000, Currency.xaf),
      );
      await h.operations.recordIncome(
        ownerId: o,
        idempotencyKey: k(),
        walletId: momo.id,
        amount: Money(85000, Currency.xaf),
        occurredAt: when.subtract(const Duration(days: 3)),
        categoryId: c['Cours de soutien'],
        note: 'Élèves de terminale — décembre',
      );
      expenseId = await h.operations.recordExpense(
        ownerId: o,
        idempotencyKey: k(),
        walletId: caisse.id,
        amount: Money(12500, Currency.xaf),
        occurredAt: when.subtract(const Duration(days: 2)),
        categoryId: c['Santé'],
        note: 'Pharmacie',
        fee: Money(100, Currency.xaf),
      );
      await h.operations.recordRefund(
        ownerId: o,
        idempotencyKey: k(),
        expenseTransactionId: expenseId,
        walletId: momo.id,
        amount: Money(5000, Currency.xaf),
        occurredAt: when.subtract(const Duration(days: 1)),
        note: 'Remboursement mutuelle (fictif)',
      );
      final taxi = await h.operations.recordExpense(
        ownerId: o,
        idempotencyKey: k(),
        walletId: caisse.id,
        amount: Money(1500, Currency.xaf),
        occurredAt: when.subtract(const Duration(days: 1)),
        categoryId: c['Transport'],
        note: 'Moto-taxi',
      );
      await h.operations.correct(
        ownerId: o,
        idempotencyKey: k(),
        transactionId: taxi,
        walletId: caisse.id,
        amount: Money(1000, Currency.xaf),
        occurredAt: when.subtract(const Duration(days: 1)),
        categoryId: c['Transport'],
        note: 'Moto-taxi (corrigé)',
      );
      await h.operations.recordExpense(
        ownerId: o,
        idempotencyKey: k(),
        walletId: caisse.id,
        amount: Money(3500, Currency.xaf),
        occurredAt: when,
        categoryId: c['Alimentation'],
        note: 'Marché',
      );
    });
    final boundary = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key: boundary, child: h.app()));
    await h.settle(tester);

    Future<void> shot(String name) async {
      await h.settle(tester);
      await tester.runAsync(() async {
        final ro =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await ro.toImage(pixelRatio: 2.625);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        final f = File('../docs/screenshots/v0.1-lot4/$name.png');
        await f.parent.create(recursive: true);
        await f.writeAsBytes(png!.buffer.asUint8List());
      });
    }

    Future<void> tap(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await h.settle(tester);
    }

    await tap(find.text('Opérations').last);
    await shot('01-historique');
    await tap(find.text('Nouvelle opération'));
    await tap(find.byKey(const Key('op-wallet')));
    await tap(find.text('Caisse maison').last);
    await tester.enterText(find.byKey(const Key('op-amount')), '2500');
    await tester.enterText(
      find.byKey(const Key('op-note')),
      'Cahiers et stylos',
    );
    await shot('02-nouvelle-depense');
    await tester.pageBack();
    await h.settle(tester);
    await tap(find.text('Santé').last);
    await shot('03-detail-depense-remboursements');
    await tap(find.text('Rembourser'));
    await shot('04-remboursement');
    await tester.pageBack();
    await h.settle(tester);
    await tester.pageBack();
    await h.settle(tester);
    await tap(find.byTooltip('Filtres'));
    await shot('05-filtres');
    await tap(find.text('Appliquer'));
    await tap(find.byTooltip('Catégories'));
    await shot('06-categories');
    expect(expenseId, isNotEmpty);
  });
}
