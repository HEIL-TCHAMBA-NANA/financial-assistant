import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/data_revision.dart';
import 'package:financial_assistant/features/coach/application/alert_service.dart';
import 'package:financial_assistant/features/coach/domain/alert.dart';
import 'package:financial_assistant/features/coach/domain/habits.dart';
import 'package:financial_assistant/features/coach/presentation/alert_texts.dart';
import 'package:financial_assistant/features/coach/presentation/coach_providers.dart';
import 'package:financial_assistant/features/coach/presentation/habit_texts.dart';

const _error = 'Une erreur est survenue. Rien n\'a été modifié.';

/// Cloche de l'accueil, avec le nombre d'alertes non lues.
class AlertsButton extends ConsumerWidget {
  const AlertsButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(alertReportProvider).value?.unread.length ?? 0;
    return IconButton(
      key: const Key('open-alerts'),
      tooltip: n == 0 ? 'Alertes' : 'Alertes : $n non lues',
      icon: Badge.count(
        count: n,
        isLabelVisible: n > 0,
        child: const Icon(Icons.notifications_outlined),
      ),
      onPressed: () => context.push('/alerts'),
    );
  }
}

/// Centre d'alertes (ADR-097) : constats de règles fixes, expliqués.
class AlertsScreen extends ConsumerWidget {
  const AlertsScreen({super.key});

  Future<void> _read(WidgetRef ref, Iterable<Alert> alerts) async {
    final owner = await ref.read(ownerProvider.future);
    await ref.read(alertServiceProvider).markRead(owner, alerts);
    ref.read(dataRevisionProvider.notifier).bump();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final report = ref.watch(alertReportProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alertes'),
        actions: [
          IconButton(
            key: const Key('alert-settings'),
            tooltip: 'Réglages des alertes',
            icon: const Icon(Icons.tune),
            onPressed: () => context.push('/alerts/settings'),
          ),
        ],
      ),
      body: report.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(child: Text(_error)),
        data: (r) => _list(context, ref, r),
      ),
    );
  }

  Widget _list(BuildContext context, WidgetRef ref, AlertReport r) => ListView(
    padding: const EdgeInsets.only(bottom: 32),
    children: [
      const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'Des règles fixes, calculées sur ce téléphone à partir de vos '
          'opérations. Elles ne bloquent rien : c\'est vous qui décidez.',
        ),
      ),
      ListTile(
        key: const Key('open-habits'),
        leading: const Icon(Icons.insights_outlined),
        title: const Text('Habitudes et bilans'),
        subtitle: const Text('Indicateurs, engagements, semaine et mois.'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/habits'),
      ),
      const Divider(),
      if (r.unread.isEmpty)
        const ListTile(
          key: Key('no-alert'),
          leading: Icon(Icons.check_circle_outline),
          title: Text('Aucune nouvelle alerte.'),
        ),
      if (r.unread.length > 1)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              key: const Key('read-all'),
              onPressed: () => _read(ref, r.unread),
              child: const Text('Tout marquer comme lu'),
            ),
          ),
        ),
      for (final a in r.unread) _tile(context, ref, a, unread: true),
      if (r.read.isNotEmpty)
        ExpansionTile(
          key: const Key('read-alerts'),
          title: Text('Déjà lues, toujours vraies (${r.read.length})'),
          children: [
            for (final a in r.read) _tile(context, ref, a, unread: false),
          ],
        ),
    ],
  );

  Widget _tile(
    BuildContext context,
    WidgetRef ref,
    Alert a, {
    required bool unread,
  }) {
    final t = ruleText(a.rule);
    return ExpansionTile(
      key: Key('alert-${a.key}'),
      leading: Icon(
        a.rule.essential
            ? Icons.warning_amber_rounded
            : Icons.notifications_outlined,
        color: a.rule.essential ? Theme.of(context).colorScheme.error : null,
      ),
      title: Text(t.name),
      subtitle: Text(alertFinding(a)),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      children: [
        Text('Règle : ${t.rule}'),
        const SizedBox(height: 4),
        Text('À savoir : ${t.hypothesis}'),
        Wrap(
          spacing: 8,
          children: [
            TextButton(
              onPressed: () =>
                  a.route == '/envelopes' || a.route == '/operations'
                  ? context.go(a.route)
                  : context.push(a.route),
              child: const Text('Ouvrir'),
            ),
            if (unread)
              TextButton(
                key: Key('read-${a.key}'),
                onPressed: () => _read(ref, [a]),
                child: const Text('Marquer comme lue'),
              ),
          ],
        ),
      ],
    );
  }
}

/// Règles désactivables et dimension spirituelle (US-110, US-021).
class AlertSettingsScreen extends ConsumerWidget {
  const AlertSettingsScreen({super.key});

  Future<void> _save(
    WidgetRef ref,
    Future<void> Function(AlertService s, String owner) action,
  ) async {
    final owner = await ref.read(ownerProvider.future);
    await action(ref.read(alertServiceProvider), owner);
    ref.read(dataRevisionProvider.notifier).bump();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Réglages des alertes')),
    body: ref
        .watch(alertSettingsProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => const Center(child: Text(_error)),
          data: (s) => ListView(
            children: [
              const _LevelChoice(),
              const Divider(),
              SwitchListTile(
                key: const Key('spiritual'),
                title: const Text('Dimension spirituelle'),
                subtitle: const Text(
                  'Affiche les rappels de dîme et un verset par semaine. La '
                  'répartition de vos revenus ne change pas.',
                ),
                value: s.spiritual,
                onChanged: (v) =>
                    _save(ref, (a, owner) => a.setSpiritual(owner, on: v)),
              ),
              const Divider(),
              for (final r in AlertRule.values)
                SwitchListTile(
                  key: Key('rule-${r.code}'),
                  title: Text(ruleText(r).name),
                  subtitle: Text(
                    r.essential
                        ? 'Toujours active : protège vos données ou votre '
                              'argent.'
                        : ruleText(r).rule,
                  ),
                  value: s.active(r),
                  onChanged: r.essential || (r.spiritual && !s.spiritual)
                      ? null
                      : (v) => _save(
                          ref,
                          (a, owner) => a.setRule(owner, r, on: v),
                        ),
                ),
            ],
          ),
        ),
  );
}

/// Niveau du coach (US-020) : ne change que les alertes affichées.
class _LevelChoice extends ConsumerWidget {
  const _LevelChoice();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chosen = ref.watch(chosenLevelProvider);
    if (!chosen.hasValue) return const SizedBox.shrink();
    return RadioGroup<CoachLevel?>(
      groupValue: chosen.value,
      onChanged: (v) async {
        final owner = await ref.read(ownerProvider.future);
        await ref.read(habitServiceProvider).setLevel(owner, v);
        ref.read(dataRevisionProvider.notifier).bump();
      },
      child: Column(
        children: [
          const ListTile(
            title: Text('Niveau du coach'),
            subtitle: Text(
              'Change seulement les alertes affichées. Les règles qui '
              'protègent votre argent restent actives.',
            ),
          ),
          for (final l in <CoachLevel?>[null, ...CoachLevel.values])
            RadioListTile<CoachLevel?>(
              key: Key('level-${l?.code ?? 'ADAPTIVE'}'),
              value: l,
              title: Text(levelName(l)),
              subtitle: Text(levelDetail(l)),
            ),
        ],
      ),
    );
  }
}
