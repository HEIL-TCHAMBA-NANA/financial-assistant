import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/backup/backup_archive.dart';
import 'package:financial_assistant/core/backup/backup_messages.dart';
import 'package:financial_assistant/core/backup/backup_providers.dart';
import 'package:financial_assistant/core/security/security_providers.dart';
import 'package:financial_assistant/core/ui/widgets.dart';

/// Sauvegarde chiffrée, après authentification : aussi l'export chiffré
/// (DM-20, ADR-101).
Future<void> createBackup(BuildContext context, WidgetRef ref) async {
  if (!await confirmIdentity(ref, 'Créer une sauvegarde')) {
    if (context.mounted) showMessage(context, 'Authentification requise.');
    return;
  }
  try {
    final info = await ref.read(backupServiceProvider).create();
    ref.invalidate(backupReminderProvider);
    if (!context.mounted) return;
    showMessage(
      context,
      info == null
          ? 'Sauvegarde annulée : aucun fichier enregistré.'
          : 'Sauvegarde chiffrée et vérifiée (${info.wallets} '
                'portefeuille(s), ${info.transactions} opération(s)). '
                'Gardez-la avec votre clé de récupération, en lieux séparés.',
    );
  } on BackupException catch (e) {
    if (context.mounted) showMessage(context, backupMessage(e.code));
  } on Exception {
    if (context.mounted) showMessage(context, backupMessage('BACKUP_FAILED'));
  }
}
