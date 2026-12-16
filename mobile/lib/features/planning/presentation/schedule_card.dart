import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/features/planning/domain/schedule.dart';
import 'package:financial_assistant/features/planning/presentation/planning_providers.dart';

/// Rappel des échéances en retard ou proches sur l'accueil (EF-073). Rien à
/// rappeler : pas de carte, la liste des portefeuilles prime.
class ScheduleCard extends ConsumerWidget {
  const ScheduleCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = ref.watch(scheduleProvider(30)).value;
    final late = r?.late.length ?? 0;
    final soon = r?.soon ?? 0;
    if (late + soon == 0) return const SizedBox.shrink();
    final reminder = [
      if (late > 0) '$late en retard',
      if (soon > 0) '$soon dans les ${ScheduleReport.reminderDays} jours',
    ].join(' · ');
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: ListTile(
        key: const Key('dashboard-schedule'),
        dense: true,
        leading: Icon(
          late > 0 ? Icons.warning_amber_outlined : Icons.event_note_outlined,
        ),
        title: const Text('Échéancier'),
        subtitle: Text(reminder),
        onTap: () => context.push('/schedule'),
      ),
    );
  }
}
