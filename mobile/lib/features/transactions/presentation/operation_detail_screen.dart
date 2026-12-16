import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/accounting/domain/transaction_kind.dart';
import 'package:financial_assistant/features/transactions/domain/category.dart';
import 'package:financial_assistant/features/transactions/domain/operation.dart';
import 'package:financial_assistant/features/transactions/presentation/labels.dart';
import 'package:financial_assistant/features/transactions/presentation/messages.dart';
import 'package:financial_assistant/features/transactions/presentation/operations_providers.dart';

/// Détail d'une opération : trois dates, catégorie, note, liens et actions
/// (rembourser, corriger, annuler) — US-034, US-039, US-040.
class OperationDetailScreen extends ConsumerWidget {
  const OperationDetailScreen({required this.transactionId, super.key});

  final String transactionId;

  Future<void> _cancel(
    BuildContext context,
    WidgetRef ref,
    HistoryItem it,
  ) async {
    final ok = await confirmDialog(
      context,
      title: 'Annuler cette opération ?',
      message:
          'Une contre-passation neutralisera son effet. L\'opération reste '
          'visible dans l\'historique, marquée « annulée ».',
      confirmLabel: 'Annuler l\'opération',
    );
    if (!ok || !context.mounted) return;
    try {
      final owner = await ref.read(operationsOwnerProvider.future);
      await ref
          .read(operationsServiceProvider)
          .cancel(
            ownerId: owner,
            idempotencyKey: 'ui-${const SecureUuidGenerator().newId()}',
            transactionId: it.transactionId,
          );
      refreshAll(ref);
      if (context.mounted) showMessage(context, 'Opération annulée.');
    } on Exception catch (e) {
      if (context.mounted) showMessage(context, operationErrorMessage(e));
    }
  }

  Future<void> _editMetadata(
    BuildContext context,
    WidgetRef ref,
    HistoryItem it,
  ) async {
    final result = await showDialog<(String?, String?)>(
      context: context,
      builder: (context) => _MetadataDialog(item: it),
    );
    if (result == null || !context.mounted) return;
    try {
      final owner = await ref.read(operationsOwnerProvider.future);
      await ref
          .read(operationsServiceProvider)
          .updateMetadata(
            ownerId: owner,
            idempotencyKey: 'ui-${const SecureUuidGenerator().newId()}',
            transactionId: it.transactionId,
            categoryId: result.$1,
            note: result.$2,
          );
      refreshAll(ref);
      if (context.mounted) {
        showMessage(context, 'Catégorie et note mises à jour.');
      }
    } on Exception catch (e) {
      if (context.mounted) showMessage(context, operationErrorMessage(e));
    }
  }

  Widget _row(String label, String value) => ListTile(
    dense: true,
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    trailing: Text(value),
  );

