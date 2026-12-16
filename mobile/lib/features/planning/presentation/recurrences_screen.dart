import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/features/planning/domain/recurrence.dart';
import 'package:financial_assistant/features/planning/presentation/messages.dart';
import 'package:financial_assistant/features/planning/presentation/planning_providers.dart';

/// Modèles de revenus et dépenses récurrents (US-078).
class RecurrencesScreen extends ConsumerWidget {
  const RecurrencesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(recurrencesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Récurrences')),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add-recurrence'),
        onPressed: () => context.push('/recurrences/new'),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
      body: view.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(planningErrorMessage(e))),
        data: (v) {
          final active = [
            for (final r in v.recurrences)
              if (!r.endedOn(v.today)) r,
          ];
          final ended = [
            for (final r in v.recurrences)
              if (r.endedOn(v.today)) r,
          ];
          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              for (final (kind, title) in [
                (RecurrenceKind.expense, 'Dépenses'),
                (RecurrenceKind.income, 'Revenus'),
              ]) ...[
                ListTile(
                  title: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (!active.any((r) => r.kind == kind))
                  const ListTile(dense: true, title: Text('Aucune.')),
                for (final r in active)
                  if (r.kind == kind) _tile(context, v, r),
              ],
              if (ended.isNotEmpty)
                ExpansionTile(
                  key: const Key('ended-recurrences'),
                  title: Text('Terminées (${ended.length})'),
                  children: [for (final r in ended) _tile(context, v, r)],
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _tile(BuildContext context, RecurrencesView v, Recurrence r) {
    final mine = v.occurrences.where((o) => o.recurrence.id == r.id);
    final late = mine.where((o) => o.status == OccurrenceStatus.late).length;
    final next = mine
        .where((o) => o.status == OccurrenceStatus.upcoming)
        .firstOrNull;
    return ListTile(
      key: Key('recurrence-${r.label}'),
      title: Text(r.label),
      subtitle: Text(
        [
          '${formatXaf(BigInt.from(r.amountMinor))} · ${rhythmText(r.rule)}',
          if (late > 0) '$late en retard',
          if (next != null) 'Prochaine : ${shortDay(next.dueOn)}',
        ].join('\n'),
      ),
      leading: Icon(late > 0 ? Icons.warning_amber_outlined : Icons.repeat),
      onTap: () => context.push('/recurrences/${r.id}'),
    );
  }
}
