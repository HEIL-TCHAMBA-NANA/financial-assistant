import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/features/purchases/application/purchase_service.dart';
import 'package:financial_assistant/features/purchases/domain/purchase.dart';
import 'package:financial_assistant/features/purchases/presentation/purchase_providers.dart';

/// Achats envisagés (ADR-098) : des idées, jamais des dépenses.
class PurchasesScreen extends ConsumerWidget {
  const PurchasesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(
      title: const Text('Achats envisagés'),
      actions: [
        IconButton(
          key: const Key('open-delays'),
          tooltip: 'Délais de réflexion',
          icon: const Icon(Icons.timer_outlined),
          onPressed: () => context.push('/purchases/delays'),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      key: const Key('add-purchase'),
      onPressed: () => context.push('/purchases/new'),
      icon: const Icon(Icons.add),
      label: const Text('Ajouter'),
    ),
    body: ref
        .watch(purchaseReportProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text(purchaseErrorMessage(e))),
          data: (r) => _list(context, r),
        ),
  );

  Widget _list(BuildContext context, PurchaseReport r) => ListView(
    padding: const EdgeInsets.only(bottom: 96),
    children: [
      const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'Notez un achat avant de le faire. Rien n\'est dépensé ni réservé.',
        ),
      ),
      if (r.open.isEmpty)
        const ListTile(title: Text('Aucun achat à décider.'))
      else
        ListTile(
          title: const Text('Total à décider'),
          subtitle: Text(
            formatXaf(r.openTotal),
            key: const Key('purchases-total'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
      for (final p in r.open) _openTile(context, r, p),
      if (r.decided.isNotEmpty)
        ExpansionTile(
          key: const Key('decided-purchases'),
          title: Text('Décisions prises (${r.decided.length})'),
          children: [
            for (final p in r.decided)
              ListTile(
                key: Key('purchase-${p.details.label}'),
                title: Text(p.details.label),
                subtitle: Text(
                  '${formatXaf(BigInt.from(p.details.amountMinor))} · '
                  '${p.status == PurchaseStatus.confirmed ? 'achat décidé' : 'abandonné'} '
                  'le ${formatDateTime(p.current.at)}',
                ),
                onTap: () => context.push('/purchases/${p.id}'),
              ),
          ],
        ),
    ],
  );

  Widget _openTile(BuildContext context, PurchaseReport r, Purchase p) {
    final e = r.evaluations[p.id];
    final d = p.details;
    return ListTile(
      key: Key('purchase-${d.label}'),
      leading: Icon(
        d.urgent
            ? Icons.priority_high
            : r.ready(p)
            ? Icons.notifications_active_outlined
            : Icons.shopping_bag_outlined,
      ),
      title: Text(d.label),
      subtitle: Text(
        [
          '${formatXaf(BigInt.from(d.amountMinor))} · priorité '
              '${purchasePriorityText(d.priority)}',
          if (p.status == PurchaseStatus.postponed)
            'Reporté au ${purchaseDay(p.current.remindOn!)}'
          else if (e != null)
            adviceText(e),
        ].join('\n'),
      ),
      onTap: () => context.push('/purchases/${p.id}'),
    );
  }
}
