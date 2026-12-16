import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/data_revision.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/planning/domain/recurrence.dart';
import 'package:financial_assistant/features/planning/presentation/messages.dart';
import 'package:financial_assistant/features/planning/presentation/planning_providers.dart';

/// Une récurrence et ses échéances.
class RecurrenceDetailScreen extends ConsumerStatefulWidget {
  const RecurrenceDetailScreen({required this.recurrenceId, super.key});

  final String recurrenceId;

  @override
  ConsumerState<RecurrenceDetailScreen> createState() => _DetailState();
}

class _DetailState extends ConsumerState<RecurrenceDetailScreen> {
  bool _busy = false;

  static String _key() => 'ui-${const SecureUuidGenerator().newId()}';

  Future<void> _run(Future<void> Function(String owner) action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action(await ref.read(ownerProvider.future));
      ref.read(dataRevisionProvider.notifier).bump();
    } on Exception catch (e) {
      if (mounted) showMessage(context, planningErrorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _stop() async {
    final ok = await confirmDialog(
      context,
      title: 'Arrêter cette récurrence ?',
      message:
          'Il n\'y aura plus de nouvelle échéance. Celles en retard restent '
          'à confirmer ou à ignorer. Vos opérations ne changent pas. Une '
          'récurrence arrêtée ne peut pas reprendre.',
      confirmLabel: 'Arrêter',
    );
    if (!ok || !mounted) return;
    await _run(
      (owner) => ref
          .read(recurrenceServiceProvider)
          .stop(
            ownerId: owner,
            idempotencyKey: _key(),
            recurrenceId: widget.recurrenceId,
          ),
    );
  }

  Future<void> _reopen(Occurrence o) => _run(
    (owner) => ref
        .read(recurrenceServiceProvider)
        .reopen(
          ownerId: owner,
          idempotencyKey: _key(),
          recurrenceId: widget.recurrenceId,
          dueOn: o.dueOn,
        ),
  );

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(recurrencesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Récurrence')),
      body: view.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(planningErrorMessage(e))),
        data: (v) {
          final r = v.recurrences
              .where((r) => r.id == widget.recurrenceId)
              .firstOrNull;
          if (r == null) {
            return const Center(child: Text('Récurrence introuvable.'));
          }
          return _body(v, r);
        },
      ),
    );
  }

  Widget _body(RecurrencesView v, Recurrence r) {
    final mine = [
      for (final o in v.occurrences)
        if (o.recurrence.id == r.id) o,
    ];
    final pending = [
      ...mine.where((o) => o.status == OccurrenceStatus.late),
      ...mine.where((o) => o.status == OccurrenceStatus.upcoming).take(3),
    ];
    final settled = mine.reversed.where((o) => !o.pending).take(24).toList();
    final ended = r.endedOn(v.today);
    final theme = Theme.of(context).textTheme;
    Widget title(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(text, style: theme.titleMedium),
    );
    final end = r.rule.endsOn;
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        ListTile(
          title: Text(r.label, style: theme.titleLarge),
          subtitle: Text(
            [
              '${r.kind == RecurrenceKind.income ? 'Revenu' : 'Dépense'} de '
                  '${formatXaf(BigInt.from(r.amountMinor))}',
              rhythmText(r.rule),
              if (ended)
                'Terminée'
              else if (end != null)
                'Jusqu\'au ${shortDay(end)}',
            ].join('\n'),
          ),
        ),
        if (!ended)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              children: [
                OutlinedButton(
                  key: const Key('rec-edit'),
                  onPressed: _busy
                      ? null
                      : () => context.push('/recurrences/${r.id}/edit'),
                  child: const Text('Modifier'),
                ),
                OutlinedButton(
                  key: const Key('rec-stop'),
                  onPressed: _busy ? null : _stop,
                  child: const Text('Arrêter'),
                ),
              ],
            ),
          ),
        title('À traiter'),
        if (pending.isEmpty)
          const ListTile(dense: true, title: Text('Aucune échéance.')),
        for (final o in pending)
          ListTile(
            key: Key('due-${o.dueOn}'),
            leading: Icon(
              o.status == OccurrenceStatus.late
                  ? Icons.warning_amber_outlined
                  : Icons.schedule,
            ),
            title: Text(shortDay(o.dueOn)),
            subtitle: Text(
              '${o.status == OccurrenceStatus.late ? 'En retard' : 'À venir'}'
              ' · ${formatXaf(BigInt.from(o.expectedMinor))}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/recurrences/${r.id}/due/${o.dueOn}'),
          ),
        if (settled.isNotEmpty) title('Déjà traitées'),
        for (final o in settled)
          ListTile(
            key: Key('settled-${o.dueOn}'),
            leading: Icon(
              o.operation == null ? Icons.block : Icons.check_circle_outline,
            ),
            title: Text(shortDay(o.dueOn)),
            subtitle: Text(switch (o.operation) {
              final op? =>
                'Réel : ${formatXaf(BigInt.from(op.amountMinor))} le '
                    '${shortDay(op.date)}\n'
                    'Prévu : ${formatXaf(BigInt.from(o.expectedMinor))}',
              null => 'Ignorée',
            }),
            trailing: IconButton(
              tooltip: 'Remettre à traiter',
              icon: const Icon(Icons.undo),
              onPressed: _busy ? null : () => _reopen(o),
            ),
            onTap: switch (o.operation) {
              final op? => () => context.push(
                '/operations/${op.transactionId}',
              ),
              null => null,
            },
          ),
      ],
    );
  }
}
