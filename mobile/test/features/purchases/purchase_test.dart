import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/coach/domain/alert.dart';
import 'package:financial_assistant/features/purchases/domain/purchase.dart';
import 'package:financial_assistant/features/purchases/presentation/purchase_detail_screen.dart';
import 'package:financial_assistant/features/purchases/presentation/purchase_form_screen.dart';
import 'package:financial_assistant/features/purchases/presentation/purchases_screen.dart';
import 'package:financial_assistant/features/purchases/presentation/reflection_delays_screen.dart';
import 'package:financial_assistant/features/transactions/domain/category.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

import '../../support/wallet_ui_harness.dart';
import '../budget/cycle_test.dart' show d, noon;

/// Achats envisagés (V0.5 lot 2, ADR-098). Données fictives. Revenu de
/// 100 000 : Personal Usage 30 000.
void main() {
  BigInt n(int v) => BigInt.from(v);

  group('règles pures', () {
    final now = noon('2026-10-20');
    PurchaseDetails details(int v, {bool urgent = false}) => PurchaseDetails(
      label: 'Casque fictif',
      amountMinor: v,
      envelopeId: 'e',
      urgent: urgent,
    );
    PurchaseEvaluation evaluate(
      int amount, {
      int balance = 10000,
      int? planned,
      DateTime? waitUntil,
    }) => PurchaseEvaluation(
      details: details(amount),
      envelope: (
        id: 'e',
        label: 'Personal Usage',
        balance: n(balance),
        plannedRemaining: planned == null ? null : n(planned),
      ),
      essential: false,
      waitUntil: waitUntil,
      now: now,
    );

    test('AC-091-01 : 8 000 sur 10 000 = 80 %, arrondi au supérieur', () {
      expect(evaluate(8000).capacityPercent, n(80));
      expect(evaluate(8001).capacityPercent, n(81));
      expect(evaluate(15000).capacityPercent, n(150));
      expect(evaluate(1, balance: 0).capacityPercent, isNull);
      expect(evaluate(1, balance: -5).capacityPercent, isNull);
    });

    test('DM-17 : bornes exactes des paliers', () {
      const s = ReflectionDelays.standard;
      expect([999, 1000, 5000, 5001, 15000, 15001].map(s.hoursFor), [
        0,
        12,
        12,
        24,
        24,
        72,
      ]);
      expect(
        s.waitUntil(now, details(5000), essential: false),
        now.add(const Duration(hours: 12)),
      );
      expect(s.waitUntil(now, details(500), essential: false), isNull);
    });

    test('AC-094-01 : urgence et catégorie essentielle sans délai', () {
      const s = ReflectionDelays.standard;
      expect(
        s.waitUntil(now, details(90000, urgent: true), essential: false),
        isNull,
      );
      expect(s.waitUntil(now, details(90000), essential: true), isNull);
    });

    test('AC-093-01 : ordre des conseils', () {
      final later = now.add(const Duration(hours: 1));
      expect(
        evaluate(10001, waitUntil: later).advice,
        PurchaseAdvice.notCovered,
      );
      expect(
        evaluate(9000, waitUntil: later, planned: 1).advice,
        PurchaseAdvice.wait,
      );
      // Délai terminé à l'instant exact.
      final over = evaluate(9000, waitUntil: now, planned: 8000);
      expect(over.advice, PurchaseAdvice.overPlan);
      expect(over.overPlanBy, n(1000));
      expect(evaluate(8000, planned: 8000).advice, PurchaseAdvice.covered);
      expect(evaluate(10000).advice, PurchaseAdvice.covered);
    });
  });

  group('service et écrans', () {
    late WalletUiHarness h;
    late String owner;
    late String usage;
    late String essential;
    late String leisure;
    late DateTime now;
    var seq = 0;

    setUp(() async {
      now = noon('2026-10-20');
      h = WalletUiHarness(clock: () => now);
      owner = await h.service.bootstrap();
      final cash = await h.service.createWallet(
        ownerId: owner,
        idempotencyKey: 'purchase-wallet',
        label: 'Caisse',
        type: WalletType.cash,
        occurredAt: noon('2026-10-10'),
      );
      await h.operations.recordIncome(
        ownerId: owner,
        idempotencyKey: 'purchase-income',
        walletId: cash.id,
        amount: Money(100000, Currency.xaf),
        occurredAt: noon('2026-10-10'),
      );
      usage = (await h.budget.envelopes(owner))
          .firstWhere((e) => e.code == EnvelopeCode.personalUsage)
          .id;
      await h.operations.ensureDefaultCategories(owner);
      final categories = (await h.operations.categories(owner))
          .where((c) => c.kind == CategoryKind.expense);
      essential = categories.firstWhere((c) => c.essential).id;
      leisure = categories.firstWhere((c) => !c.essential).id;
    });
    tearDown(() => h.close());

    String key() => 'purchase-key-${seq++}';
    PurchaseDetails details({
      int amount = 8000,
      String label = 'Casque fictif',
      String? category,
      String? envelope,
      bool urgent = false,
      PurchasePriority priority = PurchasePriority.normal,
    }) => PurchaseDetails(
      label: label,
      amountMinor: amount,
      envelopeId: envelope ?? usage,
      categoryId: category,
      urgent: urgent,
      priority: priority,
    );
    Future<String> create(PurchaseDetails d, {String? k}) => h.purchases.create(
      ownerId: owner,
      idempotencyKey: k ?? key(),
      details: d,
    );
    Future<void> decide(String id, {required bool buy}) => h.purchases.decide(
      ownerId: owner,
      idempotencyKey: key(),
      purchaseId: id,
      buy: buy,
    );
    Future<Purchase> get(String id) async =>
        (await h.purchases.report(owner)).purchase(id)!;
    Future<int> count(String table) async =>
        (await h.db
                .customSelect('SELECT count(*) AS n FROM $table')
                .getSingle())
            .read<int>('n');
    Matcher refused(PurchaseErrorCode code) =>
        throwsA(isA<PurchaseException>().having((e) => e.code, 'code', code));

    test('AC-090-01, AC-095-01 : ni l\'intention ni la décision ne touchent '
        'l\'argent', () async {
      final before = await h.budget.overview(owner);
      final counts = [await count('transactions'), await count('budget_lines')];
      final bought = await create(details());
      await decide(bought, buy: true);
      await decide(await create(details(label: 'Autre')), buy: false);
      final after = await h.budget.overview(owner);
      expect(after.treasury.minor, before.treasury.minor);
      expect(after.available.minor, before.available.minor);
      expect([
        await count('transactions'),
        await count('budget_lines'),
      ], counts);
      // Décision persistée et définitive.
      expect((await get(bought)).status, PurchaseStatus.confirmed);
      await expectLater(
        decide(bought, buy: false),
        refused(PurchaseErrorCode.closed),
      );
    });

    test('rejouer la même demande ne crée qu\'un achat', () async {
      const k = 'purchase-replay';
      final id = await create(details(), k: k);
      expect(await create(details(), k: k), id);
      expect(await count('purchase_intents'), 1);
      await expectLater(
        create(details(amount: 9), k: k),
        refused(PurchaseErrorCode.idempotencyConflict),
      );
    });

    test('AC-092-01 : priorité modifiée, conservée et ordonnée', () async {
      final a = await create(details(label: 'A'));
      now = now.add(const Duration(minutes: 1));
      final b = await create(details(label: 'B'));
      final c = await create(details(label: 'C'));
      await h.purchases.update(
        ownerId: owner,
        idempotencyKey: key(),
        purchaseId: c,
        details: details(label: 'C', priority: PurchasePriority.high),
      );
      final r = await h.purchases.report(owner);
      expect(r.open.map((p) => p.id), [c, a, b]);
      expect(r.purchase(c)!.versions, hasLength(2));
      expect(r.openTotal, n(24000));
    });

    test('délai selon montant, catégorie et urgence ; compté depuis la '
        'première saisie', () async {
      final start = now;
      final id = await create(details(amount: 4000, category: leisure));
      expect(
        (await get(id)).current.waitUntil,
        start.add(const Duration(hours: 12)),
      );
      now = now.add(const Duration(hours: 10));
      await h.purchases.update(
        ownerId: owner,
        idempotencyKey: key(),
        purchaseId: id,
        details: details(amount: 20000, category: leisure),
      );
      expect(
        (await get(id)).current.waitUntil,
        start.add(const Duration(hours: 72)),
      );
      for (final d in [
        details(amount: 20000, category: essential),
        details(amount: 20000, urgent: true),
      ]) {
        expect((await get(await create(d))).current.waitUntil, isNull);
      }
    });

    test('décider avant la fin du délai reste possible (EF-100)', () async {
      final id = await create(details(amount: 20000));
      final r = await h.purchases.report(owner);
      expect(r.evaluations[id]!.advice, PurchaseAdvice.wait);
      await decide(id, buy: true);
      final p = await get(id);
      expect(p.status, PurchaseStatus.confirmed);
      expect(p.current.waitUntil, isNotNull);
    });

    test('délais réglables ; réglage incohérent refusé', () async {
      await h.purchases.saveDelays(
        owner,
        const ReflectionDelays((from: 2000, hours: 1), (from: 3000, hours: 2), (
          from: 4000,
          hours: 3,
        )),
      );
      final id = await create(details(amount: 3500));
      expect(
        (await get(id)).current.waitUntil,
        now.add(const Duration(hours: 2)),
      );
      for (final bad in const [
        ReflectionDelays((from: 0, hours: 1), (from: 3000, hours: 2), (
          from: 4000,
          hours: 3,
        )),
        ReflectionDelays((from: 3000, hours: 1), (from: 3000, hours: 2), (
          from: 4000,
          hours: 3,
        )),
        ReflectionDelays((from: 1, hours: 5), (from: 3000, hours: 2), (
          from: 4000,
          hours: 3,
        )),
        ReflectionDelays((from: 1, hours: 5), (from: 3000, hours: 20), (
          from: 4000,
          hours: 721,
        )),
      ]) {
        await expectLater(
          h.purchases.saveDelays(owner, bad),
          refused(PurchaseErrorCode.invalidDelays),
        );
      }
      expect((await h.purchases.delays(owner)).small.from, 2000);
    });

    test('saisies refusées : rien d\'enregistré', () async {
      final tithe = (await h.budget.envelopes(owner))
          .firstWhere((e) => e.code == EnvelopeCode.tithe)
          .id;
      for (final (d, code) in [
        (details(label: ' '), PurchaseErrorCode.invalidLabel),
        (details(amount: 0), PurchaseErrorCode.invalidAmount),
        (details(envelope: tithe), PurchaseErrorCode.envelopeNotFound),
        (details(category: 'inconnue'), PurchaseErrorCode.categoryNotFound),
      ]) {
        await expectLater(create(d), refused(code));
      }
      expect(await count('purchase_intents'), 0);
      final id = await create(details());
      for (final until in ['2026-10-20', '2027-10-21']) {
        await expectLater(
          h.purchases.postpone(
            ownerId: owner,
            idempotencyKey: key(),
            purchaseId: id,
            until: d(until),
          ),
          refused(PurchaseErrorCode.invalidDate),
        );
      }
    });

    test('historique en ajout seul ; plus rien après une décision', () async {
      final id = await create(details());
      for (final (sql, code) in [
        ('UPDATE purchase_versions SET amount_minor = 1', 'PURCHASE_IMMUTABLE'),
        ('DELETE FROM purchase_versions', 'PURCHASE_IMMUTABLE'),
        ('DELETE FROM purchase_intents', 'PURCHASE_IMMUTABLE'),
      ]) {
        await expectLater(
          h.db.customStatement(sql),
          throwsA(predicate((e) => '$e'.contains(code))),
        );
      }
      await decide(id, buy: false);
      await expectLater(
        h.db.customStatement(
          'INSERT INTO purchase_versions SELECT intent_id, owner_id, 3, '
          "'OPEN', label, amount_minor, envelope_id, category_id, priority, "
          'urgent, wait_until, remind_on, created_at FROM purchase_versions '
          'WHERE version = 1',
        ),
        throwsA(predicate((e) => '$e'.contains('PURCHASE_INVALID'))),
      );
    });

    test(
      'alerte quand le délai se termine, puis à la date de report',
      () async {
        final id = await create(details(amount: 4000));
        Future<bool> alerted() async =>
            (await h.alerts.report(owner)).unread
                .any((a) => a.rule == AlertRule.purchaseReady);
        expect(await alerted(), isFalse);
        now = now.add(const Duration(hours: 12));
        expect(await alerted(), isTrue);
        await h.purchases.postpone(
          ownerId: owner,
          idempotencyKey: key(),
          purchaseId: id,
          until: d('2026-10-30'),
        );
        expect(await alerted(), isFalse);
        now = noon('2026-10-30');
        expect(await alerted(), isTrue);
        await decide(id, buy: false);
        expect(await alerted(), isFalse);
      },
    );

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

    testWidgets('noter, évaluer, acheter : formulaire prérempli, aucune '
        'dépense automatique', (tester) async {
      WalletUiHarness.phoneSize(tester);
      await tester.pumpWidget(h.app());
      await h.settle(tester);
      await tap(tester, find.byKey(const Key('tab-planning')));
      await tap(tester, find.byKey(const Key('open-purchases')));
      await tap(tester, find.byKey(const Key('add-purchase')));
      await tester.enterText(
        find.byKey(const Key('purchase-label')),
        'Casque fictif',
      );
      await tap(tester, find.byKey(const Key('purchase-submit')));
      expect(find.textContaining('Montant invalide'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('purchase-amount')), '15000');
      await tap(tester, find.byKey(const Key('purchase-submit')));
      await tap(tester, find.byKey(const Key('purchase-Casque fictif')));
      expect(
        tester.widget<Text>(find.byKey(const Key('purchase-capacity'))).data,
        '50 % de « Personal Usage », qui contient ${formatXaf(n(30000))}',
      );
      expect(
        find.textContaining('Prenez le temps de réfléchir'),
        findsOneWidget,
      );
      final before = await tester.runAsync(() => count('transactions'));
      await tap(tester, find.byKey(const Key('purchase-buy')));
      expect(find.textContaining('n\'est pas terminé'), findsOneWidget);
      await tap(tester, find.text('Acheter').last);
      expect(find.text('15000'), findsOneWidget);
      expect(find.text('Casque fictif'), findsOneWidget);
      expect(await tester.runAsync(() => count('transactions')), before);
      await tester.back();
      await h.settle(tester);
      expect(find.byKey(const Key('purchase-expense')), findsOneWidget);
      expect(find.byKey(const Key('purchase-buy')), findsNothing);
    });

    testWidgets('abandonner ; régler les délais', (tester) async {
      await tester.runAsync(() => create(details()));
      WalletUiHarness.phoneSize(tester);
      await tester.pumpWidget(h.app());
      await h.settle(tester);
      await tap(tester, find.byKey(const Key('tab-planning')));
      await tap(tester, find.byKey(const Key('open-purchases')));
      await tap(tester, find.byKey(const Key('purchase-Casque fictif')));
      await tap(tester, find.byKey(const Key('purchase-abandon')));
      await tap(tester, find.text('Abandonner').last);
      await tester.back();
      await h.settle(tester);
      expect(find.text('Décisions prises (1)'), findsOneWidget);
      await tap(tester, find.byKey(const Key('open-delays')));
      await tester.enterText(find.byKey(const Key('delay-hours-2')), '1');
      await tap(tester, find.byKey(const Key('delays-save')));
      expect(find.textContaining('doivent augmenter'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('delay-hours-2')), '48');
      await tap(tester, find.byKey(const Key('delays-save')));
      final saved = await tester.runAsync(() => h.purchases.delays(owner));
      expect(saved!.large.hours, 48);
    });

    testWidgets('petit écran et grands caractères : aucun débordement', (
      tester,
    ) async {
      final id = await tester.runAsync(
        () => create(
          details(
            label: 'Achat fictif au nom particulièrement long à afficher',
            amount: 999999999999,
            category: leisure,
          ),
        ),
      );
      tester.view
        ..physicalSize = const Size(720, 1280)
        ..devicePixelRatio = 2;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      for (final home in [
        const PurchasesScreen(),
        const PurchaseFormScreen(),
        PurchaseFormScreen(purchaseId: id),
        PurchaseDetailScreen(purchaseId: id!),
        const ReflectionDelaysScreen(),
      ]) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(h.app(home: home));
        await h.settle(tester);
        expect(find.byType(CircularProgressIndicator), findsNothing);
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$home');
      }
    });
  });
}
