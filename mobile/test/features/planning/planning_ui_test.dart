import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/features/planning/domain/recurrence.dart';
import 'package:financial_assistant/features/planning/presentation/occurrence_screen.dart';
import 'package:financial_assistant/features/planning/presentation/recurrence_detail_screen.dart';
import 'package:financial_assistant/features/planning/presentation/recurrence_form_screen.dart';
import 'package:financial_assistant/features/planning/presentation/recurrences_screen.dart';
import 'package:financial_assistant/features/planning/presentation/schedule_card.dart';
import 'package:financial_assistant/features/planning/presentation/schedule_screen.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

import '../../support/wallet_ui_harness.dart';

/// Récurrences et échéancier : écrans réels, base en mémoire, données
/// fictives.
void main() {
  late WalletUiHarness h;
  late String owner;
  late Wallet cash;

  setUp(() async {
    h = WalletUiHarness();
    owner = await h.service.bootstrap();
    cash = await h.service.createWallet(
      ownerId: owner,
      idempotencyKey: 'ui-plan-wallet',
      label: 'Caisse',
      type: WalletType.cash,
      occurredAt: DateTime.now().toUtc(),
      opening: Money(50000, Currency.xaf),
    );
  });
  tearDown(() => h.close());

  Future<int> transactions() async =>
      (await h.db
              .customSelect('SELECT count(*) AS n FROM transactions')
              .getSingle())
          .read<int>('n');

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

  testWidgets('créer, confirmer, ignorer', (tester) async {
    WalletUiHarness.phoneSize(tester);
    await tester.pumpWidget(h.app());
    await h.settle(tester);
    expect(find.byKey(const Key('dashboard-schedule')), findsNothing);
    await tap(tester, find.byKey(const Key('tab-planning')));
    await tap(tester, find.byKey(const Key('open-schedule')));
    await tap(tester, find.byKey(const Key('open-recurrences')));
    await tap(tester, find.byKey(const Key('add-recurrence')));
    await tester.enterText(
      find.byKey(const Key('rec-label')),
      'Abonnement fictif',
    );
    await tester.enterText(find.byKey(const Key('rec-amount')), '3000');
    await tap(tester, find.byKey(const Key('rec-wallet')));
    await tap(tester, find.text('Caisse').last);
    final before = await tester.runAsync(transactions);
    await tap(tester, find.byKey(const Key('rec-submit')));
    expect(await tester.runAsync(transactions), before);

    // Échéance du jour : rappelée sur l'accueil.
    await tester.back();
    await h.settle(tester);
    await tester.back();
    await h.settle(tester);
    await tap(tester, find.byKey(const Key('tab-home')));
    expect(find.text('1 dans les 7 jours'), findsOneWidget);
    await tap(tester, find.byKey(const Key('dashboard-schedule')));
    await tap(tester, find.byKey(const Key('open-recurrences')));

    await tap(tester, find.byKey(const Key('recurrence-Abonnement fictif')));
    final today = h.recurrences.today();
    await tap(tester, find.byKey(Key('due-$today')));
    await tester.enterText(find.byKey(const Key('occ-amount')), '3200');
    await tap(tester, find.byKey(const Key('occ-confirm')));
    expect(await tester.runAsync(transactions), before! + 1);
    expect(
      find.textContaining('Réel : ${formatXaf(BigInt.from(3200))}'),
      findsOneWidget,
    );

    await tap(tester, find.byIcon(Icons.schedule).first);
    await tap(tester, find.byKey(const Key('occ-skip')));
    await tap(tester, find.text('Ignorer').last);
    expect(find.text('Ignorée'), findsOneWidget);
    expect(await tester.runAsync(transactions), before + 1);
    await tap(tester, find.byKey(const Key('rec-stop')));
    await tap(tester, find.text('Arrêter').last);
    expect(find.textContaining('Terminée'), findsOneWidget);
  });

  testWidgets('petit écran et grands caractères : aucun débordement', (
    tester,
  ) async {
    final today = h.recurrences.today();
    for (final kind in RecurrenceKind.values) {
      await h.recurrences.create(
        ownerId: owner,
        idempotencyKey: 'ui-plan-long-${kind.code}',
        kind: kind,
        label: 'Récurrence fictive au nom particulièrement long',
        amount: Money(123456789, Currency.xaf),
        rule: RecurrenceRule(
          unit: RecurrenceUnit.week,
          every: 1,
          firstOn: today,
        ),
        walletId: cash.id,
      );
    }
    final id = (await h.recurrences.recurrences(owner)).first.id;
    await h.recurrences.confirm(
      ownerId: owner,
      idempotencyKey: 'ui-plan-long-done',
      recurrenceId: id,
      dueOn: today,
      walletId: cash.id,
      amount: Money(40000, Currency.xaf),
      occurredAt: DateTime.now().toUtc(),
    );
    tester.view
      ..physicalSize = const Size(720, 1280)
      ..devicePixelRatio = 2;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    for (final home in [
      const ScheduleScreen(),
      const RecurrencesScreen(),
      const RecurrenceFormScreen(),
      RecurrenceFormScreen(recurrenceId: id),
      RecurrenceDetailScreen(recurrenceId: id),
      OccurrenceScreen(recurrenceId: id, dueOn: today.addDays(7)),
      const Scaffold(body: SingleChildScrollView(child: ScheduleCard())),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(h.app(home: home));
      await h.settle(tester);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      for (var i = 0; i < 3; i++) {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull, reason: '$home');
    }
  });
}
