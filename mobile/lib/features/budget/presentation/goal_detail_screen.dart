import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/budget/domain/goal.dart';
import 'package:financial_assistant/features/budget/presentation/budget_providers.dart';
import 'package:financial_assistant/features/budget/presentation/cycle_screen.dart';
import 'package:financial_assistant/features/budget/presentation/goals_screen.dart';
import 'package:financial_assistant/features/budget/presentation/messages.dart';

String _statusText(GoalStatus s) => switch (s) {
  GoalStatus.active => 'En cours',
  GoalStatus.suspended => 'Suspendu',
  GoalStatus.closed => 'Clôturé',
};

class GoalDetailScreen extends ConsumerStatefulWidget {
  const GoalDetailScreen({required this.goalId, super.key});

  final String goalId;

  @override
  ConsumerState<GoalDetailScreen> createState() => _GoalDetailState();
}

class _GoalDetailState extends ConsumerState<GoalDetailScreen> {
  bool _busy = false;

  Future<void> _setStatus(GoalStatus status, String done) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(goalServiceProvider)
          .setStatus(
            ownerId: await ref.read(ownerProvider.future),
            idempotencyKey: 'ui-${const SecureUuidGenerator().newId()}',
            goalId: widget.goalId,
            status: status,
          );
      refreshBudget(ref);
      if (mounted) showMessage(context, done);
    } on Exception catch (e) {
      if (mounted) showMessage(context, budgetErrorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _close(GoalView g) async {
    final ok = await confirmDialog(
      context,
      title: 'Clôturer cet objectif ?',
      message:
          '${g.reached ? '' : 'La cible n\'est pas atteinte ou reste '
                    'inconnue. '}Aucune dépense n\'est enregistrée : '
          '${formatXaf(g.reserved)} restent dans la sous-enveloppe '
          '« ${g.label} ». Un objectif clôturé ne se rouvre pas.',
      confirmLabel: 'Clôturer',
    );
    if (ok && mounted) await _setStatus(GoalStatus.closed, 'Objectif clôturé.');
  }

  @override
  Widget build(BuildContext context) {
    final report = ref.watch(goalReportProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Objectif')),
      body: report.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(budgetErrorMessage(e))),
        data: (r) {
          final g = r.goals
              .where((g) => g.goal.id == widget.goalId)
              .firstOrNull;
          return g == null
              ? const Center(child: Text('Objectif introuvable.'))
              : _body(g);
        },
      ),
    );
  }

  static String _needsText(GoalView g) => switch (g.needs) {
    null =>
      'Dépenses essentielles inconnues : il faut au moins un cycle complet '
          'terminé, après le premier, ou un montant choisi par vous.',
    final n =>
      '${g.goal.settings.months} mois × ${formatXaf(n.minor)} de dépenses '
          'essentielles (${switch (n.cycles) {
            0 => 'montant choisi par vous',
            1 => 'dernier cycle terminé',
            final c => 'moyenne de $c cycles terminés',
          }})',
  };

  Widget _body(GoalView g) {
    final theme = Theme.of(context).textTheme;
    final goal = g.goal;
    final s = goal.settings;
    final per = g.perCycle;
    final rest = g.remaining;
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        ListTile(
          title: Text(g.label, style: theme.titleLarge),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(goalProgressText(g), key: const Key('goal-progress')),
              GoalProgressBar(g),
              if (rest != null && rest > BigInt.zero)
                Text('Reste à réserver : ${formatXaf(rest)}'),
              if (g.reached) const Text('Cible atteinte'),
              if (goal.kind == GoalKind.emergency) Text(_needsText(g)),
              Text('Priorité ${priorityText(s.priority)}'),
              if (s.dueOn != null)
                Text(
                  '${g.late ? 'En retard, échéance' : 'Échéance'} : '
                  '${formatDay(s.dueOn!)}',
                ),
              if (per != null)
                Text(
                  'Pour y arriver : ${formatXaf(per)} par cycle, '
                  '${g.cyclesLeft} cycle(s) restant(s)'
                  '${g.fundingCycles == g.cyclesLeft ? '' : ', dont '
                            '${g.cyclesLeft! - g.fundingCycles!} sans revenu'}',
                  key: const Key('goal-per-cycle'),
                ),
              if (g.noIncomeBeforeDue)
                const Text(
                  'Aucun revenu prévu avant l\'échéance : elle ne peut être '
                  'tenue qu\'avec de l\'argent déjà disponible.',
                  key: Key('goal-no-income'),
                ),
              if (goal.status != GoalStatus.active)
                Text(_statusText(goal.status)),
            ],
          ),
        ),
        if (goal.isOpen)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                FilledButton(
                  key: const Key('goal-reserve'),
                  onPressed: _busy
                      ? null
                      : () => context.push('/goals/${goal.id}/reserve'),
                  child: const Text('Mettre de côté'),
                ),
                OutlinedButton(
                  key: const Key('goal-edit'),
                  onPressed: _busy
                      ? null
                      : () => context.push('/goals/${goal.id}/edit'),
                  child: const Text('Modifier'),
                ),
                OutlinedButton(
                  key: const Key('goal-suspend'),
                  onPressed: _busy
                      ? null
                      : goal.status == GoalStatus.active
                      ? () => _setStatus(
                          GoalStatus.suspended,
                          'Objectif suspendu. L\'argent reste réservé.',
                        )
                      : () => _setStatus(GoalStatus.active, 'Objectif repris.'),
                  child: Text(
                    goal.status == GoalStatus.active
                        ? 'Suspendre'
                        : 'Reprendre',
                  ),
                ),
                OutlinedButton(
                  key: const Key('goal-close'),
                  onPressed: _busy ? null : () => _close(g),
                  child: const Text('Clôturer'),
                ),
              ],
            ),
          ),
        ListTile(
          leading: const Icon(Icons.savings_outlined),
          title: const Text('Voir la sous-enveloppe'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/envelopes/${goal.envelopeId}'),
        ),
        ExpansionTile(
          key: const Key('goal-history'),
          title: Text('Historique (${goal.versions.length})'),
          children: [
            for (final v in goal.versions.reversed)
              ListTile(
                dense: true,
                title: Text(
                  '${formatDateTime(v.at)} · ${_statusText(v.status)}',
                ),
                subtitle: Text(
                  [
                    v.settings.label,
                    if (v.settings.months != null)
                      '${v.settings.months} mois'
                    else if (v.settings.targetMinor == null)
                      'sans cible'
                    else
                      'cible '
                          '${formatXaf(BigInt.from(v.settings.targetMinor!))}',
                    if (v.settings.dueOn != null)
                      'échéance ${formatDay(v.settings.dueOn!)}',
                    'priorité ${priorityText(v.settings.priority)}',
                    '${formatXaf(v.reserved)} réservés',
                  ].join(' · '),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
