import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/backup/backup_reminder.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/goal.dart';
import 'package:financial_assistant/features/budget/presentation/cycle_screen.dart';
import 'package:financial_assistant/features/coach/domain/alert.dart';
import 'package:financial_assistant/features/coach/domain/habits.dart';
import 'package:financial_assistant/features/coach/presentation/alert_texts.dart';
import 'package:financial_assistant/features/coach/presentation/alerts_screen.dart';
import 'package:financial_assistant/features/obligations/domain/obligation.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

import '../../support/wallet_ui_harness.dart';
import '../budget/cycle_test.dart' show d, noon;

Cycle cycle(List<Object?> v) => Cycle(d(v[0]! as String), d(v[1]! as String));

/// Faits d'un cas JSON ; une clé absente prend la valeur neutre.
CoachFacts factsOf(Map<String, Object?> c) {
  final f = c['facts']! as Map<String, Object?>;
  final today = d(c['today']! as String);
  List<List<Object?>> rows(String k) => [
    for (final r in f[k] as List<Object?>? ?? const []) r! as List<Object?>,
  ];
  List<BalanceFact> balances(String k) => [
    for (final r in rows(k))
      (
        id: r[0]! as String,
        label: r[0]! as String,
        balance: BigInt.parse(r[1]! as String),
      ),
  ];
  final habits = f['habits'] as Map<String, Object?>? ?? const {};
  List<Object?> list(String k) => habits[k] as List<Object?>? ?? const [];
  final withdrawals = f['withdrawals'] as List<Object?>? ?? const [0, '0'];
  return CoachFacts(
    today: today,
    hour: c['hour'] as int? ?? 12,
    cycle: CycleCalendar([CycleCalendar.defaultSetting]).cycleOf(today),
    hasData: f['has_data'] as bool? ?? true,
    recordedToday: f['recorded_today'] as bool? ?? true,
    mismatched: [
      for (final id in f['mismatched'] as List<Object?>? ?? const [])
        (id: id! as String, label: id as String),
    ],
    wallets: balances('wallets'),
    envelopes: balances('envelopes'),
    caps: [
      for (final r in rows('caps'))
        (
          id: r[0]! as String,
          label: r[0]! as String,
          consumed: BigInt.parse(r[1]! as String),
          cap: r[2]! as int,
          reached: r[3]! as bool,
        ),
    ],
    withdrawals: (
      count: withdrawals[0]! as int,
      amount: BigInt.parse(withdrawals[1]! as String),
    ),
    tithe: BigInt.parse(f['tithe'] as String? ?? '0'),
    closable: f['closable'] == null
        ? null
        : cycle(f['closable']! as List<Object?>),
    dues: [
      for (final r in rows('dues'))
        (
          id: r[0]! as String,
          label: r[0]! as String,
          incoming: false,
          on: d(r[1]! as String),
          amount: BigInt.one,
          route: '/schedule',
        ),
    ],
    lateGoals: [
      for (final r in rows('late_goals'))
        (
          id: r[0]! as String,
          label: r[0]! as String,
          dueOn: d(r[1]! as String),
          remaining: BigInt.one,
        ),
    ],
    readyPurchases: [
      for (final r in rows('ready_purchases'))
        (
          id: r[0]! as String,
          label: r[0]! as String,
          version: r[1]! as int,
          amount: BigInt.one,
        ),
    ],
    habits: (
      level: CoachLevel.values.firstWhere(
        (l) => l.code == (habits['level'] ?? 'BALANCED'),
      ),
      slipping: [for (final k in list('slipping')) HabitKind.fromCode('$k')],
      signals: [
        for (final k in list('signals'))
          HabitSignal(HabitSignalKind.fromCode('$k'), 2),
      ],
      weekDue: list('week_due').isEmpty ? null : cycle(list('week_due')),
      cycleDue: list('cycle_due').isEmpty ? null : cycle(list('cycle_due')),
    ),
    backup: (
      due: f['backup_due'] as bool? ?? f.containsKey('backup_days'),
      days: f['backup_days'] as int?,
    ),
  );
}

