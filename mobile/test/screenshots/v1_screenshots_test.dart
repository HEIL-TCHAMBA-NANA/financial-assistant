import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/obligations/domain/obligation.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

import '../support/wallet_ui_harness.dart';

/// Captures des écrans de V1.0 (données fictives), à la demande :
/// `flutter test test/screenshots --dart-define=SCREENSHOTS=true`.
const _enabled = bool.fromEnvironment('SCREENSHOTS');

void main() {
  testWidgets('captures des écrans de V1.0', skip: !_enabled, (tester) async {
    await tester.runAsync(() async {
      final fonts =
          '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
      Future<ByteData> read(String f) async =>
          ByteData.sublistView(await File('$fonts/$f').readAsBytes());
      await (FontLoader('Roboto')
            ..addFont(read('Roboto-Regular.ttf'))
            ..addFont(read('Roboto-Medium.ttf'))
            ..addFont(read('Roboto-Bold.ttf')))
          .load();
      await (FontLoader(
        'MaterialIcons',
      )..addFont(read('MaterialIcons-Regular.otf'))).load();
    });
    WalletUiHarness.phoneSize(tester);
    var now = DateTime.utc(2026, 11, 20, 9);
    final h = WalletUiHarness(clock: () => now, operationsClock: () => now);
    addTearDown(h.close);
    Money m(int v) => Money(v, Currency.xaf);
    await tester.runAsync(() async {
      final o = await h.service.bootstrap();
      await h.operations.ensureDefaultCategories(o);
      var n = 0;
      String k() => 'shot-v1-${n++}';
      final categories = {
        for (final c in await h.operations.categories(o)) c.label: c.id,
      };
      final caisse = await h.service.createWallet(
        ownerId: o,
        idempotencyKey: k(),
        label: 'Caisse maison',
        type: WalletType.cash,
        occurredAt: DateTime.utc(2026, 11, 10, 9),
        opening: m(30000),
      );
      for (final (month, income, food, transport) in [
        (11, 120000, 21000, 8000),
        (12, 140000, 18000, 9500),
      ]) {
        now = DateTime.utc(2026, month, 15, 9);
        await h.operations.recordIncome(
          ownerId: o,
          idempotencyKey: k(),
          walletId: caisse.id,
          amount: m(income),
          occurredAt: now,
          note: 'Cours (fictif)',
        );
        for (final (label, amount) in [
          ('Alimentation', food),
          ('Transport', transport),
        ]) {
          await h.operations.recordExpense(
            ownerId: o,
            idempotencyKey: k(),
            walletId: caisse.id,
            amount: m(amount),
            occurredAt: now,
            categoryId: categories[label],
          );
        }
      }
      await h.obligations.create(
        ownerId: o,
        idempotencyKey: k(),
        kind: ObligationKind.debt,
        counterparty: 'Ami fictif',
        amount: m(20000),
        occurredAt: now,
        walletId: caisse.id,
      );
    });
    now = DateTime.utc(2026, 12, 16, 9);

    final boundary = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key: boundary, child: h.app()));
    await h.settle(tester);
    var i = 0;
    Future<void> shot(String name) async {
      await h.settle(tester);
      await tester.runAsync(() async {
        final ro =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await ro.toImage(pixelRatio: 2);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        final number = '${++i}'.padLeft(2, '0');
        final f = File('../docs/screenshots/v1.0/$number-$name.png');
        await f.parent.create(recursive: true);
        await f.writeAsBytes(png!.buffer.asUint8List());
      });
    }

    Future<void> tap(String key) async {
      final f = find.byKey(Key(key));
      await tester.ensureVisible(f);
      await h.settle(tester);
      await tester.tap(f);
      await h.settle(tester);
    }

    Future<void> back() async {
      await tester.back();
      await h.settle(tester);
    }

    await shot('accueil');
    await tap('toggle-amounts');
    await shot('montants-masques');
    await tap('amounts-hidden-banner');
    await tap('tab-activity');
    await shot('activite');
    await tap('tab-add');
    await shot('ajouter');
    await back();
    await tap('tab-planning');
    await shot('planification');
    for (final (key, name) in [
      ('open-plan', 'budget-du-cycle'),
      ('open-obligations', 'dettes-et-prets'),
      ('plan-goals', 'objectifs'),
      ('open-purchases', 'achats-envisages'),
      ('plan-statistics', 'statistiques'),
      ('plan-autonomy', 'autonomie-et-patrimoine'),
    ]) {
      await tap(key);
      await shot(name);
      await back();
    }
    await tap('tab-coach');
    await shot('coach');
  });
}
