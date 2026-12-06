import 'package:financial_assistant/core/security/database_key.dart';
import 'package:financial_assistant/core/security/key_vault.dart';

/// Coffre en mémoire pour les tests (aucun Keystore sur l'hôte).
final class MemoryKeyVault implements KeyVault {
  DatabaseKey? stored;
  bool unreadable = false;
  bool failWrites = false;
  int writes = 0;

  @override
  Future<DatabaseKey?> readDatabaseKey() async {
    if (unreadable) throw const KeyVaultException('KEY_UNREADABLE');
    final k = stored;
    return k == null ? null : DatabaseKey(k.bytes);
  }

  @override
  Future<void> storeDatabaseKey(DatabaseKey key) async {
    if (failWrites) throw const KeyVaultException('KEY_WRITE_FAILED');
    writes++;
    stored = DatabaseKey(key.bytes);
  }
}
