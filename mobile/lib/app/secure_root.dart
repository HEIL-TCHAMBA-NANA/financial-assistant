import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:path_provider/path_provider.dart';

import 'package:financial_assistant/app/app.dart';
import 'package:financial_assistant/app/export_service.dart';
import 'package:financial_assistant/app/lock_screen.dart';
import 'package:financial_assistant/core/ui/app_locale.dart';
import 'package:financial_assistant/app/session_controller.dart';
import 'package:financial_assistant/core/backup/backup_providers.dart';
import 'package:financial_assistant/core/backup/document_store.dart';
import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/database/database_provider.dart';
import 'package:financial_assistant/core/security/security_providers.dart';

/// Canal natif de sécurité : `MainActivity` y signale l'extinction de
/// l'écran (`screenOff`).
const securityChannel = MethodChannel('financial_assistant/security');

/// Racine de l'application (ADR-081) : rien n'est lisible avant
/// l'authentification. À chaque déverrouillage, un conteneur Riverpod neuf
/// est créé sur la base ouverte ; au verrouillage, il est détruit (données
/// en cache comprises) puis la base est fermée.
class SecureAppRoot extends StatefulWidget {
  const SecureAppRoot({
    super.key,
    required this.controller,
    required this.overrides,
    this.child = const FinancialAssistantApp(),
    this.documents = const AndroidDocumentStore(),
    this.workDir = getTemporaryDirectory,
  });

  /// Sélecteur de documents et dossier de travail de la restauration.
  final DocumentStore documents;
  final Future<Directory> Function() workDir;

  final SessionController controller;

  /// Câblage des modules (`app/dependencies.dart`).
  final List<Override> overrides;
  final Widget child;

  @override
  State<SecureAppRoot> createState() => _SecureAppRootState();
}

class _SecureAppRootState extends State<SecureAppRoot> {
  late final AppLifecycleListener _lifecycle;
  ProviderContainer? _container;

  /// Écran neutre dès que l'application n'est plus au premier plan
  /// (limitation L-1, décision du propriétaire du 7 décembre 2026) :
  /// FLAG_SECURE bloque les captures, mais pas l'aperçu en direct de
  /// l'application dans l'écran des applications récentes.
  bool _covered = false;

  SessionController get _session => widget.controller;

  @override
  void initState() {
    super.initState();
    _session.addListener(_onSession);
    _lifecycle = AppLifecycleListener(
      onHide: _session.onBackground,
      onShow: _onShow,
      onInactive: () => _setCovered(true),
      onResume: () => _setCovered(false),
    );
    securityChannel.setMethodCallHandler((call) async {
      if (call.method == 'screenOff') _session.onScreenOff();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _session.unlock());
  }

  void _setCovered(bool value) {
    if (_covered != value && mounted) setState(() => _covered = value);
  }

  void _onShow() {
    _session.onForeground();
    // Verrouillée pendant l'absence : on redemande l'authentification.
    if (_session.phase == SessionPhase.locked && _session.reason == null) {
      unawaited(_session.unlock());
    }
  }

  /// Appelé de façon synchrone à chaque changement de phase, avant la
  /// fermeture de la base : le conteneur est détruit tout de suite, même
  /// si l'application est en arrière-plan (aucune image n'y est dessinée).
  void _onSession() {
    final db = _session.database;
    if (_session.phase == SessionPhase.unlocked && db != null) {
      if (_container == null) {
        unawaited(ExportService.purge(widget.workDir));
      }
      _container ??= _createContainer(db);
    } else {
      _container?.dispose();
      _container = null;
    }
    if (mounted) setState(() {});
  }

  ProviderContainer _createContainer(AppDatabase db) {
    final c = ProviderContainer(
      overrides: [
        ...widget.overrides,
        appDatabaseProvider.overrideWithValue(db),
        authenticatorProvider.overrideWithValue(_session.authenticator),
        restoreRequestProvider.overrideWithValue(
          () => unawaited(_session.beginRestore()),
        ),
      ],
    );
    c.read(lockTimeoutProvider.notifier).restore(_session.lockTimeout);
    c.listen(lockTimeoutProvider, (_, next) => _session.timeoutChanged(next));
    return c;
  }

  @override
  void dispose() {
    securityChannel.setMethodCallHandler(null);
    _lifecycle.dispose();
    _session.removeListener(_onSession);
    _container?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: Stack(
      fit: StackFit.expand,
      children: [
        _content(),
        if (_covered)
          const ColoredBox(key: Key('privacy-cover'), color: Color(0xFF166534)),
      ],
    ),
  );

  Widget _content() {
    final c = _container;
    if (c != null) {
      return UncontrolledProviderScope(
        key: ObjectKey(c),
        container: c,
        child: widget.child,
      );
    }
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF166534)),
      locale: appLocale,
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: LockScreen(
        controller: _session,
        documents: widget.documents,
        workDir: widget.workDir,
      ),
    );
  }
}
