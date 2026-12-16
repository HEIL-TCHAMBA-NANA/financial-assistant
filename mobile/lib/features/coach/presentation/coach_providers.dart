import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/backup/backup_providers.dart';
import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/data_revision.dart';
import 'package:financial_assistant/features/coach/application/alert_service.dart';
import 'package:financial_assistant/features/coach/application/habit_service.dart';
import 'package:financial_assistant/features/coach/domain/habits.dart';

/// Centre d'alertes, fourni par la couche `app` (ou un test).
final alertServiceProvider = Provider<AlertService>(
  (ref) => throw UnimplementedError('alertServiceProvider non fourni'),
);

/// Attend que l'accueil ait lu ses propres chiffres : les alertes relisent
/// tout l'historique et retarderaient le tableau de bord (ADR-102). Fourni
/// par la couche `app` ; par défaut, aucune attente.
final alertTurnProvider = Provider<Future<void> Function()>(
  (ref) => () async {},
);

final alertReportProvider = FutureProvider<AlertReport>((ref) async {
  ref.watch(dataRevisionProvider);
  // Une sauvegarde faite retire son rappel.
  ref.watch(backupReminderProvider);
  final owner = await ref.watch(ownerProvider.future);
  final service = ref.watch(alertServiceProvider);
  await ref.read(alertTurnProvider)();
  return service.report(owner);
});

final alertSettingsProvider = FutureProvider<AlertSettings>((ref) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(ownerProvider.future);
  return ref.watch(alertServiceProvider).settings(owner);
});

/// Habitudes et bilans, fournis par la couche `app` (ou un test).
final habitServiceProvider = Provider<HabitService>(
  (ref) => throw UnimplementedError('habitServiceProvider non fourni'),
);

final habitReportProvider = FutureProvider<HabitReport>((ref) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(ownerProvider.future);
  return ref.watch(habitServiceProvider).report(owner);
});

final reviewProvider = FutureProvider.family<ReviewReport, ReviewKind>((
  ref,
  kind,
) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(ownerProvider.future);
  return ref.watch(habitServiceProvider).review(owner, kind);
});

/// Niveau choisi ; `null` : adaptatif.
final chosenLevelProvider = FutureProvider<CoachLevel?>((ref) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(ownerProvider.future);
  return ref.watch(habitServiceProvider).chosenLevel(owner);
});
