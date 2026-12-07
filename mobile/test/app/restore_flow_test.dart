import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/app/dependencies.dart';
import 'package:financial_assistant/app/secure_root.dart';
import 'package:financial_assistant/app/session_controller.dart';
import 'package:financial_assistant/core/backup/backup_archive.dart';
import 'package:financial_assistant/core/backup/backup_providers.dart';
import 'package:financial_assistant/core/config/app_environment.dart';
import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/security/authenticator.dart';
import 'package:financial_assistant/core/security/database_key.dart';
import 'package:financial_assistant/core/security/recovery_key.dart';
import 'package:financial_assistant/core/security/security_store.dart';

import '../support/fake_document_store.dart';
import '../support/security_fakes.dart';
import '../support/wallet_ui_harness.dart';

/// Parcours de sauvegarde et de restauration dans l'interface (V0.2 lot 3,
/// ADR-085). Le portier est simulé ; ses refus sont testés à part.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory dir;
  late File external;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('fa_restore_ui_');
    external = File('${dir.path}/sauvegarde.fabackup')
      ..writeAsBytesSync([1, 2, 3]);
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pumpAndSettle();
    }
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await settle(tester);
  }

  final recovery = RecoveryKey(DatabaseKey.generate().bytes);

  Future<SessionController> start(
    WidgetTester tester, {
    required List<AuthOutcome> auth,
    required Future<BackupInfo> Function(File, RecoveryKey) restore,
    AppDatabase? db,
  }) async {
    WalletUiHarness.phoneSize(tester);
    final docs = FakeDocumentStore(external);
    final c = SessionController(
      environment: AppEnvironment.prod,
      authenticator: FakeAuthenticator(auth),
      openDatabase: () async => db ?? AppDatabase.inMemory(),
      restoreDatabase: restore,
    );
    await tester.pumpWidget(
      SecureAppRoot(
        controller: c,
        overrides: [
          ...appOverrides,
          documentStoreProvider.overrideWithValue(docs),
          backupWorkDirProvider.overrideWithValue(
            () async => Directory('${dir.path}/cache')..createSync(),
          ),
        ],
        documents: docs,
        workDir: () async => dir,
      ),
    );
    await settle(tester);
    return c;
  }

  const info = BackupInfo(
    schemaVersion: 7,
    sizeBytes: 1,
    wallets: 0,
    transactions: 0,
  );

  testWidgets('depuis l\'écran verrouillé : fichier, clé contrôlée, '
      'authentification, puis ouverture de la base restaurée', (tester) async {
    final calls = <RecoveryKey>[];
    final c = await start(
      tester,
      auth: [AuthOutcome.failed, AuthOutcome.success],
      restore: (file, key) async {
        expect(file.readAsBytesSync(), [1, 2, 3]);
        calls.add(key);
        return info;
      },
    );
    expect(c.phase, SessionPhase.locked);
    await tap(tester, find.byKey(const Key('open-restore')));
    expect(c.phase, SessionPhase.restoring);

    await tap(tester, find.byKey(const Key('restore-submit')));
    expect(find.textContaining('Choisissez d\'abord'), findsOneWidget);
    await tap(tester, find.byKey(const Key('restore-pick')));
    expect(find.text('Fichier choisi ✓'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('restore-key')), 'ABCDE');
    await tap(tester, find.byKey(const Key('restore-submit')));
    expect(find.textContaining('55 caractères'), findsOneWidget);
    expect(calls, isEmpty);

    await tester.enterText(
      find.byKey(const Key('restore-key')),
      recovery.display.toLowerCase(),
    );
    await tap(tester, find.byKey(const Key('restore-submit')));
    expect(calls.single.hex, recovery.hex);
    expect(c.phase, SessionPhase.unlocked);
    expect(c.lastRestore, same(info));
    expect(find.text('Portefeuilles'), findsWidgets);
  });

  testWidgets('refus de la sauvegarde ou de l\'authentification : message, '
      'rien n\'est ouvert ; annulation possible', (tester) async {
    var attempts = 0;
    final c = await start(
      tester,
      auth: [AuthOutcome.failed, AuthOutcome.failed, AuthOutcome.success],
      restore: (file, key) async {
        attempts++;
        throw const BackupException('BACKUP_UNREADABLE');
      },
    );
    await tap(tester, find.byKey(const Key('open-restore')));
    await tap(tester, find.byKey(const Key('restore-pick')));
    await tester.enterText(
      find.byKey(const Key('restore-key')),
      recovery.display,
    );
    await tap(tester, find.byKey(const Key('restore-submit')));
    expect(find.textContaining('Authentification annulée'), findsOneWidget);
    expect(attempts, 0, reason: 'aucune restauration sans authentification');

    await tap(tester, find.byKey(const Key('restore-submit')));
    expect(attempts, 1);
    expect(
      find.textContaining('Clé de récupération incorrecte'),
      findsOneWidget,
    );
    expect(c.phase, SessionPhase.restoring);
    expect(c.database, isNull);

    await tap(tester, find.byKey(const Key('restore-cancel')));
    expect(c.phase, SessionPhase.locked);
    expect(find.byKey(const Key('unlock')), findsOneWidget);
  });

  testWidgets('Réglages : sauvegarde exigeant une clé confirmée, puis créée ; '
      'restauration qui verrouille d\'abord la session', (tester) async {
    final db = AppDatabase.inMemory();
    final c = await start(
      tester,
      auth: [AuthOutcome.success],
      restore: (file, key) async => info,
      db: db,
    );
    expect(c.phase, SessionPhase.unlocked);
    await tap(tester, find.text('Réglages').last);

    await tap(tester, find.byKey(const Key('create-backup')));
    expect(find.textContaining('confirmez d\'abord'), findsOneWidget);
    await tester.runAsync(() async {
      final store = SecurityStore(db);
      final k = await store.ensureRecoveryKey();
      await store.confirmRecoveryKey(k.id);
    });
    external.deleteSync();
    await tap(tester, find.byKey(const Key('create-backup')));
    expect(
      find.textContaining('Sauvegarde chiffrée et vérifiée'),
      findsOneWidget,
    );
    expect(external.existsSync(), isTrue);

    // Le message précédent masque le bas de l'écran : on le laisse partir.
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(const Key('restore-backup')));
    await tap(tester, find.text('Continuer').last);
    expect(c.phase, SessionPhase.restoring);
    expect(c.database, isNull, reason: 'base fermée avant la restauration');
    expect(find.byKey(const Key('restore-key')), findsOneWidget);
  });
}
