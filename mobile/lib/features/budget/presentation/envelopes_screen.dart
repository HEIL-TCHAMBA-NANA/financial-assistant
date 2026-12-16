import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/ui/navigation.dart';
import 'package:financial_assistant/core/ui/preferences.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/budget/application/budget_service.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/budget/presentation/budget_providers.dart';
import 'package:financial_assistant/features/budget/presentation/cycle_screen.dart';
import 'package:financial_assistant/features/budget/presentation/messages.dart';

/// Enveloppes : positions, argent non affecté, déficits (US-045, ADR-026,
/// ADR-028). Un déficit est affiché, jamais compensé automatiquement.
class EnvelopesScreen extends ConsumerWidget {
  const EnvelopesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(budgetOverviewProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Enveloppes'),
        actions: [
          IconButton(
            key: const Key('open-goals'),
            tooltip: 'Objectifs',
            icon: const Icon(Icons.flag_outlined),
            onPressed: () => context.push('/goals'),
          ),
          IconButton(
            key: const Key('open-policy'),
            tooltip: 'Politique de répartition',
            icon: const Icon(Icons.pie_chart_outline),
            onPressed: () => context.push('/envelopes/policy'),
          ),
        ],
      ),
      bottomNavigationBar: const AppNavigationBar(current: 1),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('open-reallocate'),
        onPressed: () => context.push('/envelopes/reallocate'),
        icon: const Icon(Icons.swap_horiz),
        label: const Text('Réaffecter'),
      ),
      body: Column(
        children: [
          const FictitiousDataBanner(),
          Expanded(
            child: overview.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(budgetErrorMessage(e))),
              data: (o) => _OverviewList(o),
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewList extends StatelessWidget {
  const _OverviewList(this.o);

  final BudgetOverview o;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final deficits = [
      for (final b in o.envelopes)
        if (b.isDeficit) b,
    ];
    final unassigned = o.unassignedTotal;
    return ListView(
      padding: const EdgeInsets.only(bottom: 96),
      children: [
        if (o.inconsistentWallets.isNotEmpty)
          Card(
            key: const Key('budget-inconsistent'),
            margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            color: theme.colorScheme.errorContainer,
            child: ListTile(
              leading: const Icon(Icons.report_outlined),
              title: const Text('Écart entre enveloppes et soldes'),
              subtitle: Text(
                'Portefeuille(s) concerné(s) : '
                '${[for (final id in o.inconsistentWallets) o.wallets[id]?.label ?? id].join(', ')}. '
                'Aucune correction automatique n\'est faite.',
              ),
            ),
          ),
        const _CycleCard(),
        Card(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: ListTile(
            key: const Key('unassigned-total'),
            leading: const Icon(Icons.inbox_outlined),
            title: const Text('Non affecté'),
            subtitle: Text(
              unassigned.minor == BigInt.zero
                  ? 'Tout l\'argent est réparti dans les enveloppes.'
                  : 'Argent présent dans les portefeuilles mais pas encore '
                        'réparti : utilisez « Réaffecter ».',
            ),
            trailing: AmountText(
              unassigned.minor,
              style: theme.textTheme.titleMedium,
            ),
          ),
        ),
        for (final b in deficits)
          Card(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            color: theme.colorScheme.errorContainer,
            child: ListTile(
              leading: const Icon(Icons.warning_amber_rounded),
              title: Text('« ${b.envelope.label} » est en déficit'),
              subtitle: const Text(
                'Les dépenses dépassent l\'argent affecté. Touchez pour voir '
                'une proposition ; rien n\'est compensé automatiquement.',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/envelopes/rebalance'),
            ),
          ),
        ListTile(
          title: Text('Savings (total)', style: theme.textTheme.labelLarge),
          subtitle: const Text('Position propre et sous-enveloppes'),
          trailing: AmountText(o.savingsTotal.minor),
        ),
        const Divider(height: 1),
        for (final b in o.envelopes)
          if (!b.envelope.archived || b.total.minor != BigInt.zero)
            _EnvelopeTile(b),
        if (o.envelopes.any((b) => b.envelope.archived))
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Les sous-enveloppes archivées et vides sont masquées ; '
              'ouvrez Savings pour les réactiver.',
            ),
          ),
      ],
    );
  }
}

class _EnvelopeTile extends StatelessWidget {
  const _EnvelopeTile(this.b);

  final EnvelopeBalance b;

  @override
  Widget build(BuildContext context) {
    final e = b.envelope;
    return ListTile(
      key: Key('envelope-${e.code.code}-${e.label}'),
      contentPadding: EdgeInsets.only(left: e.isMain ? 16 : 40, right: 16),
      leading: Icon(_icon(e.code)),
      title: Text(e.archived ? '${e.label} (archivée)' : e.label),
      trailing: AmountText(b.total.minor),
      onTap: () => context.push('/envelopes/${e.id}'),
    );
  }
}

IconData _icon(EnvelopeCode code) => switch (code) {
  EnvelopeCode.savings => Icons.savings_outlined,
  EnvelopeCode.personalUsage => Icons.person_outline,
  EnvelopeCode.personalHelp => Icons.volunteer_activism_outlined,
  EnvelopeCode.help => Icons.handshake_outlined,
  EnvelopeCode.tithe => Icons.church_outlined,
  EnvelopeCode.savingsSub => Icons.subdirectory_arrow_right,
};

/// Cycle en cours et clôture à faire (V0.2 lot 2).
class _CycleCard extends ConsumerWidget {
  const _CycleCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final report = ref.watch(cycleReportProvider(null)).value;
    final closable = ref.watch(closureProposalProvider).value;
    if (report == null) return const SizedBox.shrink();
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      color: closable != null
          ? Theme.of(context).colorScheme.secondaryContainer
          : null,
      child: ListTile(
        key: const Key('open-cycle'),
        leading: const Icon(Icons.date_range),
        title: Text('Cycle ${formatCycle(report.cycle)}'),
        subtitle: Text(
          closable != null
              ? 'Le cycle ${formatCycle(closable.cycle)} est à clôturer.'
              : report.titheReminder && ref.watch(spiritualDimensionProvider)
              ? 'Dîme à verser pendant ce cycle.'
              : 'Bilan, clôtures et reports.',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/cycle'),
      ),
    );
  }
}
