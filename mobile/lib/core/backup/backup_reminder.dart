import 'package:drift/drift.dart';

import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/ids/id_generator.dart';

/// Rappel de sauvegarde dans l'application (MNT-005) : aucune notification
/// Android, aucune permission, aucun réseau. Seules la date et la version
/// de schéma des sauvegardes réussies sont gardées (`backup_events`).
const backupReminderAfter = Duration(days: 7);

/// Trace une sauvegarde enregistrée avec succès.
Future<void> recordBackupEvent(AppDatabase db, DateTime at) => db.customInsert(
  'INSERT INTO backup_events (id, created_at, schema_version) '
  'VALUES (?, ?, ?)',
  variables: [
    Variable(const SecureUuidGenerator().newId()),
    Variable(at.toUtc().millisecondsSinceEpoch),
    Variable(AppDatabase.latestVersion),
  ],
);

/// Date de la dernière sauvegarde tracée, ou `null` s'il n'y en a aucune.
Future<DateTime?> lastBackupAt(AppDatabase db) async {
  final row = await db
      .customSelect('SELECT max(created_at) AS t FROM backup_events')
      .getSingle();
  final ms = row.read<int?>('t');
  return ms == null
      ? null
      : DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
}

/// Faut-il rappeler de sauvegarder ? Oui sans sauvegarde tracée, ou si la
/// dernière date de plus de 7 jours.
bool backupReminderDue(DateTime? last, DateTime now) =>
    last == null || now.toUtc().difference(last) > backupReminderAfter;
