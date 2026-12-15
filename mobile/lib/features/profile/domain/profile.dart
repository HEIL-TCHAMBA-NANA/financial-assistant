/// Profil du propriétaire local (US-017, US-018). Reste dans la base
/// chiffrée du téléphone.
final class Profile {
  const Profile({this.displayName, this.currency = supportedCurrency});

  /// Seule devise prise en charge ; tout autre choix est refusé (US-018).
  static const supportedCurrency = 'XAF';
  static const maxNameChars = 60;

  /// `null` : pas encore renseigné.
  final String? displayName;
  final String currency;
}

enum ProfileErrorCode { invalidName, unsupportedCurrency }

final class ProfileException implements Exception {
  const ProfileException(this.code);

  final ProfileErrorCode code;

  @override
  String toString() => 'ProfileException(${code.name})';
}
