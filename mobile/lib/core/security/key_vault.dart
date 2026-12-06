import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:financial_assistant/core/security/database_key.dart';

/// Échec d'accès au coffre (Keystore indisponible, clé illisible).
final class KeyVaultException implements Exception {
  const KeyVaultException(this.code);

  final String code;

  @override
  String toString() => 'KeyVaultException($code)';
}

/// Conservation de la clé de la base hors de la base (ADR-081).
abstract interface class KeyVault {
  /// `null` si aucune clé n'a jamais été enregistrée.
  /// Lève [KeyVaultException] si une clé existe mais est illisible.
  Future<DatabaseKey?> readDatabaseKey();

  /// Enregistre la clé, puis la relit pour vérifier qu'elle est intacte.
  Future<void> storeDatabaseKey(DatabaseKey key);
}

/// Coffre Android : `flutter_secure_storage` 11.2.0.
///
/// - valeur chiffrée en AES-GCM ; la clé AES est elle-même chiffrée par une
///   paire RSA-OAEP non exportable de l'Android Keystore (TEE) ;
/// - `resetOnError: false` : une erreur de lecture n'efface **jamais** la
///   clé (le réglage par défaut du paquet l'effacerait, ADR-081) ;
/// - `migrateOnAlgorithmChange: false` : aucun changement d'algorithme
///   silencieux ; les algorithmes sont figés ici ;
/// - pas de liaison à la biométrie : ajouter une empreinte ne doit pas
///   invalider la clé de la base (test matériel M7). Le verrouillage de
///   l'application est assuré par `local_auth`.
/// Chaque variante (dev, prod) a son propre bac à sable Android, donc son
/// propre coffre ; l'espace de noms rend la séparation explicite.
final class SecureStorageKeyVault implements KeyVault {
  SecureStorageKeyVault({required String namespace})
    : _storage = FlutterSecureStorage(
        aOptions: AndroidOptions(
          resetOnError: false,
          migrateOnAlgorithmChange: false,
          keyCipherAlgorithm:
              KeyCipherAlgorithm.RSA_ECB_OAEPwithSHA_256andMGF1Padding,
          storageCipherAlgorithm: StorageCipherAlgorithm.AES_GCM_NoPadding,
          storageNamespace: namespace,
        ),
      );

  final FlutterSecureStorage _storage;

  static const _entry = 'database_key_v1';

  @override
  Future<DatabaseKey?> readDatabaseKey() async {
    final String? encoded;
    try {
      encoded = await _storage.read(key: _entry);
    } on Exception {
      throw const KeyVaultException('KEY_UNREADABLE');
    }
    if (encoded == null) return null;
    try {
      return DatabaseKey(base64Decode(encoded));
    } on Object {
      throw const KeyVaultException('KEY_CORRUPTED');
    }
  }

  @override
  Future<void> storeDatabaseKey(DatabaseKey key) async {
    try {
      await _storage.write(key: _entry, value: base64Encode(key.bytes));
    } on Exception {
      throw const KeyVaultException('KEY_WRITE_FAILED');
    }
    final back = await readDatabaseKey();
    if (back == null || !back.sameAs(key)) {
      throw const KeyVaultException('KEY_VERIFY_FAILED');
    }
  }
}
