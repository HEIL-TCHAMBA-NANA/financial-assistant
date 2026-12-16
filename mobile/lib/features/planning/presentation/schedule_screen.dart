import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/features/planning/domain/schedule.dart';
import 'package:financial_assistant/features/planning/presentation/messages.dart';
import 'package:financial_assistant/features/planning/presentation/planning_providers.dart';

String _originText(ScheduleOrigin o) => switch (o) {
  ScheduleOrigin.recurrence => 'Récurrence',
  ScheduleOrigin.expectedIncome => 'Revenu attendu',
  ScheduleOrigin.debt => 'Je dois',
  ScheduleOrigin.receivable => 'On me doit',
};

/// Échéancier (US-079) : attendu et réalisé dans des sections séparées
/// (AC-079-01).
class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  int _days = 30;

  @override
  Widget build(BuildContext context) {
    final report = ref.watch(scheduleProvider(_days));
    return Scaffold(
      appBar: AppBar(title: const Text('Échéancier')),
      body: report.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(planningErrorMessage(e))),
        data: (r) => ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            ListTile(
              key: const Key('open-recurrences'),
              leading: const Icon(Icons.repeat),
              title: const Text('Mes récurrences'),
              subtitle: const Text('Loyer, abonnement, salaire…'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/recurrences'),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Ce qui est attendu n\'est pas de l\'argent : rien n\'est '
                'enregistré sans votre confirmation.',
              ),
            ),
            if (r.late.isNotEmpty)
              ..._section('En retard', r.late, 'late', expected: true),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: SegmentedButton<int>(
                key: const Key('schedule-days'),
                segments: const [
                  ButtonSegment(value: 30, label: Text('30 jours')),
                  ButtonSegment(value: 90, label: Text('90 jours')),
                ],
                selected: {_days},
                onSelectionChanged: (s) => setState(() => _days = s.first),
              ),
            ),
            ..._section('Attendu', r.upcoming, 'upcoming', expected: true),
            const Divider(),
            ..._section(
              'Réalisé, 30 derniers jours',
              r.realized,
              'realized',
              expected: false,
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _section(
    String title,
    List<ScheduleItem> items,
    String key, {
    required bool expected,
  }) {
    final income = ScheduleReport.total(items, incoming: true);
    final outcome = ScheduleReport.total(items, incoming: false);
    return [
      ListTile(
        key: Key('schedule-$key'),
        title: Text(title, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(
          items.isEmpty
              ? 'Rien.'
              : expected
              ? 'À recevoir : ${formatXaf(income)}\n'
                    'À payer : ${formatXaf(outcome)}'
              : 'Reçu : ${formatXaf(income)}\nPayé : ${formatXaf(outcome)}',
        ),
      ),
      for (final i in items) _tile(i),
    ];
  }

  Widget _tile(ScheduleItem i) {
    final amount = formatXaf(BigInt.from(i.realizedMinor ?? i.expectedMinor!));
    final due = i.dueOn;
    return ListTile(
      leading: Icon(
        i.realized
            ? Icons.check_circle_outline
            : i.incoming
            ? Icons.south_west
            : Icons.north_east,
      ),
      title: Text(i.label),
      subtitle: Text(
        '${i.incoming ? 'Entrée' : 'Sortie'} de $amount\n'
        '${i.realized ? 'Fait le ${shortDay(i.realizedOn!)}'
                  '${due == null ? '' : ', prévu le ${shortDay(due)}'}' : 'Prévu le ${shortDay(due!)}'}'
        ' · ${_originText(i.origin)}',
      ),
      onTap: () => context.push(i.route),
    );
  }
}
