import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/data_revision.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/purchases/application/purchase_service.dart';
import 'package:financial_assistant/features/purchases/domain/purchase.dart';
import 'package:financial_assistant/features/purchases/presentation/purchase_providers.dart';

/// Évaluation d'un achat envisagé et décision (US-091 à US-095).
class PurchaseDetailScreen extends ConsumerStatefulWidget {
  const PurchaseDetailScreen({required this.purchaseId, super.key});

  final String purchaseId;

  @override
  ConsumerState<PurchaseDetailScreen> createState() => _DetailState();
}

class _DetailState extends ConsumerState<PurchaseDetailScreen> {
  bool _busy = false;

  Future<bool> _run(
    Future<void> Function(PurchaseService s, String owner, String key) action,
    String done,
  ) async {
    setState(() => _busy = true);
    try {
      final owner = await ref.read(ownerProvider.future);
      await action(
        ref.read(purchaseServiceProvider),
        owner,
        'ui-${const SecureUuidGenerator().newId()}',
      );
      ref.read(dataRevisionProvider.notifier).bump();
      if (mounted) showMessage(context, done);
      return true;
    } on Exception catch (e) {
      if (mounted) showMessage(context, purchaseErrorMessage(e));
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _buy(Purchase p, PurchaseEvaluation? e) async {
    final ok = await confirmDialog(
      context,
      title: 'Acheter maintenant ?',
      message:
          '${e != null && e.waiting ? 'Le délai de réflexion n\'est pas terminé. ' : ''}'
          'Votre décision est enregistrée, mais pas la dépense : le '
          'formulaire s\'ouvre ensuite pour la noter.',
      confirmLabel: 'Acheter',
    );
    if (!ok || !mounted) return;
    final saved = await _run(
      (s, owner, key) => s.decide(
        ownerId: owner,
        idempotencyKey: key,
        purchaseId: p.id,
        buy: true,
      ),
      'Décision enregistrée. Notez maintenant la dépense.',
    );
    if (saved && mounted) await _recordExpense(p);
  }

  Future<void> _recordExpense(Purchase p) async {
    final d = p.details;
    await context.push(
      Uri(
        path: '/operations/new',
        queryParameters: {
          'amount': '${d.amountMinor}',
          'envelope': d.envelopeId,
          if (d.categoryId != null) 'category': d.categoryId,
          'note': d.label,
        },
      ).toString(),
    );
  }

  Future<void> _abandon(Purchase p) async {
    final ok = await confirmDialog(
      context,
      title: 'Abandonner cet achat ?',
      message: 'Il reste dans vos décisions prises et ne se rouvre pas.',
      confirmLabel: 'Abandonner',
    );
    if (!ok) return;
    await _run(
      (s, owner, key) => s.decide(
        ownerId: owner,
        idempotencyKey: key,
        purchaseId: p.id,
        buy: false,
      ),
      'Achat abandonné.',
    );
  }

  Future<void> _postpone(Purchase p, CivilDay today) async {
    DateTime date(CivilDay d) => DateTime(d.year, d.month, d.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: date(today.addDays(7)),
      firstDate: date(today.addDays(1)),
      lastDate: date(today.addDays(365)),
      helpText: 'Reporter au',
    );
    if (picked == null) return;
    await _run(
      (s, owner, key) => s.postpone(
        ownerId: owner,
        idempotencyKey: key,
        purchaseId: p.id,
        until: CivilDay(picked.year, picked.month, picked.day),
      ),
      'Achat reporté.',
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Achat envisagé')),
    body: ref
        .watch(purchaseReportProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text(purchaseErrorMessage(e))),
          data: (r) {
            final p = r.purchase(widget.purchaseId);
            return p == null
                ? const Center(child: Text('Achat introuvable.'))
                : _body(r, p);
          },
        ),
  );

  static String _state(PurchaseVersion v) => switch (v.status) {
    PurchaseStatus.open => 'à décider',
    PurchaseStatus.postponed => 'reporté au ${purchaseDay(v.remindOn!)}',
    PurchaseStatus.confirmed => 'achat décidé',
    PurchaseStatus.abandoned => 'abandonné',
  };

  Widget _body(PurchaseReport r, Purchase p) {
    final theme = Theme.of(context).textTheme;
    final d = p.details;
    final e = r.evaluations[p.id];
    final category = r.context.categories
        .where((c) => c.id == d.categoryId)
        .firstOrNull;
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        ListTile(
          title: Text(d.label, style: theme.titleLarge),
          subtitle: Text(
            [
              formatXaf(BigInt.from(d.amountMinor)),
              'État : ${_state(p.current)}',
              'Priorité ${purchasePriorityText(d.priority)}',
              if (d.urgent) 'Urgence',
              if (category != null)
                '${category.label}${category.essential ? ' (essentiel)' : ''}',
            ].join('\n'),
            key: const Key('purchase-summary'),
          ),
        ),
        if (e != null) ..._evaluation(e),
        if (p.isOpen && e == null)
          const ListTile(
            title: Text(
              'L\'enveloppe choisie n\'est plus active. Modifiez l\'achat '
              'pour en choisir une autre.',
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            children: p.isOpen
                ? [
                    FilledButton(
                      key: const Key('purchase-buy'),
                      onPressed: _busy ? null : () => _buy(p, e),
                      child: const Text('Acheter'),
                    ),
                    OutlinedButton(
                      key: const Key('purchase-postpone'),
                      onPressed: _busy ? null : () => _postpone(p, r.today),
                      child: const Text('Reporter'),
                    ),
                    OutlinedButton(
                      key: const Key('purchase-abandon'),
                      onPressed: _busy ? null : () => _abandon(p),
                      child: const Text('Abandonner'),
                    ),
                    OutlinedButton(
                      key: const Key('purchase-edit'),
                      onPressed: _busy
                          ? null
                          : () => context.push('/purchases/${p.id}/edit'),
                      child: const Text('Modifier'),
                    ),
                  ]
                : [
                    if (p.status == PurchaseStatus.confirmed)
                      OutlinedButton(
                        key: const Key('purchase-expense'),
                        onPressed: () => _recordExpense(p),
                        child: const Text('Noter la dépense'),
                      ),
                  ],
          ),
        ),
        ExpansionTile(
          key: const Key('purchase-history'),
          title: Text('Historique (${p.versions.length})'),
          children: [
            for (final v in p.versions.reversed)
              ListTile(
                dense: true,
                title: Text('${formatDateTime(v.at)} · ${_state(v)}'),
                subtitle: Text(
                  '${v.details.label} · '
                  '${formatXaf(BigInt.from(v.details.amountMinor))}',
                ),
              ),
          ],
        ),
      ],
    );
  }

  List<Widget> _evaluation(PurchaseEvaluation e) => [
    Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Icon(switch (e.advice) {
          PurchaseAdvice.covered => Icons.check_circle_outline,
          PurchaseAdvice.wait => Icons.timer_outlined,
          _ => Icons.warning_amber_outlined,
        }),
        title: Text(adviceText(e), key: const Key('purchase-advice')),
        subtitle: const Text('Règle fixe. C\'est vous qui décidez.'),
      ),
    ),
    ListTile(
      dense: true,
      title: const Text('Part de l\'enveloppe utilisée'),
      subtitle: Text(
        e.capacityPercent == null
            ? 'Indéterminée : « ${e.envelope.label} » contient '
                  '${formatXaf(e.envelope.balance)}'
            : '${capacityText(e)} de « ${e.envelope.label} », qui contient '
                  '${formatXaf(e.envelope.balance)}',
        key: const Key('purchase-capacity'),
      ),
    ),
    ListTile(
      dense: true,
      title: const Text('Après l\'achat'),
      subtitle: Text(formatXaf(e.remainingAfter)),
    ),
    ListTile(
      dense: true,
      title: const Text('Budget prévu restant'),
      subtitle: Text(
        e.envelope.plannedRemaining == null
            ? 'Aucun budget prévu pour cette enveloppe'
            : formatXaf(e.envelope.plannedRemaining!),
      ),
    ),
    ListTile(
      dense: true,
      title: const Text('Délai de réflexion'),
      subtitle: Text(
        e.waitUntil == null
            ? e.details.urgent
                  ? 'Aucun : c\'est une urgence'
                  : e.essential
                  ? 'Aucun : catégorie essentielle'
                  : 'Aucun pour ce montant'
            : e.waiting
            ? 'Jusqu\'au ${formatDateTime(e.waitUntil!)}'
            : 'Terminé depuis le ${formatDateTime(e.waitUntil!)}',
        key: const Key('purchase-delay'),
      ),
    ),
  ];
}
