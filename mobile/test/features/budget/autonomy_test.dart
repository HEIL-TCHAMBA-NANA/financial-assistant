import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/features/budget/domain/autonomy.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/goal.dart';
import 'package:financial_assistant/features/budget/domain/income.dart';
import 'package:financial_assistant/features/budget/domain/income_outlook.dart';
import 'package:financial_assistant/features/budget/presentation/autonomy_screen.dart';
import 'package:financial_assistant/features/obligations/domain/obligation.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

import '../../support/wallet_ui_harness.dart';
import 'cycle_test.dart' show d, noon;

BigInt n(int v) => BigInt.from(v);
String xaf(int v) => formatXaf(n(v));

IncomeSource source(
  IncomeNature nature, {
  Season? season,
  bool archived = false,
}) => IncomeSource(
  id: '$nature$season$archived',
  label: 'Source fictive',
  nature: nature,
  season: season,
  archived: archived,
);

final seasonal = source(IncomeNature.seasonal, season: const Season(9, 5));

IncomeOutlook outlookOf(
  String today, {
  List<IncomeSource> sources = const [],
  List<(String, int)> upcoming = const [],
  bool received = false,
}) => IncomeOutlook(
  today: d(today),
  calendar: CycleCalendar([CycleCalendar.defaultSetting]),
  sources: sources,
  upcoming: [for (final (on, v) in upcoming) (on: d(on), minor: v)],
  receivedInCycle: received,
);

AutonomyReport reportOf(
  IncomeOutlook outlook, {
  int? needs = 10000,
  int available = 0,
  int? transition = 0,
  int? emergency = 0,
  int basisPoints = 5000,
}) => AutonomyReport(
  today: outlook.today,
  needs: needs == null ? null : MonthlyNeeds.chosen(n(needs)),
  reserves: Reserves(
    available: n(available),
    transition: transition == null ? null : n(transition),
    emergency: emergency == null ? null : n(emergency),
    otherSavings: n(70000),
    tithe: n(8000),
    unassigned: n(9000),
  ),
  outlook: outlook.next(AutonomyReport.horizon),
  incomeBasisPoints: basisPoints,
  netWorth: NetWorth(
    treasury: n(50000),
    obligations: (
      debts: n(60000),
      receivables: n(4000),
      lateReceivables: n(1000),
    ),
  ),
);

