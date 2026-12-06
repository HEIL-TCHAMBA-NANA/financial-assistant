import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/accounting/domain/transaction_kind.dart';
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

  Widget _row(String label, String value) => ListTile(
    dense: true,
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    trailing: Text(value),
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
                  it.kind == TransactionKind.fee);
          final remaining = d.remaining;
          // Une dépense remboursée ne se corrige ni ne s'annule tant que
          // ses remboursements sont actifs (ADR-079).
          final blockedByRefunds = d.refunds.any((r) => !r.isCancelled);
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
                  child: const Text('Voir la dépense remboursée'),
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
                for (final r in d.refunds)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      '${civilDate(r.occurredOn)}${r.isCancelled ? ' — annulé' : ''}',
                    ),
                    trailing: AmountText(netMovement(r), isMovement: true),
                    onTap: () => context.push('/operations/${r.transactionId}'),
                  ),
              ],
              if (active && blockedByRefunds)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text(
                    'Pour corriger ou annuler cette dépense, annulez d\'abord '
                    'ses remboursements.',
                  ),
                ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (active &&
                      it.kind == TransactionKind.expense &&
                      (remaining?.isPositive ?? false))
                    FilledButton.tonal(
                      onPressed: () => context.push(
                        '/operations/${it.transactionId}/refund',
                      ),
                      child: const Text('Rembourser'),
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
