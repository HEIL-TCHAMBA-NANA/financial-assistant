import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/goal.dart';
import 'package:financial_assistant/features/budget/presentation/goal_detail_screen.dart';
import 'package:financial_assistant/features/budget/presentation/goal_form_screen.dart';
import 'package:financial_assistant/features/budget/presentation/goal_reserve_screen.dart';
import 'package:financial_assistant/features/budget/presentation/goals_screen.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

import '../../support/wallet_ui_harness.dart';

/// Objectifs : écrans réels, base en mémoire, données fictives.
void main() {
  late WalletUiHarness h;
  late String owner;

  setUp(() async {
    h = WalletUiHarness();
    owner = await h.service.bootstrap();
    await h.service.createWallet(
      ownerId: owner,
      idempotencyKey: 'ui-goal-wallet',
      label: 'Caisse',
      type: WalletType.cash,
      occurredAt: DateTime.now().toUtc(),
      opening: Money(50000, Currency.xaf),
    );
  });
  tearDown(() => h.close());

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

  String xaf(int v) => formatXaf(BigInt.from(v));

  testWidgets('créer, mettre de côté, suspendre, clôturer', (tester) async {
    WalletUiHarness.phoneSize(tester);
    await tester.pumpWidget(h.app());
    await h.settle(tester);
    await tap(tester, find.byKey(const Key('tab-planning')));
    await tap(tester, find.byKey(const Key('open-envelopes')));
    await tap(tester, find.byKey(const Key('open-goals')));
    await tap(tester, find.byKey(const Key('add-goal')));
    await tester.enterText(find.byKey(const Key('goal-label')), 'Vélo fictif');
    await tester.enterText(find.byKey(const Key('goal-target')), '40000');
    await tap(tester, find.byKey(const Key('goal-submit')));
    await tap(tester, find.byKey(const Key('goal-Vélo fictif')));
    await tap(tester, find.byKey(const Key('goal-reserve')));
    await tap(tester, find.byKey(const Key('reserve-source')));
    await tap(tester, find.textContaining('Non affecté').last);
    await tester.enterText(find.byKey(const Key('reserve-amount')), '50001');
    await tap(tester, find.byKey(const Key('reserve-submit')));
    expect(find.textContaining('pas assez d\'argent'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('reserve-amount')), '10000');
    await tap(tester, find.byKey(const Key('reserve-submit')));
    expect(
      tester.widget<Text>(find.byKey(const Key('goal-progress'))).data,
      contains('${xaf(10000)} sur ${xaf(40000)} (25'),
    );
    await tap(tester, find.byKey(const Key('goal-suspend')));
    expect(find.text('Reprendre'), findsOneWidget);
    await tap(tester, find.byKey(const Key('goal-close')));
    await tap(tester, find.text('Clôturer').last);
    expect(find.byKey(const Key('goal-reserve')), findsNothing);
    expect(find.text('Historique (3)'), findsOneWidget);
  });

  testWidgets('fonds d\'urgence : sous-enveloppe Urgence proposée, cible '
      'inconnue signalée', (tester) async {
    WalletUiHarness.phoneSize(tester);
    await tester.pumpWidget(h.app());
    await h.settle(tester);
    await tap(tester, find.byKey(const Key('tab-planning')));
    await tap(tester, find.byKey(const Key('open-envelopes')));
    await tap(tester, find.byKey(const Key('open-goals')));
    await tap(tester, find.byKey(const Key('add-emergency')));
    expect(find.text('Savings › Urgence'), findsOneWidget);
    await tap(tester, find.byKey(const Key('goal-submit')));
    expect(find.byKey(const Key('add-emergency')), findsNothing);
    expect(find.textContaining('cible inconnue'), findsOneWidget);
    await tap(tester, find.byKey(const Key('goal-Urgence')));
    await tap(tester, find.byKey(const Key('goal-edit')));
    await tester.enterText(find.byKey(const Key('goal-monthly')), '20000');
    await tap(tester, find.byKey(const Key('goal-submit')));
    expect(find.textContaining('sur ${xaf(60000)}'), findsOneWidget);
  });

  testWidgets('petit écran et grands caractères : aucun débordement', (
    tester,
  ) async {
    final due = DateTime.now().add(const Duration(days: 200));
    final id = await h.goals.create(
      ownerId: owner,
      idempotencyKey: 'ui-goal-long',
      kind: GoalKind.goal,
      settings: GoalSettings(
        label: 'Objectif fictif au nom particulièrement long à afficher',
        targetMinor: 123456789,
        dueOn: CivilDay(due.year, due.month, due.day),
      ),
    );
    tester.view
      ..physicalSize = const Size(720, 1280)
      ..devicePixelRatio = 2;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    for (final home in [
      const GoalsScreen(),
      const GoalFormScreen(),
      const GoalFormScreen(kind: GoalKind.emergency),
      GoalFormScreen(goalId: id),
      GoalDetailScreen(goalId: id),
      GoalReserveScreen(goalId: id),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(h.app(home: home));
      await h.settle(tester);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$home');
    }
  });
}
