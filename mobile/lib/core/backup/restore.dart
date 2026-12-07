import 'dart:io';

import 'package:financial_assistant/core/backup/backup_archive.dart';
import 'package:financial_assistant/core/database/encrypted_database.dart';
import 'package:financial_assistant/core/security/database_key.dart';
import 'package:financial_assistant/core/security/key_vault.dart';
import 'package:financial_assistant/core/security/recovery_key.dart';

/// Restauration au niveau du portier de base (US-119, ADR-085), base
/// fermée :
/// 1. clé de l'appareil lue dans le coffre ; si elle n'existe pas
///    (réinstallation, autre téléphone, Keystore effacé), une nouvelle clé
///    est générée. Un coffre illisible n'est **jamais** écrasé ;
/// 2. sauvegarde copiée, contrôlée, migrée et re-chiffrée à part ;
/// 3. nouvelle clé enregistrée seulement après ce succès ;
/// 4. installation : l'ancienne base est renommée et conservée.
/// À chaque étape, un échec laisse la base courante intacte.
extension DatabaseGateRestore on DatabaseGate {
  Future<BackupInfo> restore({
    required File backup,
    required RecoveryKey key,
    DateTime Function()? clock,
  }) async {
    if (!encrypted) throw const BackupException('RESTORE_FAILED');
    DatabaseKey? deviceKey;
    try {
      deviceKey = await vault.readDatabaseKey();
    } on KeyVaultException {
      throw const BackupException('KEY_UNREADABLE');
    }
    final fresh = deviceKey == null;
    deviceKey ??= DatabaseKey.generate();
    final staging = File('${file.path}.restoring');
    try {
      final info = await BackupArchive.stage(
        backup: backup,
        key: key,
        deviceKey: deviceKey,
        staging: staging,
        environment: environment,
      );
      if (fresh) {
        try {
          await vault.storeDatabaseKey(deviceKey);
        } on KeyVaultException {
          throw const BackupException('KEY_UNREADABLE');
        }
      }
      await BackupArchive.install(
        staging: staging,
        main: file,
        now: (clock ?? DateTime.now)(),
      );
      return info;
    } finally {
      if (staging.existsSync()) staging.deleteSync();
      deviceKey.wipe();
    }
  }
}