  Widget _refundTile(BuildContext context, HistoryItem r) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(
      '${civilDate(r.occurredOn)}${r.isCancelled ? ' — annulé' : ''}',
    ),
    trailing: AmountText(netMovement(r), isMovement: true),
    onTap: () => context.push('/operations/${r.transactionId}'),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(operationDetailProvider(transactionId));
    return Scaffold(
      appBar: AppBar(title: const Text('Opération')),
      body: detail.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(operationErrorMessage(e))),
        data: (d) {
          final it = d.item;
          final active = !it.isCancelled;
          final ordinary = const {
            TransactionKind.income,
            TransactionKind.expense,
            TransactionKind.expenseRefund,
          }.contains(it.kind);
          final cancellable =
              active &&
              (ordinary ||
                  it.kind == TransactionKind.transfer ||
                  it.kind == TransactionKind.fee ||
                  it.kind == TransactionKind.feeRefund);
          final remaining = d.remaining;
          // Une dépense remboursée ne se corrige ni ne s'annule tant que
          // ses remboursements sont actifs (ADR-079).
          final blockedByRefunds = [
            ...d.refunds,
            ...d.feeRefunds,
          ].any((r) => !r.isCancelled);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                it.categoryLabel ?? kindLabel(it.kind),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text('${kindLabel(it.kind)}${active ? '' : ' — annulée'}'),
              const SizedBox(height: 8),
              for (final m in it.movements)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.account_balance_wallet_outlined),
                  title: Text(m.walletLabel),
                  trailing: AmountText(
                    BigInt.from(m.amount.minor),
                    isMovement: true,
                  ),
                ),
              const Divider(),
              _row('Date réelle', civilDate(it.occurredOn)),
              _row('Heure réelle', formatDateTime(it.occurredAt)),
              _row('Saisie le', formatDateTime(it.recordedAt)),
              _row('Validée le', formatDateTime(it.postedAt)),
              if (it.note != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text('Note : ${it.note}'),
                ),
              if (it.corrects != null)
                TextButton(
                  onPressed: () => context.push('/operations/${it.corrects}'),
                  child: const Text('Voir l\'opération corrigée'),
                ),
              if (it.correctedBy != null)
                TextButton(
                  onPressed: () =>
                      context.push('/operations/${it.correctedBy}'),
                  child: const Text('Voir la correction'),
                ),
              if (it.refundOf != null)
                TextButton(
                  onPressed: () => context.push('/operations/${it.refundOf}'),
                  child: Text(
                    it.kind == TransactionKind.feeRefund
                        ? 'Voir l\'opération d\'origine'
                        : 'Voir la dépense remboursée',
                  ),
                ),
              if (it.kind == TransactionKind.expense) ...[
                const Divider(),
                Text(
                  'Remboursements',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (d.refundable != null)
                  _row('Remboursable', formatMoney(d.refundable!)),
                if (remaining != null)
                  _row('Reste remboursable', formatMoney(remaining)),
                for (final r in d.refunds) _refundTile(context, r),
              ],
              if (d.fees case final Money fees) ...[
                const Divider(),
                Text('Frais', style: Theme.of(context).textTheme.titleMedium),
                _row('Frais payés', formatMoney(fees)),
                _row('Reste remboursable', formatMoney(d.feesRemaining!)),
                for (final r in d.feeRefunds) _refundTile(context, r),
              ],
              if (active && blockedByRefunds)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text(
                    'Pour corriger ou annuler cette opération, annulez d\'abord '
                    'ses remboursements.',
                  ),
                ),
              _MetadataHistory(transactionId: it.transactionId),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (it.kind.isObligation)
                    FilledButton.tonal(
                      key: const Key('open-obligations'),
                      onPressed: () => context.push('/obligations'),
                      child: const Text('Gérer dans Dettes et prêts'),
                    ),
                  if (active && ordinary)
                    FilledButton.tonal(
                      key: const Key('edit-metadata'),
                      onPressed: () => _editMetadata(context, ref, it),
                      child: const Text('Modifier catégorie / note'),
                    ),
                  if (active && it.kind == TransactionKind.income)
                    FilledButton.tonal(
                      key: const Key('open-alternative'),
                      onPressed: () => context.push(
                        '/operations/${it.transactionId}/allocation',
                      ),
                      child: const Text('Répartir autrement'),
                    ),
                  if (active && it.kind == TransactionKind.income)
                    FilledButton.tonal(
                      key: const Key('open-income-source'),
                      onPressed: () => context.push(
                        '/operations/${it.transactionId}/source',
                      ),
                      child: const Text('Source du revenu'),
                    ),
                  if (active &&
                      it.kind == TransactionKind.expense &&
                      (remaining?.isPositive ?? false))
                    FilledButton.tonal(
                      onPressed: () => context.push(
                        '/operations/${it.transactionId}/refund',
                      ),
                      child: const Text('Rembourser'),
                    ),
                  if (active && (d.feesRemaining?.isPositive ?? false))
                    FilledButton.tonal(
                      key: const Key('refund-fees'),
                      onPressed: () => context.push(
                        '/operations/${it.transactionId}/refund-fees',
                      ),
                      child: const Text('Rembourser les frais'),
                    ),
                  if (active && ordinary && !blockedByRefunds)
                    FilledButton.tonal(
                      onPressed: () => context.push(
                        '/operations/${it.transactionId}/correct',
                      ),
                      child: const Text('Corriger'),
                    ),
                  if (cancellable && !blockedByRefunds)
                    OutlinedButton(
                      onPressed: () => _cancel(context, ref, it),
                      child: const Text('Annuler l\'opération'),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MetadataHistory extends ConsumerWidget {
  const _MetadataHistory({required this.transactionId});

  final String transactionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final changes = ref.watch(metadataChangesProvider(transactionId)).value;
    final categories = {
      for (final c in ref.watch(categoriesProvider).value ?? const <Category>[])
        c.id: c.label,
    };
    if (changes == null || changes.isEmpty) return const SizedBox.shrink();
    String show(MetadataChange c, String? v) => v == null || v.isEmpty
        ? '(vide)'
        : c.field == 'CATEGORY'
        ? (categories[v] ?? v)
        : v;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),
        Text(
          'Modifications (sans effet comptable)',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        for (final c in changes)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(
              '${c.field == 'CATEGORY' ? 'Catégorie' : 'Note'} : '
              '${show(c, c.oldValue)} → ${show(c, c.newValue)}',
            ),
            subtitle: Text(formatDateTime(c.changedAt)),
          ),
      ],
    );
  }
}

/// Modification de la catégorie et de la note (métadonnées). La catégorie
/// d'un remboursement suit sa dépense : elle n'est pas modifiable ici.
class _MetadataDialog extends ConsumerStatefulWidget {
  const _MetadataDialog({required this.item});

  final HistoryItem item;

  @override
  ConsumerState<_MetadataDialog> createState() => _MetadataDialogState();
}

class _MetadataDialogState extends ConsumerState<_MetadataDialog> {
  late final _note = TextEditingController(text: widget.item.note ?? '');
  late String? _category = widget.item.categoryId;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final it = widget.item;
    final isRefund = it.kind == TransactionKind.expenseRefund;
    final kind = it.kind == TransactionKind.income
        ? CategoryKind.income
        : CategoryKind.expense;
    final categories = [
      for (final c in ref.watch(categoriesProvider).value ?? const <Category>[])
        if (c.kind == kind && (!c.archived || c.id == _category)) c,
    ];
    return AlertDialog(
      title: const Text('Catégorie et note'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Sans effet sur les montants : le changement est tracé. Pour '
              'un montant, une date ou un portefeuille, utilisez « Corriger ».',
              style: TextStyle(fontSize: 12),
            ),
            DropdownButtonFormField<String?>(
              key: const Key('meta-category'),
              isExpanded: true,
              initialValue: categories.any((c) => c.id == _category)
                  ? _category
                  : null,
              decoration: InputDecoration(
                labelText: 'Catégorie',
                helperText: isRefund ? 'Suit la catégorie de la dépense' : null,
              ),
              items: [
                const DropdownMenuItem(child: Text('Non classée')),
                for (final c in categories)
                  DropdownMenuItem(value: c.id, child: Text(c.label)),
              ],
              onChanged: isRefund ? null : (v) => setState(() => _category = v),
            ),
            TextField(
              key: const Key('meta-note'),
              controller: _note,
              maxLength: 280,
              minLines: 1,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Note'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context)
              .pop((_category, _note.text.trim().isEmpty ? null : _note.text)),
          child: const Text('Enregistrer'),
        ),
      ],
    );
  }
}
