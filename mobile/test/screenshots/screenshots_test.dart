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
}
