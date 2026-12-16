import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/features/budget/application/goal_service.dart';
import 'package:financial_assistant/features/budget/domain/goal.dart';
import 'package:financial_assistant/features/budget/presentation/budget_providers.dart';
import 'package:financial_assistant/features/budget/presentation/cycle_screen.dart';
import 'package:financial_assistant/features/budget/presentation/messages.dart';
import 'package:financial_assistant/features/budget/presentation/statistics_screen.dart';

String priorityText(GoalPriority p) => switch (p) {
  GoalPriority.high => 'haute',
  GoalPriority.normal => 'normale',
  GoalPriority.low => 'basse',
};

/// « 45 000 FCFA sur 90 000 FCFA (50 %) », ou cible inconnue.
String goalProgressText(GoalView g) => g.target == null
    ? '${formatXaf(g.reserved)} réservés · cible inconnue'
    : '${formatXaf(g.reserved)} sur ${formatXaf(g.target!)} '
          '(${formatRate(g.progress)})';

/// Barre de progression ; absente sans cible. Le texte porte la valeur.
class GoalProgressBar extends StatelessWidget {
  const GoalProgressBar(this.g, {super.key});

  final GoalView g;

  @override
  Widget build(BuildContext context) {
    final p = g.progress;
    if (p == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: ExcludeSemantics(
        child: LinearProgressIndicator(
          value: g.reached ? 1 : p.permille.toInt() / 1000,
        ),
      ),
    );
  }
}

/// Objectifs d'épargne et fonds d'urgence (ADR-095).
class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final report = ref.watch(goalReportProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Objectifs')),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add-goal'),
        onPressed: () => context.push('/goals/new'),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
      body: report.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(budgetErrorMessage(e))),
        data: (r) => _list(context, r),
      ),
    );
  }

  Widget _list(BuildContext context, GoalReport r) {
    final active = r.withStatus(GoalStatus.active).toList();
    final suspended = r.withStatus(GoalStatus.suspended).toList();
    final closed = r.withStatus(GoalStatus.closed).toList();
    Widget title(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
    return ListView(
      padding: const EdgeInsets.only(bottom: 96),
      children: [
        ListTile(
          title: const Text('Réservé pour mes objectifs'),
          subtitle: Text(
            formatXaf(r.reserved),
            key: const Key('goals-reserved'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Cet argent fait déjà partie de Savings : il n\'est pas compté en '
            'plus.',
          ),
        ),
        if (r.emergency == null)
          Card(
            margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: ListTile(
              key: const Key('add-emergency'),
              leading: const Icon(Icons.health_and_safety_outlined),
              title: const Text('Préparer un fonds d\'urgence'),
              subtitle: const Text(
                '${GoalSettings.defaultMonths} mois de dépenses essentielles, '
                'réglable.',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/goals/new?kind=emergency'),
            ),
          ),
        title('En cours'),
        if (active.isEmpty)
          const ListTile(dense: true, title: Text('Aucun objectif.')),
        for (final g in active) _tile(context, g),
        if (suspended.isNotEmpty) title('Suspendus'),
        for (final g in suspended) _tile(context, g),
        if (closed.isNotEmpty)
          ExpansionTile(
            key: const Key('closed-goals'),
            title: Text('Clôturés (${closed.length})'),
            children: [for (final g in closed) _tile(context, g)],
          ),
      ],
    );
  }

  Widget _tile(BuildContext context, GoalView g) {
    final due = g.goal.settings.dueOn;
    final per = g.perCycle;
    return ListTile(
      key: Key('goal-${g.label}'),
      leading: Icon(
        g.late
            ? Icons.warning_amber_outlined
            : g.reached
            ? Icons.check_circle_outline
            : g.goal.kind == GoalKind.emergency
            ? Icons.health_and_safety_outlined
            : Icons.flag_outlined,
      ),
      title: Text(g.label),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(goalProgressText(g)),
          GoalProgressBar(g),
          if (g.reached && g.goal.isOpen)
            const Text('Cible atteinte')
          else if (g.late)
            Text('En retard : prévu le ${formatDay(due!)}')
          else if (g.noIncomeBeforeDue)
            Text('Aucun revenu prévu avant le ${formatDay(due!)}')
          else if (per != null)
            Text('${formatXaf(per)} par cycle jusqu\'au ${formatDay(due!)}'),
        ],
      ),
      onTap: () => context.push('/goals/${g.goal.id}'),
    );
  }
}
