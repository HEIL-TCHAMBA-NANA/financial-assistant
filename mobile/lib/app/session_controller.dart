import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'package:financial_assistant/core/backup/backup_archive.dart';
import 'package:financial_assistant/core/config/app_environment.dart';
import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/database/encrypted_database.dart';
import 'package:financial_assistant/core/security/authenticator.dart';
import 'package:financial_assistant/core/security/lock_policy.dart';
import 'package:financial_assistant/core/security/recovery_key.dart';
import 'package:financial_assistant/core/security/security_store.dart';
import 'package:financial_assistant/core/ui/format.dart';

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

  /// Parcours de restauration (V0.2 lot 3) : base fermée.
  restoring,
}

/// Cycle de vie des données déchiffrées : la base (et la clé en mémoire de
/// sqlite3mc) n'existe qu'en phase `unlocked`. Verrouiller ferme la base.
final class SessionController extends ChangeNotifier {
  SessionController({
    required this.environment,
    required this.authenticator,
    required this.openDatabase,
    this.restoreDatabase,
    Stopwatch Function()? stopwatch,
  }) : _newStopwatch = stopwatch ?? Stopwatch.new;

  final AppEnvironment environment;
  final Authenticator authenticator;

  /// Ouvre la base déverrouillée (DatabaseGate en production).
  final Future<AppDatabase> Function() openDatabase;

  /// Restaure une sauvegarde, base fermée (portier en production).
  final Future<BackupInfo> Function(File backup, RecoveryKey key)?
  restoreDatabase;

  bool get canRestore => restoreDatabase != null;

  /// Une restauration est en cours (le panneau reste affiché).
  bool _restoring = false;
  bool get restoring => _restoring;

  /// Résumé de la dernière restauration réussie (affiché une fois).
  BackupInfo? lastRestore;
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
      final settings = SecurityStore(db);
      _timeout = await settings.lockTimeout();
      // Lu avant le premier affichage : aucun montant n'apparaît.
      amountsHidden.value = await settings.amountsHidden();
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

  /// Ouvre le parcours de restauration ; une session ouverte est d'abord
  /// verrouillée (conteneur détruit, base fermée).
  Future<void> beginRestore() async {
    if (!canRestore || _phase == SessionPhase.unlocking) return;
    if (_phase == SessionPhase.unlocked) await lock();
    _set(SessionPhase.restoring);
  }

  /// Abandon : rien n'a été modifié.
  void cancelRestore() {
    if (_phase == SessionPhase.restoring) _set(SessionPhase.locked);
  }

  /// Restauration (opération sensible, ADR-081) : authentification, puis
  /// restauration par le portier, puis ouverture de la base restaurée.
  /// En cas d'échec, la phase reste `restoring` avec le code du refus.
  Future<void> restore(File backup, RecoveryKey key) async {
    final run = restoreDatabase;
    if (run == null || _phase != SessionPhase.restoring) return;
    final outcome = await authenticator.authenticate(
      'Restaurer une sauvegarde',
    );
    final allowed =
        outcome == AuthOutcome.success ||
        (outcome == AuthOutcome.noDeviceCredential &&
            environment.allowsUnauthenticatedFallback);
    if (!allowed) {
      _set(SessionPhase.restoring, 'AUTH_FAILED');
      return;
    }
    _restoring = true;
    _set(SessionPhase.unlocking);
    try {
      lastRestore = await run(backup, key);
    } on BackupException catch (e) {
      _restoring = false;
      _set(SessionPhase.restoring, e.code);
      return;
    } on Object {
      _restoring = false;
      _set(SessionPhase.restoring, 'RESTORE_FAILED');
      return;
    }
    _restoring = false;
    await _open();
  }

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
