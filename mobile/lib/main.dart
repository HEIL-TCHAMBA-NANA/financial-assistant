import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'package:financial_assistant/app/dependencies.dart';
import 'package:financial_assistant/app/secure_root.dart';
import 'package:financial_assistant/app/session_controller.dart';
import 'package:financial_assistant/core/backup/backup_providers.dart';
import 'package:financial_assistant/core/backup/recovery_copies.dart';
import 'package:financial_assistant/core/backup/restore.dart';
import 'package:financial_assistant/core/config/app_environment.dart';
import 'package:financial_assistant/core/database/encrypted_database.dart';
import 'package:financial_assistant/core/security/authenticator.dart';
import 'package:financial_assistant/core/security/key_vault.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final env = AppEnvironment.current();
  Future<DatabaseGate> gate() async {
    final dir = await getApplicationDocumentsDirectory();
    return DatabaseGate(
      environment: env,
      vault: SecureStorageKeyVault(
        namespace: 'financial_assistant_${env.name}',
      ),
      file: File('${dir.path}/${env.databaseName}.sqlite'),
    );
  }

  final controller = SessionController(
    environment: env,
    authenticator: LocalAuthAuthenticator(),
    openDatabase: () async => (await gate()).unlock(),
    restoreDatabase: (backup, key) async =>
        (await gate()).restore(backup: backup, key: key),
  );
  runApp(
    SecureAppRoot(
      controller: controller,
      overrides: [
        ...appOverrides,
        recoveryCopyStoreProvider.overrideWithValue(RecoveryCopyStore(gate)),
      ],
    ),
  );
}
