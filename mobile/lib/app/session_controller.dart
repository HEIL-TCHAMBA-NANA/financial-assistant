import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:financial_assistant/core/config/app_environment.dart';
import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/database/encrypted_database.dart';
import 'package:financial_assistant/core/security/authenticator.dart';
import 'package:financial_assistant/core/security/lock_policy.dart';
import 'package:financial_assistant/core/security/security_store.dart';

/// États de la session (ADR-081).
enum SessionPhase {
  /// Données inaccessibles ; base fermée.
  locked,

  /// Authentification ou ouverture de la base en cours.
  unlocking,

  /// Base ouverte, interface accessible.
  unlocked,

  /// Ouverture impossible (clé absente ou illisible, base illisible…) :
  /// aucune base de remplacement n'est créée.
  blocked,

  /// Développement seulement : l'appareil n'a aucun verrouillage d'écran.
  devWithoutDeviceLock,
}

/// Cycle de vie des données déchiffrées : la base (et la clé en mémoire de
/// sqlite3mc) n'existe qu'en phase `unlocked`. Verrouiller ferme la base.
final class SessionController extends ChangeNotifier {
  SessionController({
    required this.environment,
    required this.authenticator,
    required this.openDatabase,
    Stopwatch Function()? stopwatch,
  }) : _newStopwatch = stopwatch ?? Stopwatch.new;

  final AppEnvironment environment;
  final Authenticator authenticator;

  /// Ouvre la base déverrouillée (DatabaseGate en production).
  final Future<AppDatabase> Function() openDatabase;
  final Stopwatch Function() _newStopwatch;

  SessionPhase _phase = SessionPhase.locked;
  SessionPhase get phase => _phase;

  AppDatabase? _db;
  AppDatabase? get database => _db;

  LockTimeout _timeout = LockTimeout.defaultValue;
  LockTimeout get lockTimeout => _timeout;

  /// Code de refus (phase `blocked`) ou message d'échec d'authentification.
  String? _reason;
  String? get reason => _reason;

  Stopwatch? _away;

  /// Demande l'authentification, puis ouvre la base.
  Future<void> unlock() async {
    if (_phase == SessionPhase.unlocking || _phase == SessionPhase.unlocked) {
      return;
    }
    _set(SessionPhase.unlocking);
    final outcome = await authenticator.authenticate(
      'Déverrouiller Financial Assistant',
    );
    switch (outcome) {
      case AuthOutcome.success:
        await _open();
      case AuthOutcome.noDeviceCredential:
        if (environment.allowsUnauthenticatedFallback) {
          _set(SessionPhase.devWithoutDeviceLock);
        } else {
          _set(SessionPhase.blocked, 'NO_DEVICE_LOCK');
        }
      case AuthOutcome.failed:
        _set(SessionPhase.locked, 'AUTH_FAILED');
      case AuthOutcome.lockedOut:
        _set(SessionPhase.locked, 'AUTH_LOCKED_OUT');
      case AuthOutcome.unavailable:
        _set(SessionPhase.locked, 'AUTH_UNAVAILABLE');
    }
  }

  /// Développement uniquement, appareil sans verrouillage d'écran.
  Future<void> continueWithoutDeviceLock() async {
    if (_phase != SessionPhase.devWithoutDeviceLock ||
        !environment.allowsUnauthenticatedFallback) {
      return;
    }
    _set(SessionPhase.unlocking);
    await _open();
  }

  Future<void> _open() async {
    try {
      final db = await openDatabase();
      _timeout = await SecurityStore(db).lockTimeout();
      _db = db;
      _away = null;
      _set(SessionPhase.unlocked);
    } on DatabaseGateException catch (e) {
      _set(SessionPhase.blocked, e.code);
    } on Object {
      _set(SessionPhase.blocked, 'DATABASE_UNREADABLE');
    }
  }

  void timeoutChanged(LockTimeout timeout) => _timeout = timeout;

  /// Verrouille immédiatement et ferme la base. L'appelant doit avoir
  /// libéré tout ce qui l'utilise (conteneur Riverpod).
  Future<void> lock() async {
    if (_phase != SessionPhase.unlocked) return;
    final db = _db;
    _db = null;
    _away = null;
    _set(SessionPhase.locked);
    await db?.close();
  }

  /// Passage en arrière-plan.
  void onBackground() {
    if (_phase != SessionPhase.unlocked) return;
    if (_timeout == LockTimeout.immediate) {
      unawaited(lock());
      return;
    }
    _away ??= _newStopwatch()..start();
  }

  /// Retour au premier plan : verrouille si l'absence a atteint le délai.
  void onForeground() {
    final away = _away;
    _away = null;
    if (_phase != SessionPhase.unlocked || away == null) return;
    if (_timeout.shouldLockAfter(away.elapsed)) unawaited(lock());
  }

  /// Écran éteint (verrouillage Android) : nouvelle authentification exigée.
  void onScreenOff() => unawaited(lock());

  void _set(SessionPhase phase, [String? reason]) {
    _phase = phase;
    _reason = reason;
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_db?.close());
    _db = null;
    super.dispose();
  }
}
