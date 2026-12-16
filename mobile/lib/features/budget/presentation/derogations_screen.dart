import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/data_revision.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/features/budget/application/cycle_repository.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/presentation/budget_providers.dart';
import 'package:financial_assistant/features/budget/presentation/cycle_screen.dart'
    show formatCycle, formatDay;

final _derogationsByCycleProvider =
    FutureProvider.autoDispose<List<(Cycle, List<DerogationRecord>)>>((
      ref,
    ) async {
      ref.watch(dataRevisionProvider);
      final owner = await ref.watch(ownerProvider.future);
      final service = ref.watch(cycleServiceProvider);
      final calendar = await service.calendar(owner);
      final groups = <Cycle, List<DerogationRecord>>{};
      for (final d in await service.derogations(owner)) {
        (groups[calendar.cycleOf(d.date)] ??= []).add(d);
      }
      return [for (final e in groups.entries) (e.key, e.value)]
        ..sort((a, b) => b.$1.start.compareTo(a.$1.start));
    });

enum _Filter { all, essential, other }

/// Toutes les sorties justifiées de Savings, avec leur motif (US-099).
class DerogationsScreen extends ConsumerStatefulWidget {
  const DerogationsScreen({super.key});

  @override
  ConsumerState<DerogationsScreen> createState() => _DerogationsScreenState();
}

class _DerogationsScreenState extends ConsumerState<DerogationsScreen> {
  var _filter = _Filter.all;

  bool _shown(DerogationRecord d) => switch (_filter) {
    _Filter.all => true,
    _Filter.essential => d.essential,
    _Filter.other => !d.essential,
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Dérogations Savings')),
    body: ref
        .watch(_derogationsByCycleProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) =>
              const Center(child: Text('Une erreur est survenue.')),
          data: _list,
        ),
  );

  Widget _list(List<(Cycle, List<DerogationRecord>)> groups) {
    final shown = [
      for (final (c, l) in groups)
        if (l.where(_shown).toList() case final List<DerogationRecord> k
            when k.isNotEmpty)
          (c, k),
    ];
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'L\'argent protégé que vous avez utilisé, avec vos motifs. Une '
            'opération annulée reste visible mais ne compte pas.',
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            children: [
              for (final (f, label) in const [
                (_Filter.all, 'Toutes'),
                (_Filter.essential, 'Essentielles'),
                (_Filter.other, 'Autres'),
              ])
                ChoiceChip(
                  key: Key('derogations-${f.name}'),
                  label: Text(label),
                  selected: _filter == f,
                  onSelected: (_) => setState(() => _filter = f),
                ),
            ],
          ),
        ),
        if (shown.isEmpty)
          const ListTile(
            key: Key('no-derogation'),
            title: Text('Aucune dérogation.'),
          ),
        for (final (c, l) in shown) ...[
          ListTile(
            title: Text(
              'Cycle ${formatCycle(c)}',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            subtitle: Text(
              'Total : ${formatXaf(l.where((d) => !d.cancelled).fold(BigInt.zero, (t, d) => t + BigInt.from(d.amountMinor)))}',
            ),
          ),
          for (final d in l)
            ListTile(
              dense: true,
              title: Text(d.reason),
              subtitle: Text(
                [
                  formatXaf(BigInt.from(d.amountMinor)),
                  formatDay(d.date),
                  if (d.essential) 'essentielle',
                  if (d.cancelled) 'opération annulée',
                ].join(' · '),
              ),
            ),
        ],
      ],
    );
  }
}
