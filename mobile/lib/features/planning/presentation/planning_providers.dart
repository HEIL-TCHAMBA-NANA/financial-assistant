import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/data_revision.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/planning/application/recurrence_service.dart';
import 'package:financial_assistant/features/planning/application/schedule_service.dart';
import 'package:financial_assistant/features/planning/domain/recurrence.dart';
import 'package:financial_assistant/features/planning/domain/schedule.dart';

/// Services fournis par la couche `app` (ou un test).
final recurrenceServiceProvider = Provider<RecurrenceService>(
  (ref) => throw UnimplementedError('recurrenceServiceProvider non fourni'),
);

final scheduleServiceProvider = Provider<ScheduleService>(
  (ref) => throw UnimplementedError('scheduleServiceProvider non fourni'),
);

/// Échéancier pour un horizon en jours.
final scheduleProvider = FutureProvider.family<ScheduleReport, int>((
  ref,
  days,
) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(ownerProvider.future);
  return ref.watch(scheduleServiceProvider).report(owner, days: days);
});

typedef RecurrencesView = ({
  CivilDay today,
  List<Recurrence> recurrences,
  List<Occurrence> occurrences,
});

/// Modèles et échéances de l'année à venir (au moins la prochaine d'un
/// rythme annuel).
final recurrencesProvider = FutureProvider<RecurrencesView>((ref) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(ownerProvider.future);
  final service = ref.watch(recurrenceServiceProvider);
  final today = service.today();
  return (
    today: today,
    recurrences: await service.recurrences(owner),
    occurrences: await service.occurrences(owner, to: today.addDays(366)),
  );
});

final recurrenceChoicesProvider = FutureProvider<RecurrenceChoices>((
  ref,
) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(ownerProvider.future);
  return ref.watch(recurrenceServiceProvider).choices(owner);
});
