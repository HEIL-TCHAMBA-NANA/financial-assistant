import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/backup/backup_providers.dart';
import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/data_revision.dart';
import 'package:financial_assistant/features/coach/application/alert_service.dart';

/// Centre d'alertes, fourni par la couche `app` (ou un test).
final alertServiceProvider = Provider<AlertService>(
  (ref) => throw UnimplementedError('alertServiceProvider non fourni'),
);

final alertReportProvider = FutureProvider<AlertReport>((ref) async {
  ref.watch(dataRevisionProvider);
  // Une sauvegarde faite retire son rappel.
  ref.watch(backupReminderProvider);
  final owner = await ref.watch(ownerProvider.future);
  return ref.watch(alertServiceProvider).report(owner);
});

final alertSettingsProvider = FutureProvider<AlertSettings>((ref) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(ownerProvider.future);
  return ref.watch(alertServiceProvider).settings(owner);
});
