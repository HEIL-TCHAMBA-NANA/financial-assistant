import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/budget/domain/goal.dart';
import 'package:financial_assistant/features/budget/domain/plan.dart';
import 'package:financial_assistant/features/budget/presentation/derogations_screen.dart';
import 'package:financial_assistant/features/coach/domain/alert.dart';
import 'package:financial_assistant/features/coach/domain/habits.dart';
import 'package:financial_assistant/features/coach/domain/verses.dart';
import 'package:financial_assistant/features/coach/presentation/alerts_screen.dart';
import 'package:financial_assistant/features/coach/presentation/habit_texts.dart';
import 'package:financial_assistant/features/coach/presentation/habits_screen.dart';
import 'package:financial_assistant/features/coach/presentation/review_screen.dart';
import 'package:financial_assistant/features/purchases/domain/purchase.dart';
import 'package:financial_assistant/features/transactions/domain/category.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';
import 'package:financial_assistant/features/wallets/domain/wallet_error.dart';

import '../../support/wallet_ui_harness.dart';
import '../budget/cycle_test.dart' show d, noon;

/// Habitudes, engagements, niveau et bilans (V0.5 lot 3, ADR-099). Données
/// fictives.
void main() {
  BigInt n(int v) => BigInt.from(v);

  group('règles pures', () {
    final today = d('2026-11-20');
    final calendar = CycleCalendar([CycleCalendar.defaultSetting]);
    final cycle = calendar.cycleOf(today);
    final before = calendar.previous(cycle);

    Set<CivilDay> days(int from, int to, {int step = 1}) => {
      for (var i = from; i <= to; i += step) today.addDays(-i),
    };
    WalletChecks wallet(
      String id, {
      String since = '2026-01-01',
      Set<CivilDay> checked = const {},
    }) => (id: id, label: id, since: d(since), checkedOn: checked);
    CapUse cap(String id, int consumed, {int essential = 0, Cycle? on}) => (
      cycle: on ?? cycle,
      id: id,
      label: id,
      cap: 1000,
      consumed: n(consumed),
      essential: n(essential),
    );
    WithdrawalFact out(int ago, {bool essential = false}) =>
        (on: today.addDays(-ago), amount: n(500), essential: essential);
    DecisionFact decision(int ago, {required bool waited}) =>
        (on: today.addDays(-ago), waited: waited);

    HabitFacts facts({
      Set<CivilDay> covered = const {},
      List<WalletChecks>? wallets,
      List<CapUse> caps = const [],
      List<WithdrawalFact> withdrawals = const [],
      List<String> goals = const [],
      int funded = 0,
      bool income = false,
      List<DecisionFact> decisions = const [],
    }) => HabitFacts(
      today: today,
      cycle: cycle,
      covered: covered,
      wallets: wallets ?? [wallet('w')],
      caps: caps,
      withdrawals: withdrawals,
      activeGoals: goals,
      fundedGoals: funded,
      cycleIncome: income,
      decisions: decisions,
    );
    HabitIndicator of(HabitKind k, HabitFacts f) =>
        evaluateHabits(f).firstWhere((i) => i.kind == k);

    test('saisie : 28 jours, seuil de 80 %, journée en cours', () {
      // Aujourd'hui non couvert : il ne compte pas encore.
      var i = of(HabitKind.entry, facts(covered: days(1, 23)));
      expect((i.done, i.total, i.state), (23, 28, HabitState.kept));
      i = of(HabitKind.entry, facts(covered: days(1, 22)));
      expect((i.done, i.state), (22, HabitState.watch));
      i = of(HabitKind.entry, facts(covered: days(0, 27)));
      expect((i.done, i.total), (28, 28));
    });

    test('saisie : pas mesurable avant 7 jours, jamais avant le début', () {
      HabitFacts since(String s) => facts(
        wallets: [wallet('w', since: s)],
        covered: days(1, 40),
      );
      expect(
        of(HabitKind.entry, since('2026-11-14')).state,
        HabitState.unknown,
      );
      final i = of(HabitKind.entry, since('2026-11-13'));
      expect((i.done, i.total, i.state), (7, 7, HabitState.kept));
      expect(
        of(HabitKind.entry, facts(wallets: const [])).state,
        HabitState.unknown,
      );
    });

    test('AC-101-01 : une semaine compte si chaque portefeuille est '
        'vérifié', () {
      final weekly = days(0, 27, step: 7);
      HabitIndicator i(List<WalletChecks> w) =>
          of(HabitKind.reconciliation, facts(wallets: w));
      var r = i([wallet('a', checked: weekly), wallet('b', checked: weekly)]);
      expect((r.done, r.total, r.state), (4, 4, HabitState.kept));
      r = i([
        wallet('a', checked: weekly),
        wallet('b', checked: days(0, 13, step: 7)),
      ]);
      expect((r.done, r.state), (2, HabitState.watch));
      // Portefeuille créé cette semaine : pas encore attendu.
      r = i([
        wallet('a', checked: weekly),
        wallet('neuf', since: '2026-11-18'),
      ]);
      expect((r.done, r.total), (4, 4));
      r = i([wallet('neuf', since: '2026-11-18')]);
      expect(r.state, HabitState.unknown);
    });

    test('plafonds : l\'essentiel ne compte jamais contre vous', () {
      expect(of(HabitKind.caps, facts()).state, HabitState.unknown);
      final i = of(
        HabitKind.caps,
        facts(caps: [cap('a', 1000), cap('b', 1500, essential: 500)]),
      );
      expect((i.done, i.total, i.exempted), (2, 2, 1));
      expect(i.state, HabitState.kept);
      expect(
        of(HabitKind.caps, facts(caps: [cap('a', 1001)])).state,
        HabitState.watch,
      );
    });

    test('Savings : retrait essentiel mis à part', () {
      var i = of(
        HabitKind.savings,
        facts(withdrawals: [out(1, essential: true)]),
      );
      expect((i.state, i.done, i.exempted), (HabitState.kept, 0, 1));
      i = of(HabitKind.savings, facts(withdrawals: [out(1), out(15)]));
      // Le second appartient au cycle précédent.
      expect((i.state, i.done, i.amount), (HabitState.watch, 1, n(500)));
    });

    test('objectifs : rien n\'est attendu sans revenu', () {
      HabitState s({int funded = 0, bool income = false}) => of(
        HabitKind.goals,
        facts(goals: ['g', 'h'], funded: funded, income: income),
      ).state;
      expect(
        of(HabitKind.goals, facts(income: true)).state,
        HabitState.unknown,
      );
      expect(s(), HabitState.unknown);
      expect(s(income: true), HabitState.watch);
      expect(s(income: true, funded: 1), HabitState.kept);
    });

    test('AC-098-01 : un fait isolé n\'est jamais un signal', () {
      final one = facts(
        decisions: [decision(1, waited: false), decision(2, waited: true)],
        caps: [
          cap('a', 2000),
          cap('b', 2000, on: before),
        ],
        withdrawals: [out(1), out(2, essential: true)],
      );
      expect(evaluateSignals(one), isEmpty);
      final twice = facts(
        decisions: [decision(1, waited: false), decision(29, waited: false)],
        caps: [
          cap('a', 2000),
          cap('a', 1001, on: before),
        ],
        withdrawals: [out(1), out(29)],
      );
      final signals = evaluateSignals(twice);
      expect([for (final s in signals) s.kind], HabitSignalKind.values);
      expect(signals[1].labels, ['a']);
      expect(signals[2].amount, n(1000));
      // Trop ancien : 30 jours exactement.
      expect(evaluateSignals(facts(withdrawals: [out(1), out(30)])), isEmpty);
    });

    test('AC-104-01 : le niveau change sur un comportement répété', () {
      ({CoachLevel level, LevelReason reason}) level(HabitFacts f) =>
          adaptiveLevel(evaluateHabits(f), evaluateSignals(f));
      expect(level(facts()).level, CoachLevel.balanced);
      final regular = [wallet('w', checked: days(0, 27, step: 7))];
      final good = level(facts(covered: days(0, 27), wallets: regular));
      expect(good, (level: CoachLevel.discreet, reason: LevelReason.regular));
      // Une seule semaine parfaite ne suffit pas.
      expect(
        level(
          facts(
            covered: days(0, 9),
            wallets: [wallet('w', since: '2026-11-11', checked: days(0, 9))],
          ),
        ).reason,
        LevelReason.standard,
      );
      expect(
        level(
          facts(
            covered: days(0, 27),
            wallets: regular,
            withdrawals: [out(1), out(2)],
          ),
        ),
        (level: CoachLevel.demanding, reason: LevelReason.signals),
      );
    });

    test('semaine à revoir : du lundi au dimanche', () {
      expect('${reviewWeek(d('2026-11-22'))}', '2026-11-16..2026-11-22');
      expect('${reviewWeek(d('2026-11-23'))}', '2026-11-16..2026-11-22');
      expect('${reviewWeek(d('2026-11-21'))}', '2026-11-09..2026-11-15');
      expect(weekNumber(d('2026-11-22')), weekNumber(d('2026-11-21')) + 1);
    });

    test('DM-18 : ni score ni note ; chaque indicateur a sa règle', () {
      for (final k in HabitKind.values) {
        expect(habitText(k).rule, isNotEmpty);
      }
      expect({for (final v in verses) v.reference}, hasLength(verses.length));
      for (final v in verses) {
        expect(v.context, isNotEmpty);
        expect(v.text, isNotEmpty);
      }
    });
  });

  group('service et écrans', () {
    late WalletUiHarness h;
    late String owner;
    late Wallet cash;
    late Map<EnvelopeCode, String> main;
    late String essential;
    late String leisure;
    late DateTime now;
    var seq = 0;
    String key() => 'habit-key-${(seq++).toString().padLeft(6, '0')}';

    setUp(() async {
      now = noon('2026-10-10');
      h = WalletUiHarness(clock: () => now);
      owner = await h.service.bootstrap();
      cash = await h.service.createWallet(
        ownerId: owner,
        idempotencyKey: key(),
        label: 'Caisse',
        type: WalletType.cash,
        occurredAt: now,
      );
      await h.operations.recordIncome(
        ownerId: owner,
        idempotencyKey: key(),
        walletId: cash.id,
        amount: Money(100000, Currency.xaf),
        occurredAt: now,
      );
      main = {
        for (final e in await h.budget.envelopes(owner))
          if (e.isMain) e.code: e.id,
      };
      await h.operations.ensureDefaultCategories(owner);
      final categories = (await h.operations.categories(owner))
          .where((c) => c.kind == CategoryKind.expense);
      essential = categories.firstWhere((c) => c.essential).id;
      leisure = categories.firstWhere((c) => !c.essential).id;
      now = noon('2026-10-20');
    });
    tearDown(() => h.close());

    Future<String> spend(
      int v, {
      EnvelopeCode envelope = EnvelopeCode.savings,
      String? category,
      DateTime? on,
    }) => h.operations.recordExpense(
      ownerId: owner,
      idempotencyKey: key(),
      walletId: cash.id,
      amount: Money(v, Currency.xaf),
      occurredAt: on ?? now,
      envelopeId: main[envelope],
      categoryId: category,
      derogationReason: envelope == EnvelopeCode.savings
          ? 'Motif fictif $v'
          : null,
    );
    Future<HabitState> state(HabitKind k) async =>
        (await h.habits.report(owner)).indicator(k).state;
    Future<int> count(String table) async =>
        (await h.db
                .customSelect('SELECT count(*) AS n FROM $table')
                .getSingle())
            .read<int>('n');
    Future<int> changes() async =>
        (await h.db.customSelect('SELECT total_changes() AS n').getSingle())
            .read<int>('n');

    test('INV-041 : lire les habitudes et les bilans n\'écrit rien', () async {
      await spend(500, category: leisure);
      final before = await changes();
      await h.habits.report(owner);
      await h.habits.review(owner, ReviewKind.week);
      await h.habits.review(owner, ReviewKind.cycle);
      expect(await changes(), before);
    });

    test('AC-100-01 : confirmer la journée n\'invente aucune '
        'opération', () async {
      final (ops, lines) = (
        await count('transactions'),
        await count('budget_lines'),
      );
      expect((await h.habits.report(owner)).todayCovered, isFalse);
      now = noon('2026-10-20').add(const Duration(hours: 8));
      Future<bool> reminded() async =>
          (await h.alerts.report(owner)).unread
              .any((a) => a.rule == AlertRule.dailyEntry);
      expect(await reminded(), isTrue);
      await h.habits.confirmToday(owner);
      await h.habits.confirmToday(owner);
      expect((await h.habits.report(owner)).todayCovered, isTrue);
      expect(await reminded(), isFalse);
      expect(await count('financial_reviews'), 1);
      expect(await count('transactions'), ops);
      expect(await count('budget_lines'), lines);
    });

    test('AC-020-01 : niveau persisté ; adaptatif par défaut', () async {
      var r = await h.habits.report(owner);
      expect((r.chosenLevel, r.level), (null, CoachLevel.balanced));
      await h.habits.setLevel(owner, CoachLevel.discreet);
      r = await h.habits.report(owner);
      expect(r.level, CoachLevel.discreet);
      expect(r.levelReason, LevelReason.chosen);
      await h.habits.setLevel(owner, null);
      expect((await h.habits.report(owner)).chosenLevel, isNull);
    });

    test('AC-096-01 : engagement actif, rappelé, arrêté, gardé', () async {
      await h.habits.commit(owner, HabitKind.savings, on: true);
      await h.habits.commit(owner, HabitKind.savings, on: true);
      expect((await h.habits.report(owner)).commitments.keys, [
        HabitKind.savings,
      ]);
      Future<bool> reminded() async =>
          (await h.alerts.report(owner)).unread
              .any((a) => a.rule == AlertRule.commitment);
      expect(await reminded(), isFalse);
      await spend(500, category: leisure);
      expect(await reminded(), isTrue);
      await h.habits.commit(owner, HabitKind.savings, on: false);
      expect(await reminded(), isFalse);
      expect((await h.habits.report(owner)).commitments, isEmpty);
      await h.habits.commit(owner, HabitKind.savings, on: true);
      expect(await count('commitments'), 2);
    });

    test('Savings : essentiel à part, annulation sans effet', () async {
      await spend(400, category: essential);
      expect(await state(HabitKind.savings), HabitState.kept);
      final id = await spend(500, category: leisure);
      expect(await state(HabitKind.savings), HabitState.watch);
      Future<Alert?> alert() async =>
          (await h.alerts.report(owner)).unread
              .where((a) => a.rule == AlertRule.savingsWithdrawn)
              .firstOrNull;
      expect((await alert())!.count, 2);
      await h.operations.cancel(
        ownerId: owner,
        idempotencyKey: key(),
        transactionId: id,
      );
      expect(await state(HabitKind.savings), HabitState.kept);
      expect((await alert())!.count, 1);
      final all = await h.cycles.derogations(owner);
      expect(all, hasLength(2));
      expect(all.singleWhere((x) => x.cancelled).amountMinor, 500);
      expect(all.singleWhere((x) => x.essential).amountMinor, 400);
    });

    test('plafond dépassé deux cycles de suite : signal et niveau '
        'exigeant', () async {
      Future<void> overspend() async {
        await h.plans.savePlan(
          ownerId: owner,
          idempotencyKey: key(),
          cycleStart: CycleCalendar([CycleCalendar.defaultSetting])
              .cycleOf(d(now.toIso8601String().substring(0, 10)))
              .start,
          expectedVersion: 0,
          lines: [
            PlanLine(
              envelopeId: main[EnvelopeCode.personalUsage]!,
              plannedMinor: 1000,
              capMinor: 1000,
            ),
          ],
        );
        await spend(
          1500,
          envelope: EnvelopeCode.personalUsage,
          category: leisure,
        );
      }

      await overspend();
      expect(await state(HabitKind.caps), HabitState.watch);
      expect((await h.habits.report(owner)).signals, isEmpty);
      now = noon('2026-11-12');
      await overspend();
      final r = await h.habits.report(owner);
      expect(r.signals.single.kind, HabitSignalKind.repeatedOverruns);
      expect(r.signals.single.labels, ['Personal Usage']);
      expect(r.level, CoachLevel.demanding);
      expect(
        (await h.alerts.report(owner)).unread.map((a) => a.rule),
        contains(AlertRule.habitSignal),
      );
      // Constat seul : la dépense suivante reste enregistrable.
      await spend(10, envelope: EnvelopeCode.personalUsage, category: leisure);
    });

    test('objectif alimenté pendant le cycle', () async {
      final id = await h.goals.create(
        ownerId: owner,
        idempotencyKey: key(),
        kind: GoalKind.goal,
        settings: const GoalSettings(label: 'Vélo fictif', targetMinor: 9000),
      );
      expect(await state(HabitKind.goals), HabitState.watch);
      await h.goals.reserve(
        ownerId: owner,
        idempotencyKey: key(),
        goalId: id,
        walletId: cash.id,
        fromEnvelopeId: main[EnvelopeCode.savings],
        amount: Money(1000, Currency.xaf),
      );
      expect(await state(HabitKind.goals), HabitState.kept);
      now = noon('2026-11-12');
      // Nouveau cycle sans revenu : rien n'est attendu.
      expect(await state(HabitKind.goals), HabitState.unknown);
    });

    test('achats : délai respecté ou non', () async {
      Future<void> buy(Duration wait) async {
        final id = await h.purchases.create(
          ownerId: owner,
          idempotencyKey: key(),
          details: PurchaseDetails(
            label: 'Casque fictif',
            amountMinor: 2000,
            envelopeId: main[EnvelopeCode.personalUsage]!,
          ),
        );
        now = now.add(wait);
        await h.purchases.decide(
          ownerId: owner,
          idempotencyKey: key(),
          purchaseId: id,
          buy: true,
        );
      }

      await buy(const Duration(hours: 12));
      expect(await state(HabitKind.purchases), HabitState.kept);
      await buy(const Duration(hours: 1));
      expect(await state(HabitKind.purchases), HabitState.watch);
      expect((await h.habits.report(owner)).signals, isEmpty);
      await buy(const Duration(hours: 1));
      expect(
        (await h.habits.report(owner)).signals.single.kind,
        HabitSignalKind.hastyPurchases,
      );
    });

    test('AC-101-01 : bilan de la semaine, vérification et note', () async {
      // Mardi 20 octobre : semaine du 12 au 18.
      await spend(
        700,
        envelope: EnvelopeCode.personalUsage,
        on: noon('2026-10-14'),
      );
      await spend(
        900,
        envelope: EnvelopeCode.personalUsage,
        on: noon('2026-10-19'),
      );
      var r = await h.habits.review(owner, ReviewKind.week);
      expect('${r.period}', '2026-10-12..2026-10-18');
      expect((r.facts.income, r.facts.expenses), (n(0), n(700)));
      expect((r.coveredDays, r.days), (1, 7));
      expect(r.wallets.single.checked, isFalse);
      await h.service.checkBalance(
        ownerId: owner,
        idempotencyKey: key(),
        walletId: cash.id,
        observed: Money(98400, Currency.xaf),
      );
      expect(
        (await h.habits.review(owner, ReviewKind.week)).wallets.single.checked,
        isTrue,
      );
      expect((await h.habits.report(owner)).weekDue, r.period);
      await expectLater(
        h.habits.confirmReview(
          owner,
          ReviewKind.week,
          r.period.start,
          note: 'x' * 281,
        ),
        throwsA(isA<WalletException>()),
      );
      await expectLater(
        h.habits.confirmReview(owner, ReviewKind.week, d('2026-10-05')),
        throwsArgumentError,
      );
      await h.habits.confirmReview(
        owner,
        ReviewKind.week,
        r.period.start,
        note: 'Note fictive',
      );
      r = await h.habits.review(owner, ReviewKind.week);
      expect(r.done!.note, 'Note fictive');
      expect((await h.habits.report(owner)).weekDue, isNull);
    });

    test('AC-102-01 : le bilan du mois ne clôture rien', () async {
      expect((await h.habits.report(owner)).cycleDue, isNull);
      now = noon('2026-11-12');
      final r = await h.habits.review(owner, ReviewKind.cycle);
      expect('${r.period}', '2026-10-09..2026-11-08');
      final stats = (await h.statistics.report(owner)).cycles
          .firstWhere((c) => c.cycle == r.period);
      expect(r.facts.income, stats.income);
      expect(r.facts.income, n(100000));
      final positions = await h.budget.overview(owner);
      await h.habits.confirmReview(owner, ReviewKind.cycle, r.period.start);
      expect((await h.habits.report(owner)).cycleDue, isNull);
      expect(await count('cycle_closures'), 0);
      expect(await h.cycles.closableCycle(owner), r.period);
      final after = await h.budget.overview(owner);
      expect(after.tithe.minor, positions.tithe.minor);
    });

    test('historique protégé : ni modification ni suppression', () async {
      await h.habits.confirmToday(owner);
      await h.habits.commit(owner, HabitKind.entry, on: true);
      for (final sql in [
        "UPDATE financial_reviews SET note = 'x'",
        'DELETE FROM financial_reviews',
        'DELETE FROM commitments',
        "UPDATE commitments SET kind = 'CAPS', ended_at = started_at",
      ]) {
        await expectLater(h.db.customStatement(sql), throwsA(anything));
      }
    });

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

    testWidgets('depuis la cloche : journée, engagement, bilan', (
      tester,
    ) async {
      WalletUiHarness.phoneSize(tester);
      await tester.pumpWidget(h.app());
      await h.settle(tester);
      await tap(tester, find.byKey(const Key('open-alerts')));
      await tap(tester, find.byKey(const Key('open-habits')));
      await tap(tester, find.byKey(const Key('confirm-today')));
      expect(find.byKey(const Key('today-done')), findsOneWidget);
      expect(
        find.text('Niveau du coach : Équilibré (adaptatif)'),
        findsOneWidget,
      );
      await tap(tester, find.text('Savings préservée'));
      await tap(tester, find.byKey(const Key('commit-SAVINGS')));
      await tester.scrollUntilVisible(
        find.byKey(const Key('commitment-SAVINGS')),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const Key('no-commitment')), findsNothing);
      await tap(tester, find.byKey(const Key('open-review-week')));
      expect(find.text('Du 12/10/2026 au 18/10/2026'), findsOneWidget);
      expect(find.text('Pas vérifié depuis le début'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('review-note')),
        'Note fictive',
      );
      await tap(tester, find.byKey(const Key('review-confirm')));
      expect(find.byKey(const Key('review-done')), findsOneWidget);
      expect(find.text('Note fictive'), findsOneWidget);
    });

    testWidgets('DM-19 : verset masqué ; niveau réglable', (tester) async {
      WalletUiHarness.phoneSize(tester);
      await tester.pumpWidget(h.app(home: const HabitsScreen()));
      await h.settle(tester);
      await tester.scrollUntilVisible(
        find.byKey(const Key('verse')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('Louis Segond 1910'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(h.app(home: const AlertSettingsScreen()));
      await h.settle(tester);
      await tap(tester, find.byKey(const Key('level-DEMANDING')));
      expect(
        await tester.runAsync(() => h.habits.chosenLevel(owner)),
        CoachLevel.demanding,
      );
      await tap(tester, find.byKey(const Key('level-ADAPTIVE')));
      expect(await tester.runAsync(() => h.habits.chosenLevel(owner)), isNull);
      await tap(tester, find.byKey(const Key('spiritual')));
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(h.app(home: const HabitsScreen()));
      await h.settle(tester);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('open-derogations')), findsOneWidget);
      expect(find.byKey(const Key('verse')), findsNothing);
    });

    testWidgets('AC-099-01 : dérogations, motifs et filtres', (tester) async {
      await tester.runAsync(() async {
        await spend(400, category: essential);
        await spend(500, category: leisure);
      });
      WalletUiHarness.phoneSize(tester);
      await tester.pumpWidget(h.app(home: const DerogationsScreen()));
      await h.settle(tester);
      expect(find.text('Total : ${formatXaf(n(900))}'), findsOneWidget);
      expect(find.text('Motif fictif 400'), findsOneWidget);
      await tap(tester, find.byKey(const Key('derogations-other')));
      expect(find.text('Motif fictif 400'), findsNothing);
      expect(find.text('Motif fictif 500'), findsOneWidget);
    });

    testWidgets('petit écran et grands caractères : aucun débordement', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await h.habits.setLevel(owner, CoachLevel.demanding);
        for (final k in HabitKind.values) {
          await h.habits.commit(owner, k, on: true);
        }
        await spend(400, category: leisure);
        await spend(500, category: leisure);
        await h.operations.recordIncome(
          ownerId: owner,
          idempotencyKey: key(),
          walletId: cash.id,
          amount: Money(999999999999, Currency.xaf),
          occurredAt: noon('2026-10-14'),
        );
      });
      tester.view
        ..physicalSize = const Size(720, 1280)
        ..devicePixelRatio = 2;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      for (final home in const [
        HabitsScreen(),
        ReviewScreen(kind: ReviewKind.week),
        ReviewScreen(kind: ReviewKind.cycle),
        DerogationsScreen(),
      ]) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(h.app(home: home));
        await h.settle(tester);
        expect(find.byType(CircularProgressIndicator), findsNothing);
        for (var i = 0; i < 8; i++) {
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, -400),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$home');
        }
      }
    });
  });
}