/// Moteur de règles et centre d'alertes (V0.5 lot 1, ADR-097). Données
/// fictives.
void main() {
  group('catalogue (contracts/coach/alerts.json)', () {
    final json = jsonDecode(
      File('../contracts/coach/alerts.json').readAsStringSync(),
    ) as Map<String, Object?>;
    final cases = [
      for (final c in json['cases']! as List<Object?>)
        c! as Map<String, Object?>,
    ];

    test('version du catalogue et chaque règle couverte', () {
      expect(json['catalog_version'], AlertRule.catalogVersion);
      final covered = {
        for (final c in cases)
          for (final k in c['expected']! as List<Object?>)
            (k! as String).split('|').first,
      };
      expect(covered, {for (final r in AlertRule.values) r.code});
    });

    for (final c in cases) {
      test('${c['name']}', () {
        final alerts = evaluateAlerts(factsOf(c));
        expect([for (final a in alerts) a.key], c['expected']);
        // AC-105-01 : constat, règle et hypothèse toujours présents.
        for (final a in alerts) {
          final t = ruleText(a.rule);
          for (final s in [alertFinding(a), t.name, t.rule, t.hypothesis]) {
            expect(s.trim(), isNotEmpty);
            expect(s, isNot(contains('null')));
          }
        }
      });
    }
  });

  group('service et écrans', () {
    late WalletUiHarness h;
    late String owner;
    late Wallet cash;
    late DateTime now;

    setUp(() async {
      // Dimanche, 19 h à Douala.
      now = DateTime.utc(2026, 10, 25, 18);
      h = WalletUiHarness(clock: () => now);
      owner = await h.service.bootstrap();
      cash = await h.service.createWallet(
        ownerId: owner,
        idempotencyKey: 'alert-wallet',
        label: 'Caisse',
        type: WalletType.cash,
        occurredAt: noon('2026-10-10'),
      );
      await h.operations.recordIncome(
        ownerId: owner,
        idempotencyKey: 'alert-income',
        walletId: cash.id,
        amount: Money(100000, Currency.xaf),
        occurredAt: noon('2026-10-10'),
      );
    });
    tearDown(() => h.close());

    Future<List<AlertRule>> unread() async => [
      for (final a in (await h.alerts.report(owner)).unread) a.rule,
    ];
    Future<int> changes() async =>
        (await h.db.customSelect('SELECT total_changes() AS n').getSingle())
            .read<int>('n');

    test(
      'faits réels : sauvegarde, dîme, saisie ; calculer n\'écrit rien',
      () async {
        final before = await changes();
        expect(await unread(), [
          AlertRule.backupOld,
          AlertRule.weeklyReview,
          AlertRule.titheSunday,
          AlertRule.dailyEntry,
        ]);
        expect(await changes(), before);
        await recordBackupEvent(h.db, now);
        await h.operations.recordExpense(
          ownerId: owner,
          idempotencyKey: 'alert-expense',
          walletId: cash.id,
          amount: Money(500, Currency.xaf),
          occurredAt: now,
        );
        expect(await unread(), [AlertRule.weeklyReview, AlertRule.titheSunday]);
      },
    );

    test(
      'AC-109-01 : malgré les alertes, la dépense est enregistrée',
      () async {
        await h.operations.recordExpense(
          ownerId: owner,
          idempotencyKey: 'alert-negative',
          walletId: cash.id,
          amount: Money(150000, Currency.xaf),
          occurredAt: now,
          confirmNegativeBalance: true,
        );
        final report = await h.alerts.report(owner);
        final a = report.unread.firstWhere(
          (a) => a.rule == AlertRule.walletNegative,
        );
        expect(a.subject, 'Caisse');
        expect(a.amount, BigInt.from(-50000));
        expect(await unread(), contains(AlertRule.envelopeDeficit));
      },
    );

    test('échéance et objectif en retard, avec leur écran', () async {
      await h.obligations.create(
        ownerId: owner,
        idempotencyKey: 'alert-debt',
        kind: ObligationKind.debt,
        counterparty: 'Ami fictif',
        amount: Money(4000, Currency.xaf),
        occurredAt: noon('2026-10-11'),
        walletId: cash.id,
        dueOn: d('2026-10-30'),
      );
      final goal = await h.goals.create(
        ownerId: owner,
        idempotencyKey: 'alert-goal',
        kind: GoalKind.goal,
        settings: GoalSettings(
          label: 'Vélo fictif',
          targetMinor: 1000,
          dueOn: d('2026-10-30'),
        ),
      );
      expect(await unread(), contains(AlertRule.dueSoon));
      now = noon('2026-10-31');
      final late = (await h.alerts.report(owner)).unread;
      expect(
        late.map((a) => a.rule),
        containsAll([AlertRule.dueLate, AlertRule.goalLate]),
      );
      expect(
        late.firstWhere((a) => a.rule == AlertRule.goalLate).route,
        '/goals/$goal',
      );
      expect(late.map((a) => a.rule), isNot(contains(AlertRule.dueSoon)));
    });

    test('AC-106-01 : lue une fois, plus comptée ; rappelée à la situation '
        'suivante', () async {
      final tithe = (await h.alerts.report(owner)).unread
          .firstWhere((a) => a.rule == AlertRule.titheSunday);
      await h.alerts.markRead(owner, [tithe]);
      await h.alerts.markRead(owner, [tithe]);
      final r = await h.alerts.report(owner);
      expect(r.read.map((a) => a.key), [tithe.key]);
      expect(r.unread.map((a) => a.rule), isNot(contains(tithe.rule)));
      now = noon('2026-11-01');
      expect(await unread(), contains(AlertRule.titheSunday));
    });

    test(
      'AC-110-01 : désactiver et réactiver ; essentielles protégées',
      () async {
        await h.alerts.setRule(owner, AlertRule.dailyEntry, on: false);
        expect(await unread(), isNot(contains(AlertRule.dailyEntry)));
        await h.alerts.setRule(owner, AlertRule.dailyEntry, on: true);
        expect(await unread(), contains(AlertRule.dailyEntry));
        expect(
          () => h.alerts.setRule(owner, AlertRule.backupOld, on: false),
          throwsArgumentError,
        );
      },
    );

    test('AC-021-01 : sans dimension spirituelle, aucun rappel de dîme ; '
        'répartition inchangée', () async {
      final before = await h.budget.overview(owner);
      await h.alerts.setSpiritual(owner, on: false);
      expect(await unread(), isNot(contains(AlertRule.titheSunday)));
      final after = await h.budget.overview(owner);
      expect(after.tithe.minor, before.tithe.minor);
      expect(await h.budget.policies(owner), hasLength(1));
      await h.alerts.setSpiritual(owner, on: true);
      expect(await unread(), contains(AlertRule.titheSunday));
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

    testWidgets('cloche, explication, lecture, réglages', (tester) async {
      WalletUiHarness.phoneSize(tester);
      await tester.pumpWidget(h.app());
      await h.settle(tester);
      expect(find.byTooltip('Coach : 4 alerte(s) non lue(s)'), findsOneWidget);
      await tap(tester, find.byKey(const Key('tab-coach')));
      await tap(tester, find.text('Dîme à verser'));
      expect(find.textContaining('Règle : Rappel le dimanche'), findsOneWidget);
      expect(find.textContaining('À savoir : '), findsOneWidget);
      await tap(tester, find.text('Marquer comme lue'));
      expect(find.text('Déjà lues, toujours vraies (1)'), findsOneWidget);
      await tap(tester, find.byKey(const Key('read-all')));
      expect(find.byKey(const Key('no-alert')), findsOneWidget);
      await tap(tester, find.byKey(const Key('alert-settings')));
      await tap(tester, find.byKey(const Key('spiritual')));
      await tester.scrollUntilVisible(
        find.byKey(const Key('rule-BACKUP_OLD')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        tester
            .widget<SwitchListTile>(find.byKey(const Key('rule-BACKUP_OLD')))
            .onChanged,
        isNull,
      );
      await tester.back();
      await h.settle(tester);
      expect(find.text('Déjà lues, toujours vraies (3)'), findsOneWidget);
    });

    testWidgets('dimension spirituelle désactivée : rappel absent du cycle', (
      tester,
    ) async {
      WalletUiHarness.phoneSize(tester);
      await tester.pumpWidget(h.app(home: const CycleScreen()));
      await h.settle(tester);
      expect(find.byKey(const Key('tithe-reminder')), findsOneWidget);
      await tester.runAsync(() => h.alerts.setSpiritual(owner, on: false));
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(h.app(home: const CycleScreen()));
      await h.settle(tester);
      expect(find.byKey(const Key('tithe-reminder')), findsNothing);
    });

    testWidgets('petit écran et grands caractères : aucun débordement', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(720, 1280)
        ..devicePixelRatio = 2;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      for (final home in [const AlertsScreen(), const AlertSettingsScreen()]) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(h.app(home: home));
        await h.settle(tester);
        expect(find.byType(CircularProgressIndicator), findsNothing);
        if (home is AlertsScreen) {
          await tap(tester, find.text('Sauvegarde à faire'));
        }
        for (var i = 0; i < 6; i++) {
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
