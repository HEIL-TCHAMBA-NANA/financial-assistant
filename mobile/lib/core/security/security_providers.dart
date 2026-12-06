import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/database/database_provider.dart';
import 'package:financial_assistant/core/security/authenticator.dart';
import 'package:financial_assistant/core/security/lock_policy.dart';
import 'package:financial_assistant/core/security/security_store.dart';

/// Authentification de l'appareil ; remplacée par la racine sécurisée.
final authenticatorProvider = Provider<Authenticator>(
  (ref) => LocalAuthAuthenticator(),
);

final securityStoreProvider = Provider<SecurityStore>(
  (ref) => SecurityStore(ref.watch(appDatabaseProvider)),
);

/// Délai de verrouillage en vigueur. Valeur initiale lue en base par la
/// racine sécurisée à l'ouverture de la session.
final lockTimeoutProvider = NotifierProvider<LockTimeoutNotifier, LockTimeout>(
  LockTimeoutNotifier.new,
);

final class LockTimeoutNotifier extends Notifier<LockTimeout> {
  @override
  LockTimeout build() => LockTimeout.defaultValue;

  /// Valeur lue en base à l'ouverture de la session.
  void restore(LockTimeout timeout) => state = timeout;

  Future<void> change(LockTimeout timeout) async {
    await ref.read(securityStoreProvider).setLockTimeout(timeout);
    state = timeout;
  }
}

/// Opération sensible (ADR-081) : nouvelle authentification de l'appareil,
/// même si la session est déverrouillée.
Future<bool> confirmIdentity(WidgetRef ref, String reason) async =>
    await ref.read(authenticatorProvider).authenticate(reason) ==
    AuthOutcome.success;
