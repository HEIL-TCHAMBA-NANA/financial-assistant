import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/app/planning_screen.dart';
import 'package:financial_assistant/app/dependencies.dart';
import 'package:financial_assistant/features/coach/presentation/coach_providers.dart';
import 'package:financial_assistant/core/backup/backup_reminder.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/core/security/security_store.dart';
import 'package:financial_assistant/core/ui/navigation.dart';
import 'package:financial_assistant/features/transactions/presentation/operation_form_screen.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

import '../support/wallet_ui_harness.dart';

/// Navigation à cinq onglets, accueil et saisie rapide (V1.0 lot 1,
/// ADR-100). Données fictives.
void main() {
  late WalletUiHarness h;
  late String owner;
  var seq = 0;
  String key() => 'nav-key-${(seq++).toString().padLeft(6, '0')}';

  setUp(() async {
    h = WalletUiHarness();
    owner = await h.service.bootstrap();
  });
  tearDown(() => h.close());

  Future<Wallet> wallet(String label) => h.service.createWallet(
    ownerId: owner,
    idempotencyKey: key(),
    label: label,
    type: WalletType.cash,
    occurredAt: DateTime.now().toUtc(),
    opening: Money(10000, Currency.xaf),
  );
  Future<void> income(Wallet w) => h.operations.recordIncome(
    ownerId: owner,
    idempotencyKey: key(),
    walletId: w.id,
    amount: Money(1000, Currency.xaf),
    occurredAt: DateTime.now().toUtc(),
  );

  Future<void> start(WidgetTester tester) async {
    WalletUiHarness.phoneSize(tester);
    await tester.pumpWidget(h.app());
    await h.settle(tester);
  }

  Future<void> tab(WidgetTester tester, AppTab t) async {
    await tester.tap(find.byKey(Key('tab-${t.name}')));
    await h.settle(tester);
  }

  Finder title(String text) =>
      find.descendant(of: find.byType(AppBar), matching: find.text(text));

  testWidgets('cinq onglets ; le retour ramène à l\'accueil', (tester) async {
    await start(tester);
    expect(find.byType(NavigationDestination), findsNWidgets(5));
    for (final (t, name) in [
      (AppTab.activity, 'Activité'),
      (AppTab.planning, 'Planification'),
      (AppTab.coach, 'Coach'),
    ]) {
      await tab(tester, t);
      expect(title(name), findsOneWidget);
      await tester.binding.handlePopRoute();
      await h.settle(tester);
      expect(title('Accueil'), findsOneWidget);
    }
    await tab(tester, AppTab.add);
    expect(title('Nouvelle opération'), findsOneWidget);
    await tester.back();
    await h.settle(tester);
    expect(title('Accueil'), findsOneWidget);
  });

  testWidgets('aucune impasse : chaque lien de Planification s\'ouvre et '
      'revient', (tester) async {
    await start(tester);
    await tab(tester, AppTab.planning);
    for (final k in [
      'open-cycle',
      'open-plan',
      'open-income',
      'open-envelopes',
      'plan-goals',
      'open-obligations',
      'open-schedule',
      'open-purchases',
      'plan-statistics',
      'plan-autonomy',
    ]) {
      final link = find.byKey(Key(k));
      if (link.evaluate().isEmpty) {
        await tester.scrollUntilVisible(
          link,
          200,
          scrollable: find.byType(Scrollable).first,
        );
      }
      await tester.ensureVisible(link);
      await tester.pumpAndSettle();
      await tester.tap(link);
      await h.settle(tester);
      expect(find.byType(PlanningScreen), findsNothing, reason: k);
      expect(find.byType(CircularProgressIndicator), findsNothing, reason: k);
      expect(find.textContaining('erreur est survenue'), findsNothing);
      await tester.back();
      await h.settle(tester);
      expect(find.byType(PlanningScreen), findsOneWidget, reason: k);
    }
  });

  testWidgets('accueil : le disponible n\'attend pas les alertes, puis '
      'l\'action prioritaire arrive', (tester) async {
    WalletUiHarness.phoneSize(tester);
    await tester.runAsync(() async {
      await wallet('Caisse');
      await h.operations.recordExpense(
        ownerId: await h.service.bootstrap(),
        idempotencyKey: 'depense-deficit',
        walletId: (await h.service.activeWallets(await h.service.bootstrap()))
            .single
            .id,
        amount: Money(100, Currency.xaf),
        occurredAt: DateTime.now().toUtc(),
        confirmNegativeBalance: true,
      );
    });
    // Alertes bloquées : le tableau de bord s'affiche quand même.
    await tester.pumpWidget(
      h.app(
        overrides: [
          alertTurnProvider.overrideWithValue(() => Completer<void>().future),
        ],
      ),
    );
    await h.settle(tester);
    expect(find.byKey(const Key('dashboard-available')), findsOneWidget);
    expect(find.byKey(const Key('priority')), findsNothing);
    // Ordre réel de l'application : les deux finissent par s'afficher.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(h.app(overrides: [alertsAfterHome]));
    await h.settle(tester);
    expect(find.byKey(const Key('dashboard-available')), findsOneWidget);
    expect(find.byKey(const Key('priority')), findsOneWidget);
  });

  testWidgets('premiers pas : étape suivante, puis carte absente', (
    tester,
  ) async {
    await start(tester);
    expect(find.text('Premiers pas : 0 sur 4'), findsOneWidget);
    await tester.tap(find.byKey(const Key('first-steps')));
    await h.settle(tester);
    expect(title('Nouveau portefeuille'), findsOneWidget);

    await tester.runAsync(() async {
      await income(await wallet('Caisse'));
      final store = SecurityStore(h.db);
      final k = await store.ensureRecoveryKey();
      await store.confirmRecoveryKey(k.id);
    });
    await tester.pumpWidget(const SizedBox());
    await start(tester);
    expect(find.text('Premiers pas : 3 sur 4'), findsOneWidget);
    expect(find.text('Faire une sauvegarde'), findsOneWidget);

    await tester.runAsync(() => recordBackupEvent(h.db, DateTime.now()));
    await tester.pumpWidget(const SizedBox());
    await start(tester);
    expect(find.byKey(const Key('first-steps')), findsNothing);
  });

  group('saisie rapide', () {
    String? proposed(WidgetTester tester) => tester
        .state<FormFieldState<String>>(find.byKey(const Key('op-wallet')))
        .value;

    Future<void> form(WidgetTester tester) async {
      WalletUiHarness.phoneSize(tester);
      await tester.pumpWidget(h.app(home: const OperationFormScreen()));
      await h.settle(tester);
    }

    testWidgets('portefeuille de la dernière opération proposé', (
      tester,
    ) async {
      final used = await tester.runAsync(() async {
        final a = await wallet('Caisse');
        await wallet('MoMo fictif');
        await income(a);
        return a;
      });
      await form(tester);
      expect(proposed(tester), used!.id);
    });

    testWidgets('plusieurs portefeuilles sans opération : rien de '
        'proposé', (tester) async {
      await tester.runAsync(() async {
        await wallet('Caisse');
        await wallet('MoMo fictif');
      });
      await form(tester);
      expect(proposed(tester), isNull);
    });

    testWidgets('portefeuille archivé jamais proposé ; seul actif proposé', (
      tester,
    ) async {
      final active = await tester.runAsync(() async {
        final old = await wallet('Ancienne caisse');
        final now = await wallet('Caisse');
        await h.operations.recordExpense(
          ownerId: owner,
          idempotencyKey: key(),
          walletId: old.id,
          amount: Money(10000, Currency.xaf),
          occurredAt: DateTime.now().toUtc(),
        );
        await h.service.archiveWallet(
          ownerId: owner,
          idempotencyKey: key(),
          walletId: old.id,
        );
        return now;
      });
      await form(tester);
      expect(proposed(tester), active!.id);
    });

    testWidgets('sans portefeuille : création proposée', (tester) async {
      await form(tester);
      expect(find.byKey(const Key('op-no-wallet')), findsOneWidget);
    });
  });

  testWidgets('une saisie depuis Activité apparaît aussitôt', (tester) async {
    final w = await tester.runAsync(() => wallet('Caisse'));
    await start(tester);
    await tab(tester, AppTab.activity);
    await tab(tester, AppTab.add);
    await tester.enterText(find.byKey(const Key('op-amount')), '700');
    final save = find.text('Enregistrer');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await h.settle(tester);
    expect(title('Activité'), findsOneWidget);
    expect(find.textContaining('Dépense'), findsWidgets);
    final page = await tester.runAsync(() => h.operations.history(owner));
    expect(page!.items.first.movements.single.walletId, w!.id);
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
    await tester.runAsync(() async => income(await wallet('Caisse')));
    await tester.pumpWidget(h.app());
    await h.settle(tester);
    for (final t in [AppTab.home, AppTab.planning, AppTab.coach]) {
      await tab(tester, t);
      for (var i = 0; i < 5; i++) {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: t.name);
      }
    }
  });
}
