import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/core/ui/preferences.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/budget/application/cycle_repository.dart';
import 'package:financial_assistant/features/budget/application/cycle_service.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/cycle_ledger.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/budget/presentation/budget_providers.dart';
import 'package:financial_assistant/features/budget/presentation/messages.dart';

const _months = [
  'janv.',
  'févr.',
  'mars',
  'avr.',
  'mai',
  'juin',
  'juil.',
  'août',
  'sept.',
  'oct.',
  'nov.',
  'déc.',
];

String formatDay(CivilDay d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

String formatCycle(Cycle c) =>
    'du ${formatDay(c.start)} au ${formatDay(c.end)}';

/// Libellé d'une enveloppe (ou « Non affecté »).
String envelopeName(List<Envelope> all, String? id) {
  if (id == null) return 'Non affecté';
  final e = all.where((e) => e.id == id).firstOrNull;
  if (e == null) return 'Enveloppe';
  return e.isMain ? e.label : 'Savings › ${e.label}';
}

/// Cycle financier (US-052, US-054, US-058) : bilan par enveloppe,
/// opérations tardives, rappel de dîme, clôture, bilans figés et révisés.
class CycleScreen extends ConsumerWidget {
  const CycleScreen({super.key, this.cycle});

  /// Cycle affiché ; `null` : cycle en cours.
  final Cycle? cycle;

  Future<void> _changeStartDay(BuildContext context, WidgetRef ref) async {
    final text = await showDialog<String>(
      context: context,
      builder: (_) => const TextPromptDialog(
        title: 'Jour de début du cycle',
        label: 'Jour (1 à 28)',
        helper: 'Appliqué à partir du prochain cycle, jamais au passé.',
        number: true,
      ),
    );
    if (text == null || !context.mounted) return;
    final day = int.tryParse(text.trim());
    try {
      final owner = await ref.read(ownerProvider.future);
      final from = await ref
          .read(cycleServiceProvider)
          .changeStartDay(
            ownerId: owner,
            idempotencyKey: 'ui-${const SecureUuidGenerator().newId()}',
            startDay: day ?? 0,
          );
      refreshBudget(ref);
      if (context.mounted) {
        showMessage(
          context,
          'Nouveau jour de début à partir du ${formatDay(from)}.',
        );
      }
    } on Exception catch (e) {
      if (context.mounted) showMessage(context, budgetErrorMessage(e));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final report = ref.watch(cycleReportProvider(cycle));
    final proposal = cycle == null
        ? ref.watch(closureProposalProvider).value
        : null;
    return Scaffold(
      appBar: AppBar(
        title: Text(cycle == null ? 'Cycle en cours' : 'Cycle'),
        actions: [
          if (cycle == null)
            IconButton(
              key: const Key('open-plan'),
              tooltip: 'Budget du cycle',
              icon: const Icon(Icons.fact_check_outlined),
              onPressed: () => context.push('/cycle/plan'),
            ),
          if (cycle == null)
            IconButton(
              key: const Key('cycle-start-day'),
              tooltip: 'Jour de début',
              icon: const Icon(Icons.event_repeat),
              onPressed: () => _changeStartDay(context, ref),
            ),
        ],
      ),
      body: report.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(budgetErrorMessage(e))),
        data: (r) => _ReportView(r, proposal: proposal),
      ),
    );
  }
}

class _ReportView extends ConsumerWidget {
  const _ReportView(this.r, {this.proposal});

