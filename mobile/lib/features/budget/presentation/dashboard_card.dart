import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/budget/presentation/budget_providers.dart';
import 'package:financial_assistant/features/budget/presentation/cycle_screen.dart';
import 'package:financial_assistant/features/budget/presentation/plan_screen.dart';
import 'package:financial_assistant/features/budget/domain/income.dart';

/// Tableau de bord minimal (US-082, RM-022, décision D-5) : trésorerie
/// comptable et disponible courant distingués, argent protégé, réservé et
/// non affecté, cycle. Soldes par portefeuille : liste ci-dessous ; par
/// enveloppe : écran Enveloppes. Tout est lu dans les registres
/// (AC-082-01) ; aucune valeur n'est stockée.
class DashboardCard extends ConsumerWidget {
  const DashboardCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = ref.watch(budgetOverviewProvider).value;
    // Le disponible d'abord ; les lectures plus longues ensuite.
    if (o == null) return const SizedBox.shrink();
    final cycle = ref.watch(cycleReportProvider(null)).value;
    final closable = ref.watch(closureProposalProvider).value;
    final plan = ref.watch(planReportProvider(false)).value;
    final late =
        ref
            .watch(incomeReportProvider)
            .value
            ?.withStatus(ExpectedStatus.late)
            .length ??
        0;
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            key: const Key('dashboard-available'),
            title: Text(
              'Disponible courant',
              style: theme.textTheme.labelLarge,
            ),
            subtitle: Text(
              'Protégé (Savings) ${formatXaf(o.savingsTotal.minor)} · '
              'réservé (dîme) ${formatXaf(o.tithe.minor)} · '
              'non affecté ${formatXaf(o.unassignedTotal.minor)} · '
              'trésorerie comptable ${formatXaf(o.treasury.minor)}',
              key: const Key('dashboard-split'),
              style: small,
            ),
            trailing: AmountText(
              o.available.minor,
              style: theme.textTheme.titleLarge,
            ),
            onTap: () => context.push('/envelopes'),
          ),
          if (o.inconsistentWallets.isNotEmpty)
            ListTile(
              tileColor: theme.colorScheme.errorContainer,
              leading: const Icon(Icons.report_outlined),
              title: const Text('Écart entre enveloppes et soldes'),
            ),
          if (cycle != null)
            ListTile(
              key: const Key('dashboard-cycle'),
              dense: true,
              leading: const Icon(Icons.date_range),
              title: Text(
                closable == null
                    ? 'Cycle ${formatCycle(cycle.cycle)}'
                    : 'Cycle ${formatCycle(closable.cycle)} à clôturer',
              ),
              onTap: () => context.push('/cycle'),
            ),
          if (plan != null)
            ListTile(
              key: const Key('dashboard-plan'),
              dense: true,
              leading: Icon(
                plan.alerts.isEmpty
                    ? Icons.fact_check_outlined
                    : Icons.warning_amber_outlined,
              ),
              title: Text(switch (plan.alerts) {
                [] =>
                  plan.plan == null
                      ? 'Préparer le budget du cycle'
                      : 'Budget du cycle : aucun plafond approché',
                [final p] => alertText(plan, p),
                final l => '${l.length} plafonds approchés ou atteints',
              }),
              onTap: () => context.push('/cycle/plan'),
            ),
          if (late > 0)
            ListTile(
              key: const Key('dashboard-late-income'),
              dense: true,
              leading: const Icon(Icons.warning_amber_outlined),
              title: Text(
                late == 1
                    ? '1 revenu attendu est en retard'
                    : '$late revenus attendus sont en retard',
              ),
              onTap: () => context.push('/cycle/income'),
            ),
        ],
      ),
    );
  }
}
