import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/data_revision.dart';
import 'package:financial_assistant/core/ui/preferences.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/coach/application/habit_service.dart';
import 'package:financial_assistant/features/coach/domain/habits.dart';
import 'package:financial_assistant/features/coach/domain/verses.dart';
import 'package:financial_assistant/features/coach/presentation/alert_texts.dart';
import 'package:financial_assistant/features/coach/presentation/coach_providers.dart';
import 'package:financial_assistant/features/coach/presentation/habit_texts.dart';

/// Habitudes, engagements et bilans (ADR-099) : constats séparés, aucun
/// score global.
class HabitsScreen extends ConsumerWidget {
  const HabitsScreen({super.key});

  Future<void> _save(
    WidgetRef ref,
    Future<void> Function(HabitService s, String owner) action,
  ) async {
    final owner = await ref.read(ownerProvider.future);
    await action(ref.read(habitServiceProvider), owner);
    ref.read(dataRevisionProvider.notifier).bump();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Habitudes et bilans')),
    body: ref
        .watch(habitReportProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => const Center(
            child: Text('Une erreur est survenue. Rien n\'a été modifié.'),
          ),
          data: (r) => _list(context, ref, r),
        ),
  );

  Widget _section(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall),
  );

  Widget _list(BuildContext context, WidgetRef ref, HabitReport r) => ListView(
    padding: const EdgeInsets.only(bottom: 32),
    children: [
      const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'Des constats séparés, sans note globale. Ils ne changent ni vos '
          'soldes ni vos enveloppes.',
        ),
      ),
      if (r.todayCovered)
        const ListTile(
          key: Key('today-done'),
          leading: Icon(Icons.check_circle_outline),
          title: Text('Aujourd\'hui : journée à jour'),
        )
      else
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: OutlinedButton.icon(
            key: const Key('confirm-today'),
            icon: const Icon(Icons.event_available_outlined),
            label: const Text('Rien à noter aujourd\'hui'),
            onPressed: () => _save(ref, (s, owner) => s.confirmToday(owner)),
          ),
        ),
      ListTile(
        key: const Key('coach-level'),
        leading: const Icon(Icons.tune),
        title: Text(
          r.chosenLevel == null
              ? 'Niveau du coach : ${levelName(r.level)} (adaptatif)'
              : 'Niveau du coach : ${levelName(r.level)}',
        ),
        subtitle: Text(levelReasonText(r.levelReason)),
        onTap: () => context.push('/alerts/settings'),
      ),
      if (r.signals.isNotEmpty) ...[
        _section(context, 'Signaux potentiels'),
        for (final s in r.signals) _signal(s, r.activeGoals),
      ],
      _section(context, 'Engagements actifs'),
      if (r.commitments.isEmpty)
        const ListTile(
          key: Key('no-commitment'),
          title: Text('Aucun engagement.'),
          subtitle: Text('Ouvrez un indicateur pour vous y engager.'),
        ),
      for (final MapEntry(:key, :value) in r.commitments.entries)
        ListTile(
          key: Key('commitment-${key.code}'),
          leading: const Icon(Icons.flag_outlined),
          title: Text(habitText(key).name),
          subtitle: Text(
            '${habitStateText(r.indicator(key).state)}. Depuis le '
            '${alertDay(_day(value))}.',
          ),
        ),
      _section(context, 'Indicateurs'),
      for (final i in r.indicators)
        ExpansionTile(
          key: Key('habit-${i.kind.code}'),
          leading: Icon(switch (i.state) {
            HabitState.kept => Icons.check_circle_outline,
            HabitState.watch => Icons.visibility_outlined,
            HabitState.unknown => Icons.hourglass_empty,
          }),
          title: Text(habitText(i.kind).name),
          subtitle: Text('${habitStateText(i.state)}. ${habitFinding(i)}'),
          childrenPadding: const EdgeInsets.only(bottom: 8),
          children: [
            ListTile(title: Text('Règle : ${habitText(i.kind).rule}')),
            SwitchListTile(
              key: Key('commit-${i.kind.code}'),
              title: const Text('Je m\'engage à le tenir'),
              value: r.commitments.containsKey(i.kind),
              onChanged: (v) =>
                  _save(ref, (s, owner) => s.commit(owner, i.kind, on: v)),
            ),
          ],
        ),
      _section(context, 'Bilans'),
      _review('week', 'Bilan de la semaine', r.weekDue, context),
      _review('month', 'Bilan du mois', r.cycleDue, context),
      ListTile(
        key: const Key('open-derogations'),
        leading: const Icon(Icons.lock_open_outlined),
        title: const Text('Dérogations Savings'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/cycle/derogations'),
      ),
      if (ref.watch(spiritualDimensionProvider)) VerseCard(today: r.today),
    ],
  );

  static CivilDay _day(DateTime utc) {
    final t = utc.toLocal();
    return CivilDay(t.year, t.month, t.day);
  }

  Widget _signal(HabitSignal s, List<String> goals) => ListTile(
    key: Key('signal-${s.kind.code}'),
    leading: const Icon(Icons.info_outline),
    title: Text(signalName(s.kind)),
    subtitle: Text(
      [
        signalFinding(s.kind, s.count),
        if (s.labels.isNotEmpty) 'Concerne : ${s.labels.join(', ')}.',
        if (s.kind == HabitSignalKind.repeatedWithdrawals && goals.isNotEmpty)
          'Vos objectifs en cours : ${goals.join(', ')}.',
        'L\'application ne connaît pas vos raisons.',
      ].join(' '),
    ),
  );

  Widget _review(String path, String title, Cycle? due, BuildContext context) =>
      ListTile(
        key: Key('open-review-$path'),
        leading: const Icon(Icons.fact_check_outlined),
        title: Text(title),
        subtitle: Text(
          due == null ? 'Rien à revoir pour le moment.' : 'À faire.',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/habits/review/$path'),
      );
}

/// Verset de la semaine (DM-19), seulement avec la dimension spirituelle.
class VerseCard extends StatelessWidget {
  const VerseCard({required this.today, super.key});

  final CivilDay today;

  @override
  Widget build(BuildContext context) {
    final v = verses[weekNumber(today) % verses.length];
    return Card(
      key: const Key('verse'),
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(v.context, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Text('« ${v.text} »'),
            const SizedBox(height: 4),
            Text('${v.reference}, Louis Segond 1910'),
          ],
        ),
      ),
    );
  }
}