/// Autonomie, périodes sans revenu et patrimoine (V0.4 lot 4, ADR-096).
/// Données fictives. Cycles du 9 au 8.
void main() {
  group('revenus prévisibles', () {
    test('inconnu, absent, possible et enregistré sont distingués', () {
      IncomeSignal first(IncomeOutlook o) => o.next(1).single.signal;
      expect(first(outlookOf('2026-07-20')), IncomeSignal.unknown);
      expect(
        first(
          outlookOf('2026-07-20', sources: [source(IncomeNature.occasional)]),
        ),
        IncomeSignal.unknown,
      );
      expect(
        first(outlookOf('2026-07-20', sources: [seasonal])),
        IncomeSignal.none,
      );
      expect(
        first(
          outlookOf(
            '2026-07-20',
            sources: [seasonal, source(IncomeNature.regular)],
          ),
        ),
        IncomeSignal.possible,
      );
      expect(
        first(
          outlookOf(
            '2026-07-20',
            sources: [seasonal, source(IncomeNature.regular, archived: true)],
          ),
        ),
        IncomeSignal.none,
      );
      expect(
        first(outlookOf('2026-07-20', sources: [seasonal], received: true)),
        IncomeSignal.recorded,
      );
      expect(
        first(
          outlookOf(
            '2026-07-20',
            sources: [seasonal],
            upcoming: [('2026-08-08', 500), ('2026-07-19', 900)],
          ),
        ),
        IncomeSignal.recorded,
      );
    });

    test('passé ignoré ; chaque revenu dans son cycle', () {
      final cycles = outlookOf(
        '2026-10-20',
        upcoming: [
          ('2026-10-19', 1),
          ('2026-11-08', 20),
          ('2026-11-09', 300),
          ('2026-12-08', 4000),
        ],
      ).next(3);
      expect(cycles.map((c) => c.upcoming), [n(20), n(4300), n(0)]);
    });
  });

  group('autonomie (US-087)', () {
    final o = outlookOf('2026-10-20');

    test('AC-087-01 : réserves mobilisables / besoins, tronqué', () {
      final r = reportOf(
        o,
        available: 20000,
        transition: 15999,
        emergency: 10000,
      );
      expect(r.reserves.mobilizable, n(45999));
      expect(r.tenthsOfMonth, n(45));
      expect(autonomyText(r.tenthsOfMonth), '4,5 mois');
      expect(autonomyText(n(30)), '3 mois');
    });

    test('dépenses inconnues : tout est indéterminé, jamais zéro', () {
      final r = reportOf(o, needs: null, available: 20000);
      expect(r.tenthsOfMonth, isNull);
      expect(r.scenario(ScenarioKind.stop), isNull);
      final t = r.transition(months: 3);
      expect([t.target, t.missing, t.perCycle], everyElement(isNull));
      expect(t.alert, isFalse);
    });

    test('déficit : 0 mois ; réserve introuvable non comptée', () {
      expect(reportOf(o, available: -5000).tenthsOfMonth, n(0));
      expect(
        reportOf(
          o,
          available: 10000,
          transition: null,
          emergency: null,
        ).tenthsOfMonth,
        n(10),
      );
    });
  });

  group('fonds de transition', () {
    test('AC-080, §6 : cible et contribution par cycle avec revenu', () {
      // Saison de septembre à mai : sans revenu du 9 juin au 8 août.
      final r = reportOf(
        outlookOf('2027-02-20', sources: [seasonal], received: true),
        transition: 5000,
      );
      expect(r.gap, (start: 4, length: 2));
      final t = r.transition();
      expect(t.target, n(20000));
      expect(t.missing, n(15000));
      // Le cycle en cours a déjà reçu son revenu : il reste mars à mai.
      expect(t.fundingCycles, 3);
      expect(t.perCycle, n(5000));
      expect(r.transition(months: 4).perCycle, n(11667));
    });

    test('période commencée : alerte, jamais de division par zéro', () {
      final r = reportOf(outlookOf('2026-07-01', sources: [seasonal]));
      expect(r.gap!.start, 0);
      final t = r.transition();
      expect(t.fundingCycles, 0);
      expect(t.alert, isTrue);
      expect(t.perCycle, isNull);
    });

    test('réserve suffisante : rien à ajouter, aucune alerte', () {
      final t = reportOf(
        outlookOf('2026-07-01', sources: [seasonal]),
        transition: 90000,
      ).transition();
      expect(t.missing, n(0));
      expect(t.perCycle, n(0));
      expect(t.alert, isFalse);
    });

    test('début inconnu : contribution indéterminée', () {
      final r = reportOf(outlookOf('2026-10-20'));
      expect(r.gap, isNull);
      expect(r.transition().months, isNull);
      final t = r.transition(months: 2);
      expect(t.missing, n(20000));
      expect(t.perCycle, isNull);
      expect(t.alert, isFalse);
    });
  });

  group('scénarios (US-081)', () {
    // Premier jour du cycle : besoin entier. Sans revenu en juin et juillet,
    // puis 30 000 par cycle, dont la moitié compte.
    final o = outlookOf(
      '2027-06-09',
      sources: [seasonal],
      upcoming: [
        for (
          var (y, mo) = (2027, 8);
          y < 2030;
          (y, mo) = mo == 12 ? (y + 1, 1) : (y, mo + 1)
        )
          ('$y-${'$mo'.padLeft(2, '0')}-15', 30000),
      ],
    );

    test('normal, tardif, arrêt', () {
      final r = reportOf(o, available: 25000);
      expect(r.gap, (start: 0, length: 2));
      final normal = r.scenario(ScenarioKind.normal)!;
      expect(normal.runsOutIn, isNull);
      expect(normal.missing, n(0));
      // 25 000 − 3 × 10 000.
      for (final s in [
        r.scenario(ScenarioKind.late)!,
        r.scenario(ScenarioKind.stop)!,
      ]) {
        expect(s.runsOutIn!.start, d('2027-08-09'));
        expect(s.missing, n(5000));
      }
    });

    test('le retard choisi compte', () {
      final r = reportOf(o, available: 35000);
      expect(r.scenario(ScenarioKind.late)!.runsOutIn, isNull);
      final two = r.scenario(ScenarioKind.late, delay: 2)!;
      expect(two.runsOutIn!.start, d('2027-09-09'));
      expect(two.missing, n(5000));
    });

    test('cycle en cours au prorata ; montant inconnu signalé', () {
      // 16 jours restants sur 31 (9 octobre au 8 novembre) : 5 162.
      final r = reportOf(
        outlookOf('2026-10-24', sources: [source(IncomeNature.regular)]),
        available: 5161,
      );
      expect(r.hasUnknownIncome, isTrue);
      final s = r.scenario(ScenarioKind.normal)!;
      expect(s.runsOutIn!.start, d('2026-10-09'));
      expect(s.missing, n(1));
    });
  });

  test('AC-086-01 : liquidités + créances − dettes, négatif possible', () {
    expect(reportOf(outlookOf('2026-10-20')).netWorth.total, n(-6000));
  });

  group('service et écrans', () {
    late WalletUiHarness h;
    late String owner;
    late Wallet cash;
    late DateTime now;

    setUp(() async {
      now = noon('2026-10-20');
      h = WalletUiHarness(clock: () => now);
      owner = await h.service.bootstrap();
      cash = await h.service.createWallet(
        ownerId: owner,
        idempotencyKey: 'autonomy-wallet',
        label: 'Caisse',
        type: WalletType.cash,
        occurredAt: noon('2026-10-10'),
      );
      await h.operations.recordIncome(
        ownerId: owner,
        idempotencyKey: 'autonomy-income',
        walletId: cash.id,
        amount: Money(100000, Currency.xaf),
        occurredAt: noon('2026-10-10'),
      );
      await h.incomes.saveSource(
        ownerId: owner,
        idempotencyKey: 'autonomy-source',
        label: 'Cours fictifs',
        nature: IncomeNature.seasonal,
        season: const Season(9, 5),
      );
    });
    tearDown(() => h.close());

    Future<String> emergency() async {
      final all = await h.budget.envelopes(owner);
      return h.goals.create(
        ownerId: owner,
        idempotencyKey: 'autonomy-emergency',
        kind: GoalKind.emergency,
        settings: const GoalSettings(
          label: 'Réserve sûre',
          months: 3,
          monthlyMinor: 20000,
        ),
        envelopeId: all.firstWhere((e) => e.label == 'Urgence').id,
      );
    }

    test('réserves : reste de Savings, dîme et non affecté exclus ; rien '
        'n\'est écrit', () async {
      final id = await emergency();
      final all = await h.budget.envelopes(owner);
      String envelope(String label) =>
          all.firstWhere((e) => e.label == label).id;
      await h.goals.reserve(
        ownerId: owner,
        idempotencyKey: 'autonomy-reserve',
        goalId: id,
        walletId: cash.id,
        fromEnvelopeId: envelope('Savings'),
        amount: Money(7000, Currency.xaf),
      );
      await h.budget.reallocate(
        ownerId: owner,
        idempotencyKey: 'autonomy-transition',
        walletId: cash.id,
        fromEnvelopeId: envelope('Savings'),
        toEnvelopeId: envelope('Transition'),
        amount: Money(3000, Currency.xaf),
      );
      await h.obligations.create(
        ownerId: owner,
        idempotencyKey: 'autonomy-debt',
        kind: ObligationKind.debt,
        counterparty: 'Ami fictif',
        amount: Money(40000, Currency.xaf),
        occurredAt: noon('2026-10-11'),
        walletId: cash.id,
      );
      Future<int> changes() async =>
          (await h.db.customSelect('SELECT total_changes() AS n').getSingle())
              .read<int>('n');
      final before = await changes();
      final r = await h.autonomy.report(owner);
      expect(await changes(), before);
      final s = r.reserves;
      expect(s.available, n(50000));
      // Fonds d'urgence retrouvé par son objectif, même renommé.
      expect(s.emergency, n(7000));
      expect(s.transition, n(3000));
      expect(s.mobilizable, n(60000));
      expect(s.otherSavings, n(30000));
      expect(s.tithe, n(10000));
      expect(s.unassigned, n(40000));
      expect(r.tenthsOfMonth, n(30));
      expect(r.incomeBasisPoints, 5000);
      // L'emprunt augmente la trésorerie, pas le patrimoine.
      expect(r.netWorth.treasury, n(140000));
      expect(r.netWorth.total, n(100000));
    });

    test('AC-066-01 : la contribution ignore les cycles sans revenu', () async {
      Future<GoalView> goal(String key, CivilDay due) async {
        final id = await h.goals.create(
          ownerId: owner,
          idempotencyKey: 'autonomy-goal-$key',
          kind: GoalKind.goal,
          settings: GoalSettings(
            label: 'Projet $key',
            targetMinor: 100000,
            dueOn: due,
          ),
        );
        return (await h.goals.report(owner)).goals
            .firstWhere((g) => g.goal.id == id);
      }

      // D'octobre à août : 11 cycles, dont 2 sans revenu (juin et juillet).
      final g = await goal('A', d('2027-09-08'));
      expect(g.cyclesLeft, 11);
      expect(g.fundingCycles, 9);
      expect(g.perCycle, n(11112));
      now = noon('2027-06-20');
      final none = await goal('B', d('2027-07-20'));
      expect(none.fundingCycles, 0);
      expect(none.perCycle, isNull);
      expect(none.noIncomeBeforeDue, isTrue);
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

    testWidgets('depuis le cycle : sans données, indéterminée', (tester) async {
      WalletUiHarness.phoneSize(tester);
      await tester.pumpWidget(h.app());
      await h.settle(tester);
      await tap(tester, find.byKey(const Key('tab-planning')));
      await tap(tester, find.byKey(const Key('open-envelopes')));
      await tap(tester, find.byKey(const Key('open-cycle')));
      await tap(tester, find.byKey(const Key('open-autonomy')));
      expect(
        tester.widget<Text>(find.byKey(const Key('autonomy'))).data,
        'Indéterminée',
      );
      expect(find.textContaining('2 cycle(s), du'), findsOneWidget);
    });

    testWidgets('durée choisie, scénarios et patrimoine', (tester) async {
      await tester.runAsync(emergency);
      WalletUiHarness.phoneSize(tester);
      await tester.pumpWidget(h.app(home: const AutonomyScreen()));
      await h.settle(tester);
      // 50 000 disponibles / 20 000 par mois.
      expect(find.text('2,5 mois'), findsOneWidget);
      expect(find.text(xaf(40000)), findsWidgets);
      await tap(tester, find.byKey(const Key('months')));
      await tap(tester, find.text('5 cycle(s)').last);
      expect(find.text(xaf(100000)), findsWidgets);
      await tester.scrollUntilVisible(
        find.byKey(const Key('net-worth')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('net-worth')),
          matching: find.text(xaf(100000)),
        ),
        findsOneWidget,
      );
    });

    testWidgets('petit écran et grands caractères : aucun débordement', (
      tester,
    ) async {
      await tester.runAsync(emergency);
      tester.view
        ..physicalSize = const Size(720, 1280)
        ..devicePixelRatio = 2;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(h.app(home: const AutonomyScreen()));
      await h.settle(tester);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await tap(tester, find.byKey(const Key('reserves')));
      for (var i = 0; i < 12; i++) {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  });
}
