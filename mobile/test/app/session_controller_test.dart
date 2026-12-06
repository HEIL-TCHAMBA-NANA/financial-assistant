import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/app/session_controller.dart';
import 'package:financial_assistant/core/config/app_environment.dart';
import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/database/encrypted_database.dart';
import 'package:financial_assistant/core/security/authenticator.dart';
import 'package:financial_assistant/core/security/lock_policy.dart';
import 'package:financial_assistant/core/security/security_store.dart';

import '../support/security_fakes.dart';

/// Session et cycle de vie des données déchiffrées (ADR-081).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late FakeStopwatch watch;
  late List<AppDatabase> opened;
  setUp(() {
    watch = FakeStopwatch();
    opened = [];
  });

  SessionController controller({
    AppEnvironment env = AppEnvironment.prod,
    List<AuthOutcome>? auth,
    Future<AppDatabase> Function()? open,
  }) => SessionController(
    environment: env,
    authenticator: FakeAuthenticator(auth),
    stopwatch: () => watch,
    openDatabase:
        open ??
        () async {
          final db = AppDatabase.inMemory();
          opened.add(db);
          return db;
        },
  );

  Future<bool> isClosed(AppDatabase db) async {
    try {
      await db.customSelect('SELECT 1').get();
      return false;
    } on Object {
      return true;
    }
  }

  test(
    'démarre verrouillée, sans base ; authentification → base ouverte',
    () async {
      final c = controller();
      expect(c.phase, SessionPhase.locked);
      expect(c.database, isNull);
      await c.unlock();
      expect(c.phase, SessionPhase.unlocked);
      expect(c.database, same(opened.single));
    },
  );

  test('authentification refusée : la base n\'est jamais ouverte', () async {
    for (final (outcome, code) in [
      (AuthOutcome.failed, 'AUTH_FAILED'),
      (AuthOutcome.lockedOut, 'AUTH_LOCKED_OUT'),
      (AuthOutcome.unavailable, 'AUTH_UNAVAILABLE'),
    ]) {
      final c = controller(auth: [outcome]);
      await c.unlock();
      expect(c.phase, SessionPhase.locked);
      expect(c.reason, code);
    }
    expect(opened, isEmpty);
  });

  test(
    'appareil sans verrouillage : refus en production, option en dev',
    () async {
      final prod = controller(auth: [AuthOutcome.noDeviceCredential]);
      await prod.unlock();
      expect(prod.phase, SessionPhase.blocked);
      expect(prod.reason, 'NO_DEVICE_LOCK');
      await prod.continueWithoutDeviceLock();
      expect(prod.phase, SessionPhase.blocked, reason: 'aucun contournement');
      expect(opened, isEmpty);

      final dev = controller(
        env: AppEnvironment.dev,
        auth: [AuthOutcome.noDeviceCredential],
      );
      await dev.unlock();
      expect(dev.phase, SessionPhase.devWithoutDeviceLock);
      await dev.continueWithoutDeviceLock();
      expect(dev.phase, SessionPhase.unlocked);
    },
  );

  test('refus du portier (clé absente) : bloquée, code transmis', () async {
    final c = controller(
      open: () async => throw const DatabaseGateException('KEY_MISSING'),
    );
    await c.unlock();
    expect(c.phase, SessionPhase.blocked);
    expect(c.reason, 'KEY_MISSING');
    expect(c.database, isNull);
  });

  test('verrouiller ferme la base et oublie sa référence', () async {
    final c = controller();
    await c.unlock();
    final db = c.database!;
    await c.lock();
    expect(c.phase, SessionPhase.locked);
    expect(c.database, isNull);
    expect(await isClosed(db), isTrue);
  });

  test('arrière-plan : verrouillage selon le délai (défaut 1 min)', () async {
    final c = controller();
    await c.unlock();
    c.onBackground();
    watch.value = const Duration(seconds: 59);
    c.onForeground();
    expect(c.phase, SessionPhase.unlocked);
    c.onBackground();
    watch.value = const Duration(seconds: 60);
    c.onForeground();
    await pumpEventQueue();
    expect(c.phase, SessionPhase.locked);
  });

  test('délai lu dans la base chiffrée à l\'ouverture ; « immédiatement » '
      'verrouille dès l\'arrière-plan', () async {
    final db = AppDatabase.inMemory();
    await SecurityStore(db).setLockTimeout(LockTimeout.immediate);
    final c = controller(open: () async => db);
    await c.unlock();
    expect(c.lockTimeout, LockTimeout.immediate);
    c.onBackground();
    await pumpEventQueue();
    expect(c.phase, SessionPhase.locked);
    expect(await isClosed(db), isTrue);
  });

  test('changement du délai pris en compte sans redémarrage', () async {
    final c = controller();
    await c.unlock();
    c.timeoutChanged(LockTimeout.s30);
    c.onBackground();
    watch.value = const Duration(seconds: 30);
    c.onForeground();
    await pumpEventQueue();
    expect(c.phase, SessionPhase.locked);
  });

  test('extinction de l\'écran : verrouillage immédiat', () async {
    final c = controller();
    await c.unlock();
    c.onScreenOff();
    await pumpEventQueue();
    expect(c.phase, SessionPhase.locked);
  });

  test('réouverture après verrouillage : nouvelle authentification, nouvelle '
      'connexion', () async {
    final c = controller();
    await c.unlock();
    await c.lock();
    await c.unlock();
    expect(opened, hasLength(2));
    expect(c.phase, SessionPhase.unlocked);
    await c.lock();
  });
}
