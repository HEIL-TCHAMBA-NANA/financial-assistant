import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/backup/backup_providers.dart';
import 'package:financial_assistant/core/backup/recovery_copies.dart';
import 'package:financial_assistant/core/config/app_environment.dart';
import 'package:financial_assistant/core/database/encrypted_database.dart';
import 'package:financial_assistant/core/security/authenticator.dart';
import 'package:financial_assistant/core/security/database_key.dart';
import 'package:financial_assistant/core/security/security_providers.dart';
import 'package:financial_assistant/features/security/presentation/recovery_copies_screen.dart';

import '../../support/memory_key_vault.dart';
import '../../support/security_fakes.dart';
import '../../support/wallet_ui_harness.dart';

/// Écran des copies de récupération (MNT-004). Bases fictives.
void main() {
  late Directory dir;
  late File main;
  late MemoryKeyVault vault;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('fa_copies_ui_');
    main = File('${dir.path}/base.sqlite');
    vault = MemoryKeyVault()..stored = DatabaseKey.generate();
  });
  tearDown(() => dir.deleteSync(recursive: true));

  File copy(int i) => File('${main.path}.before-restore-$i');

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  /// Attend [done] : la lecture des copies se fait dans un isolat, dont la
  /// durée réelle varie.
  Future<void> until(WidgetTester tester, bool Function() done) async {
    for (var i = 0; i < 40 && !done(); i++) {
      await settle(tester);
    }
    expect(done(), isTrue, reason: 'délai dépassé');
    await settle(tester);
  }

  Future<void> show(
    WidgetTester tester,
    FakeAuthenticator auth, {
    List<int> copies = const [],
  }) async {
    WalletUiHarness.phoneSize(tester);
    await tester.runAsync(() async {
      for (final i in copies) {
        final db = await EncryptedDatabase.openVerified(
          copy(i),
          vault.stored,
          background: false,
        );
        await db.close();
      }
    });
    final store = RecoveryCopyStore(
      () async => DatabaseGate(
        environment: AppEnvironment.prod,
        vault: vault,
        file: main,
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          recoveryCopyStoreProvider.overrideWithValue(store),
          authenticatorProvider.overrideWithValue(auth),
        ],
        child: const MaterialApp(home: RecoveryCopiesScreen()),
      ),
    );
    await until(
      tester,
      () => find.byType(CircularProgressIndicator).evaluate().isEmpty,
    );
  }

  testWidgets('aucune copie', (tester) async {
    await show(tester, FakeAuthenticator());
    expect(find.text('Aucune copie'), findsOneWidget);
  });

  testWidgets('annuler à chaque étape, ou échouer à s\'authentifier, ne '
      'supprime rien ; tout confirmer supprime une seule copie', (
    tester,
  ) async {
    final auth = FakeAuthenticator([AuthOutcome.failed, AuthOutcome.success]);
    await show(tester, auth, copies: [1000, 2000, 3000]);
    expect(find.byKey(const Key('delete-3000')), findsNothing);
    expect(find.textContaining('Protégée'), findsOneWidget);

    Future<void> tap(Finder f) async {
      await tester.tap(f);
      await settle(tester);
    }

    final delete = find.byKey(const Key('delete-1000'));
    await tap(delete);
    expect(find.textContaining('Créer une sauvegarde'), findsOneWidget);
    await tap(find.text('Annuler'));
    expect(copy(1000).existsSync(), isTrue);

    await tap(delete);
    await tap(find.text('Continuer'));
    await tap(find.text('Annuler'));
    expect(auth.reasons, isEmpty);
    expect(copy(1000).existsSync(), isTrue);

    for (final deleted in [false, true]) {
      await tap(delete);
      await tap(find.text('Continuer'));
      await tap(find.text('Supprimer définitivement'));
      if (deleted) await until(tester, () => !copy(1000).existsSync());
      expect(copy(1000).existsSync(), !deleted);
    }
    expect(auth.reasons, hasLength(2));
    final gone = find.byKey(const Key('copy-1000'));
    await until(tester, () => gone.evaluate().isEmpty);
    expect(copy(2000).existsSync(), isTrue);
    expect(copy(3000).existsSync(), isTrue);
    expect(gone, findsNothing);
    expect(find.byKey(const Key('copy-2000')), findsOneWidget);
  });

  testWidgets('coffre illisible : message, aucune suppression proposée', (
    tester,
  ) async {
    vault.unreadable = true;
    copy(1000).writeAsStringSync('x');
    copy(2000).writeAsStringSync('x');
    await show(tester, FakeAuthenticator());
    expect(find.text('Copies non vérifiables'), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline), findsNothing);
  });
}
