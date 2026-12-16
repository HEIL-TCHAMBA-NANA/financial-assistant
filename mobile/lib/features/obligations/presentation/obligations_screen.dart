import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/obligations/domain/obligation.dart';
import 'package:financial_assistant/features/obligations/presentation/messages.dart';
import 'package:financial_assistant/features/obligations/presentation/obligation_providers.dart';

String statusText(Obligation o, CivilDay today) => switch (o.status) {
  ObligationStatus.settled => 'Réglé',
  ObligationStatus.writtenOff => 'Passé en perte',
  ObligationStatus.cancelled => 'Annulé',
  ObligationStatus.open => switch (o.dueState(today)) {
    DueState.none => 'Sans échéance',
    DueState.later => 'Échéance le ${shortDay(o.dueOn!)}',
    DueState.soon => 'Échéance proche : ${shortDay(o.dueOn!)}',
    DueState.late => 'Échéance dépassée : ${shortDay(o.dueOn!)}',
  },
};

/// Dettes et créances (US-069 à US-074, ADR-093).
class ObligationsScreen extends ConsumerWidget {
  const ObligationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final report = ref.watch(obligationReportProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Dettes et prêts')),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add-obligation'),
        onPressed: () => context.push('/obligations/new'),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
      body: report.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(obligationErrorMessage(e))),
        data: (r) {
          final closed = r.items.where((o) => !o.isOpen).toList();
          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              ..._section(context, r, ObligationKind.debt, 'Je dois'),
              ..._section(context, r, ObligationKind.receivable, 'On me doit'),
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Ces montants ne sont pas comptés dans votre argent réel. '
                  'Un emprunt ou un remboursement reçu n\'est pas un revenu.',
                ),
              ),
              if (closed.isNotEmpty)
                ExpansionTile(
                  key: const Key('closed-obligations'),
                  title: Text('Terminés (${closed.length})'),
                  children: [for (final o in closed) _tile(context, r, o)],
                ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _section(
    BuildContext context,
    ObligationReport r,
    ObligationKind kind,
    String title,
  ) {
    final items = r.open(kind).toList()
      // Échéance la plus proche d'abord, sans échéance à la fin.
      ..sort((a, b) {
        final (x, y) = (a.dueOn, b.dueOn);
        if (x == null || y == null) {
          return (x == null ? 1 : 0) - (y == null ? 1 : 0);
        }
        return x.compareTo(y);
      });
    return [
      ListTile(
        title: Text(title, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(
          formatXaf(r.total(kind)),
          key: Key('total-${kind.code}'),
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      if (items.isEmpty) const ListTile(dense: true, title: Text('Rien.')),
      for (final o in items) _tile(context, r, o),
    ];
  }

  Widget _tile(BuildContext context, ObligationReport r, Obligation o) =>
      ListTile(
        key: Key('obligation-${o.id}'),
        leading: Icon(
          o.dueState(r.today) == DueState.late
              ? Icons.warning_amber_outlined
              : o.kind == ObligationKind.debt
              ? Icons.call_received
              : Icons.call_made,
        ),
        title: Text(o.counterparty.label),
        subtitle: Text(
          '${o.isOpen ? 'Reste ${formatMoney(o.remaining)} sur ' : ''}'
          '${formatMoney(o.initial)}\n${statusText(o, r.today)}',
        ),
        onTap: () => context.push('/obligations/${o.id}'),
      );
}
