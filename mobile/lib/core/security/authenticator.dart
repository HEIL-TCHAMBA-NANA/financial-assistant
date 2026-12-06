import 'package:local_auth/local_auth.dart';

/// Issue d'une demande d'authentification.
enum AuthOutcome {
  success,

  /// Annulée ou refusée par l'utilisateur : on peut réessayer.
  failed,

  /// Trop d'échecs : le système bloque temporairement.
  lockedOut,

  /// L'appareil n'a aucun verrouillage d'écran (ni code ni biométrie).
  noDeviceCredential,

  /// Erreur du système ou matériel indisponible.
  unavailable,
}

/// Authentification de l'utilisateur par les moyens de l'appareil
/// (biométrie ou code), ADR-081. Aucun code propre à l'application.
abstract interface class Authenticator {
  Future<AuthOutcome> authenticate(String reason);
}

final class LocalAuthAuthenticator implements Authenticator {
  LocalAuthAuthenticator([LocalAuthentication? auth])
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<AuthOutcome> authenticate(String reason) async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        persistAcrossBackgrounding: true,
      );
      return ok ? AuthOutcome.success : AuthOutcome.failed;
    } on LocalAuthException catch (e) {
      return switch (e.code) {
        LocalAuthExceptionCode.noCredentialsSet =>
          AuthOutcome.noDeviceCredential,
        LocalAuthExceptionCode.temporaryLockout ||
        LocalAuthExceptionCode.biometricLockout => AuthOutcome.lockedOut,
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled ||
        LocalAuthExceptionCode.timeout ||
        LocalAuthExceptionCode.userRequestedFallback ||
        LocalAuthExceptionCode.authInProgress => AuthOutcome.failed,
        _ => AuthOutcome.unavailable,
      };
    } on Exception {
      return AuthOutcome.unavailable;
    }
  }
}
