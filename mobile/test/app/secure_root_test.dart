import 'dart:math';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/app/secure_root.dart';
import 'package:financial_assistant/app/session_controller.dart';
import 'package:financial_assistant/core/config/app_environment.dart';
import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/database/encrypted_database.dart';
import 'package:financial_assistant/core/security/authenticator.dart';
import 'package:financial_assistant/core/security/security_store.dart';
import 'package:financial_assistant/app/dependencies.dart';
import 'package:financial_assistant/features/security/presentation/recovery_key_screen.dart';

import '../support/security_fakes.dart';
import '../support/wallet_ui_harness.dart';

/// Racine sécurisée : rien n'est affiché avant l'authentification ; le
/// verrouillage détruit l'interface et ferme la base (ADR-081).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pumpAndSettle();
    }
  }

  testWidgets('authentification refusée : écran verrouillé, aucune donnée', (
    tester,
  ) async {
    WalletUiHarness.phoneSize(tester);
    final auth = FakeAuthenticator([AuthOutcome.failed]);
    final c = SessionController(
      environment: AppEnvironment.prod,
      authenticator: auth,
      openDatabase: () async => AppDatabase.inMemory(),
    );
    await tester.pumpWidget(
      SecureAppRoot(controller: c, overrides: appOverrides),
    );
    await settle(tester);
    expect(find.text('Portefeuilles'), findsNothing);
    expect(find.textContaining('annulée ou refusée'), findsOneWidget);
    expect(find.byKey(const Key('unlock')), findsOneWidget);
    expect(c.database, isNull);
  });

  testWidgets('L-1 : écran neutre dès que l\'application quitte le premier '
      'plan, retiré au retour', (tester) async {
    WalletUiHarness.phoneSize(tester);
    final c = SessionController(
      environment: AppEnvironment.prod,
      authenticator: FakeAuthenticator(),
      openDatabase: () async => AppDatabase.inMemory(),
    );
    await tester.pumpWidget(
      SecureAppRoot(controller: c, overrides: appOverrides),
    );
    await settle(tester);
    expect(find.text('Portefeuilles'), findsWidgets);
    expect(find.byKey(const Key('privacy-cover')), findsNothing);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(find.byKey(const Key('privacy-cover')), findsOneWidget);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.byKey(const Key('privacy-cover')), findsNothing);
    expect(find.text('Portefeuilles'), findsWidgets);
  });

  testWidgets('déverrouillage → application ; verrouillage → écran '
      'verrouillé, base fermée', (tester) async {
    WalletUiHarness.phoneSize(tester);
    final c = SessionController(
      environment: AppEnvironment.prod,
      authenticator: FakeAuthenticator(),
      openDatabase: () async => AppDatabase.inMemory(),
    );
    await tester.pumpWidget(
      SecureAppRoot(controller: c, overrides: appOverrides),
    );
    await settle(tester);
    expect(find.text('Trésorerie'), findsOneWidget);
    final db = c.database!;
    await tester.runAsync(c.lock);
    await settle(tester);
    expect(find.text('Trésorerie'), findsNothing);
    expect(find.byKey(const Key('unlock')), findsOneWidget);
    Object? error;
    await tester.runAsync(() async {
      try {
        await db.customSelect('SELECT 1').get();
      } on Object catch (e) {
        error = e;
      }
    });
    expect(error, isNotNull, reason: 'base fermée');
    // Nouveau déverrouillage : nouvelle session.
    await tester.tap(find.byKey(const Key('unlock')));
    await settle(tester);
    expect(find.text('Trésorerie'), findsOneWidget);
    await tester.runAsync(c.lock);
    await settle(tester);
  });

  testWidgets('clé absente : message explicite, aucun bouton de création', (
    tester,
  ) async {
    WalletUiHarness.phoneSize(tester);
    final c = SessionController(
      environment: AppEnvironment.prod,
      authenticator: FakeAuthenticator(),
      openDatabase: () async =>
          throw const DatabaseGateException('KEY_MISSING'),
    );
    await tester.pumpWidget(
      SecureAppRoot(controller: c, overrides: appOverrides),
    );
    await settle(tester);
    expect(find.textContaining('clé de récupération'), findsOneWidget);
    expect(find.byKey(const Key('unlock')), findsNothing);
  });

  testWidgets('réglages : délai modifié après authentification ; clé de '
      'récupération affichée puis confirmée', (tester) async {
    WalletUiHarness.phoneSize(tester);
    final db = AppDatabase.inMemory();
    final auth = FakeAuthenticator();
    final c = SessionController(
      environment: AppEnvironment.prod,
      authenticator: auth,
      openDatabase: () async => db,
    );
    await tester.pumpWidget(
      SecureAppRoot(controller: c, overrides: appOverrides),
    );
    await settle(tester);
    await tester.tap(find.text('Réglages'));
    await settle(tester);
    expect(find.text('1 minute'), findsOneWidget);
    await tester.tap(find.byKey(const Key('lock-timeout')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('timeout-30')));
    await settle(tester);
    expect(find.text('30 secondes'), findsOneWidget);
    expect(c.lockTimeout.seconds, 30);
    expect(auth.reasons.last, contains('délai'));
    expect(
      (await tester.runAsync(() => SecurityStore(db).lockTimeout()))!.seconds,
      30,
    );
    await tester.tap(find.byKey(const Key('recovery-key')));
    await settle(tester);
    expect(auth.reasons.last, contains('clé de récupération'));
    expect(find.byKey(const Key('group-11')), findsOneWidget);
    await tester.runAsync(c.lock);
    await settle(tester);
  });

  testWidgets('confirmation de la clé : groupe faux refusé, groupes justes '
      'acceptés', (tester) async {
    WalletUiHarness.phoneSize(tester);
    final h = WalletUiHarness();
    addTearDown(h.close);
    final store = SecurityStore(h.db);
    final key = (await tester.runAsync(store.ensureRecoveryKey))!;
    await tester.pumpWidget(h.app(home: RecoveryKeyScreen(random: Random(1))));
    await h.settle(tester);
    await tester.tap(find.text('J\'ai noté la clé'));
    await h.settle(tester);
    final fields = find.byType(TextField);
    final labels = tester
        .widgetList<TextField>(fields)
        .map((f) => f.decoration!.labelText!)
        .toList();
    final groups = [for (final l in labels) int.parse(l.split(' ').last)];
    await tester.enterText(fields.at(0), 'ZZZZZ');
    await tester.enterText(fields.at(1), key.key.groups[groups[1] - 1]);
    await tester.tap(find.text('Confirmer'));
    await h.settle(tester);
    expect(find.textContaining('ne correspond pas'), findsOneWidget);
    await tester.enterText(
      fields.at(0),
      key.key.groups[groups[0] - 1].toLowerCase(),
    );
    await tester.ensureVisible(find.text('Confirmer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmer'));
    await h.settle(tester);
    final after = await tester.runAsync(store.activeRecoveryKey);
    expect(after!.confirmed, isTrue);
  });
}