  final CycleReport r;
  final ClosureProposal? proposal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final closure = r.closure;
    final derogations = [
      for (final d
          in ref.watch(derogationsProvider).value ?? const <DerogationRecord>[])
        if (r.cycle.contains(d.date)) d,
    ];
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        ListTile(
          title: Text(
            'Cycle ${formatCycle(r.cycle)}',
            key: const Key('cycle-title'),
            style: theme.textTheme.titleMedium,
          ),
          subtitle: Text(
            closure != null
                ? 'Clôturé le ${formatDateTime(closure.closedAt)}. Bilan figé '
                      'ci-dessous.'
                : r.isCurrent
                ? 'Cycle en cours.'
                : 'Cycle non clôturé.',
          ),
        ),
        if (r.isCurrent) ...[
          ListTile(
            key: const Key('open-income'),
            leading: const Icon(Icons.trending_up),
            title: const Text('Revenus et prévisions'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/cycle/income'),
          ),
          ListTile(
            key: const Key('open-statistics'),
            leading: const Icon(Icons.bar_chart),
            title: const Text('Statistiques'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/cycle/statistics'),
          ),
          ListTile(
            key: const Key('open-autonomy'),
            leading: const Icon(Icons.hourglass_bottom),
            title: const Text('Autonomie et patrimoine'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/cycle/autonomy'),
          ),
        ],
        if (proposal != null)
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            color: theme.colorScheme.secondaryContainer,
            child: ListTile(
              key: const Key('cycle-closable'),
              leading: const Icon(Icons.task_alt),
              title: Text(
                'Le cycle ${formatCycle(proposal!.cycle)} est terminé',
              ),
              subtitle: const Text(
                'Clôturez-le pour figer son bilan et décider du report des '
                'restes vers Savings.',
              ),
              trailing: FilledButton(
                key: const Key('open-close-cycle'),
                onPressed: () => context.push('/cycle/close'),
                child: const Text('Clôturer'),
              ),
            ),
          ),
        if (r.titheReminder && ref.watch(spiritualDimensionProvider))
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: const ListTile(
              key: Key('tithe-reminder'),
              leading: Icon(Icons.notifications_active_outlined),
              title: Text('Dîme à verser'),
              subtitle: Text(
                'La dîme réservée n\'a pas encore été versée pendant ce cycle '
                '(rappel, sans aucun blocage).',
              ),
            ),
          ),
        if (r.late.isNotEmpty)
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: ListTile(
              key: const Key('late-entries'),
              leading: const Icon(Icons.history),
              title: Text(
                '${{for (final f in r.late) f.movementId}.length} opération(s) '
                'tardive(s)',
              ),
              subtitle: Text(
                'Datées d\'un cycle déjà clôturé, elles comptent dans ce cycle. '
                'Le bilan clôturé n\'est pas modifié ; un bilan révisé '
                'l\'accompagne. Dates : '
                '${{for (final f in r.late) formatDay(f.date)}.join(', ')}.',
              ),
            ),
          ),
        const Divider(),
        _SummaryTable(
          title: closure != null ? 'Bilan figé' : 'Bilan',
          envelopes: r.envelopes,
          rows: closure != null
              ? {for (final l in closure.lines) l.envelopeId: l}
              : r.rows,
          showClosure: closure != null,
        ),
        if (r.revised != null) ...[
          const Divider(),
          _SummaryTable(
            title:
                'Bilan révisé (par date réelle, opérations tardives '
                'comprises)',
            envelopes: r.envelopes,
            rows: r.revised!,
            showClosure: false,
          ),
        ],
        if (derogations.isNotEmpty) ...[
          const Divider(),
          ListTile(
            title: Text(
              'Dérogations Savings',
              style: theme.textTheme.labelLarge,
            ),
          ),
          for (final d in derogations)
            ListTile(
              dense: true,
              title: Text(d.reason),
              subtitle: Text(
                d.cancelled
                    ? '${formatDay(d.date)}, opération annulée'
                    : formatDay(d.date),
              ),
              trailing: AmountText(BigInt.from(d.amountMinor)),
            ),
          ListTile(
            key: const Key('all-derogations'),
            title: const Text('Voir toutes les dérogations'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/cycle/derogations'),
          ),
        ],
        const Divider(),
        _ClosureHistory(current: r.cycle),
      ],
    );
  }
}

class _SummaryTable extends StatelessWidget {
  const _SummaryTable({
    required this.title,
    required this.envelopes,
    required this.rows,
    required this.showClosure,
  });

  final String title;
  final List<Envelope> envelopes;
  final Map<String?, ClosureLine> rows;
  final bool showClosure;

  @override
  Widget build(BuildContext context) {
    final order = [
      for (final e in envelopes)
        if (rows.containsKey(e.id)) e.id,
      if (rows.containsKey(null)) null,
    ];
    final small = Theme.of(context).textTheme.bodySmall;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          title: Text(title, style: Theme.of(context).textTheme.labelLarge),
        ),
        if (order.isEmpty)
          const ListTile(title: Text('Aucun mouvement dans ce cycle.')),
        for (final id in order)
          ListTile(
            key: Key('cycle-row-${envelopeName(envelopes, id)}'),
            title: Text(envelopeName(envelopes, id)),
            subtitle: Text(
              'Début ${formatXaf(rows[id]!.opening)} · '
              'entrées ${formatXaf(rows[id]!.inflows)} · '
              'sorties ${formatXaf(rows[id]!.outflows)}'
              '${showClosure && rows[id]!.toSavings > BigInt.zero ? ' · vers Savings ${formatXaf(rows[id]!.toSavings)}' : ''}'
              '${showClosure && rows[id]!.retained > BigInt.zero ? ' · conservé ${formatXaf(rows[id]!.retained)}' : ''}'
              '${rows[id]!.overrunCause == null ? '' : ' · dépassement : ${rows[id]!.overrunCause == OverrunCause.urgency ? 'urgence' : 'budget insuffisant'}'}',
              style: small,
            ),
            trailing: AmountText(rows[id]!.closing),
          ),
      ],
    );
  }
}

class _ClosureHistory extends ConsumerWidget {
  const _ClosureHistory({required this.current});

  final Cycle current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(closuresProvider).value ?? const <ClosureRecord>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          title: Text(
            'Cycles clôturés',
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ),
        if (list.isEmpty)
          const ListTile(title: Text('Aucune clôture pour l\'instant.')),
        for (final k in list)
          ListTile(
            key: Key('closure-${k.cycle.start}'),
            title: Text(formatCycle(k.cycle)),
            subtitle: Text('Clôturé le ${formatDateTime(k.closedAt)}'),
            trailing: const Icon(Icons.chevron_right),
            enabled: k.cycle != current,
            onTap: () => context.push('/cycle/${k.cycle.start}'),
          ),
      ],
    );
  }
}

/// Cycle clôturé désigné par son jour de début (route `/cycle/:start`).
class ClosedCycleScreen extends ConsumerWidget {
  const ClosedCycleScreen({required this.start, super.key});

  final String start;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(closuresProvider);
    return list.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(budgetErrorMessage(e))),
      ),
      data: (closures) {
        final k = closures
            .where((c) => '${c.cycle.start}' == start)
            .firstOrNull;
        if (k == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Cycle introuvable.')),
          );
        }
        return CycleScreen(cycle: k.cycle);
      },
    );
  }
}
