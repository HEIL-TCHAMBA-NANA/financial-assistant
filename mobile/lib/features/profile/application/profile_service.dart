import 'package:financial_assistant/features/profile/domain/profile.dart';

abstract interface class ProfileRepository {
  Future<Profile> read(String ownerId);

  Future<void> save(String ownerId, String displayName, String currency);
}

final class ProfileService {
  const ProfileService(this._repo);

  final ProfileRepository _repo;

  Future<Profile> profile(String ownerId) => _repo.read(ownerId);

  /// Remplace le profil ; enregistrer deux fois la même valeur est sans
  /// effet supplémentaire.
  Future<void> save({
    required String ownerId,
    required String displayName,
    String currency = Profile.supportedCurrency,
  }) async {
    final name = displayName.trim();
    if (name.isEmpty ||
        name.length > Profile.maxNameChars ||
        name.contains('\n')) {
      throw const ProfileException(ProfileErrorCode.invalidName);
    }
    if (currency != Profile.supportedCurrency) {
      throw const ProfileException(ProfileErrorCode.unsupportedCurrency);
    }
    await _repo.save(ownerId, name, currency);
  }
}
