import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/features/accounting/domain/transaction_kind.dart';
import 'package:financial_assistant/features/wallets/application/wallet_service.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/features/wallets/presentation/messages.dart';
import 'package:financial_assistant/features/wallets/presentation/wallet_providers.dart';
import 'package:financial_assistant/features/wallets/presentation/widgets.dart';

/// Détail d'un portefeuille : solde, actions, historique (US-025, US-026).
class WalletDetailScreen extends ConsumerWidget {
  const WalletDetailScreen({required this.walletId, super.key});

  final String walletId;

  static String _newKey() => 'ui-${const SecureUuidGenerator().newId()}';

  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function(WalletService s, String owner) action,
    String success,
  ) async {
    try {
      final owner = await ref.read(ownerProvider.future);
      await action(ref.read(walletServiceProvider), owner);
      refreshWallets(ref);
      if (context.mounted) showMessage(context, success);
    } on Exception catch (e) {
      if (context.mounted) showMessage(context, errorMessage(e));
    }
  }

  Future<void> _recordOpening(
    BuildContext context,
    WidgetRef ref,
    Wallet w,
  ) async {
    final amount = await showDialog<String>(
      context: context,
      builder: (context) => const AmountPromptDialog(
        title: 'Solde d\'ouverture',
        label: 'Montant réel aujourd\'hui',
        helper: 'Ce n\'est pas un revenu.',
      ),
    );
    if (amount == null || !context.mounted) return;
    final money = parseXafInput(amount);
    if (money == null || money.isZero) {
      showMessage(context, 'Saisissez un nombre entier de FCFA supérieur à 0.');
      return;
    }
    final key = _newKey();
    final at = DateTime.now().toUtc();
    await _run(
      context,
      ref,
      (s, owner) => s.recordOpening(
        ownerId: owner,
        idempotencyKey: key,
        walletId: w.id,
        amount: money,
        occurredAt: at,
      ),
      'Solde d\'ouverture enregistré.',
    );
  }

  Future<void> _reverseOpening(
    BuildContext context,
    WidgetRef ref,
    Wallet w,
  ) async {
    final ok = await confirmDialog(
      context,
      title: 'Corriger le solde d\'ouverture ?',
      message:
          'L\'ouverture actuelle sera annulée par une contre-passation '
          'visible dans l\'historique. Vous pourrez ensuite saisir le bon '
          'montant.',
      confirmLabel: 'Annuler l\'ouverture',
    );
    if (!ok || !context.mounted) return;
    final key = _newKey();
    final at = DateTime.now().toUtc();
    await _run(
      context,
      ref,
      (s, owner) => s.reverseOpening(
        ownerId: owner,
        idempotencyKey: key,
        walletId: w.id,
        occurredAt: at,
      ),
      'Ouverture annulée. Saisissez le nouveau solde d\'ouverture.',
    );
  }

  Future<void> _rename(BuildContext context, WidgetRef ref, Wallet w) async {
    final label = await showDialog<String>(
      context: context,
      builder: (_) => TextPromptDialog(
        title: 'Renommer le portefeuille',
        label: 'Nouveau nom',
        helper:
            'Seul le nom change : soldes, opérations et enveloppes restent '
            'identiques. L\'ancien nom reste visible dans l\'historique.',
        maxLength: 60,
        initialText: w.label,
        singleLine: true,
        confirmLabel: 'Renommer',
      ),
    );
    if (label == null || !context.mounted) return;
    final key = _newKey();
    await _run(
      context,
      ref,
      (s, owner) => s.renameWallet(
        ownerId: owner,
        idempotencyKey: key,
        walletId: w.id,
        label: label,
      ),
      'Portefeuille renommé.',
    );
  }

  Future<void> _archive(BuildContext context, WidgetRef ref, Wallet w) async {
    final ok = await confirmDialog(
      context,
      title: 'Archiver « ${w.label} » ?',
      message:
          'Possible seulement si le solde est nul. L\'historique reste '
          'consultable ; aucune opération ne sera acceptée avant une '
          'réactivation. Les cartes liées seront désactivées.',
      confirmLabel: 'Archiver',
    );
    if (!ok || !context.mounted) return;
    final key = _newKey();
    await _run(
      context,
      ref,
      (s, owner) =>
          s.archiveWallet(ownerId: owner, idempotencyKey: key, walletId: w.id),
      'Portefeuille archivé.',
    );
  }

  Future<void> _reactivate(
    BuildContext context,
    WidgetRef ref,
    Wallet w,
  ) async {
    final ok = await confirmDialog(
      context,
      title: 'Réactiver « ${w.label} » ?',
      message: 'La réactivation est enregistrée dans l\'historique.',
      confirmLabel: 'Réactiver',
    );
    if (!ok || !context.mounted) return;
    final key = _newKey();
    await _run(
      context,
      ref,
      (s, owner) => s.reactivateWallet(
        ownerId: owner,
        idempotencyKey: key,
        walletId: w.id,
      ),
      'Portefeuille réactivé.',
    );
  }

  static String _describe(WalletHistoryEntry e) {
    final i = e.item;
    final other = e.counterpartLabels.join(', ');
    final incoming = !i.amount.isNegative;
    return switch (i.kind) {
      TransactionKind.openingBalance => 'Solde d\'ouverture',
      TransactionKind.transfer =>
        incoming
            ? 'Transfert reçu de $other'
            : 'Transfert vers $other${e.includesFees ? ' (frais inclus)' : ''}',
      TransactionKind.fee => 'Frais',
      TransactionKind.feeRefund => 'Remboursement de frais',
      TransactionKind.reconciliationAdjustment =>
        incoming
            ? 'Ajustement de rapprochement (gain)'
            : 'Ajustement de rapprochement (perte)',
      TransactionKind.reversal => 'Contre-passation',
      TransactionKind.journalEntry => 'Écriture ($other)',
      TransactionKind.income => 'Revenu',
      TransactionKind.expense => 'Dépense',
      TransactionKind.expenseRefund => 'Remboursement de dépense',
      TransactionKind.borrowing => 'Emprunt reçu',
      TransactionKind.debtRepayment => 'Remboursement de ma dette',
      TransactionKind.lending => 'Prêt accordé',
      TransactionKind.loanCollection => 'Remboursement reçu d\'un prêt',
      TransactionKind.receivableWriteOff => 'Prêt passé en perte',
      TransactionKind.obligationOpening => 'Dette ou prêt déjà existant',
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(walletDetailProvider(walletId));
    return Scaffold(
      appBar: AppBar(
        title: Text(detail.value?.wallet.label ?? 'Portefeuille'),
        actions: [
          if (detail.value case final d?)
            PopupMenuButton<String>(
              key: const Key('wallet-menu'),
              onSelected: (choice) => unawaited(switch (choice) {
                'opening' => _recordOpening(context, ref, d.wallet),
                'reverse-opening' => _reverseOpening(context, ref, d.wallet),
                'rename' => _rename(context, ref, d.wallet),
                'archive' => _archive(context, ref, d.wallet),
                _ => _reactivate(context, ref, d.wallet),
              }),
              itemBuilder: (context) => [
                if (!d.wallet.archived && !d.hasOpening)
                  const PopupMenuItem(
                    value: 'opening',
                    child: Text('Saisir le solde d\'ouverture'),
                  ),
                if (!d.wallet.archived && d.hasOpening)
                  const PopupMenuItem(
                    value: 'reverse-opening',
                    child: Text('Corriger le solde d\'ouverture'),
                  ),
                if (!d.wallet.archived)
                  const PopupMenuItem(value: 'rename', child: Text('Renommer')),
                if (!d.wallet.archived)
                  const PopupMenuItem(
                    value: 'archive',
                    child: Text('Archiver'),
                  ),
                if (d.wallet.archived)
                  const PopupMenuItem(
                    value: 'reactivate',
                    child: Text('Réactiver'),
                  ),
              ],
            ),
        ],
      ),
      body: detail.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(errorMessage(e))),
        data: (d) => ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            Card(
              margin: const EdgeInsets.all(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(walletIcon(d.wallet.type)),
                        const SizedBox(width: 8),
                        Text(d.wallet.type.label),
                        const Spacer(),
                        if (d.wallet.archived)
                          const Chip(label: Text('Archivé')),
                      ],
                    ),
                    const SizedBox(height: 12),
                    moneyText(
                      d.balance,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    if (d.balance.isNegative)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'Solde négatif : un rapprochement est nécessaire. '
                          'Aucune correction n\'est faite automatiquement.',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (!d.wallet.archived)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: () =>
                          context.push('/wallets/${d.wallet.id}/move'),
                      icon: const Icon(Icons.swap_horiz),
                      label: const Text('Transfert / frais'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () =>
                          context.push('/wallets/${d.wallet.id}/reconcile'),
                      icon: const Icon(Icons.fact_check_outlined),
                      label: const Text('Rapprocher'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () =>
                          context.push('/wallets/${d.wallet.id}/instruments'),
                      icon: const Icon(Icons.credit_card),
                      label: Text(
                        'Cartes liées (${d.instruments.where((i) => i.active).length})',
                      ),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
              child: Text(
                'Historique',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (d.history.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text('Aucune opération.'),
              ),
            for (final e in d.history.reversed)
              ListTile(
                title: Text(
                  _describe(e),
                  style: e.item.status == 'REVERSED'
                      ? const TextStyle(decoration: TextDecoration.lineThrough)
                      : null,
                ),
                subtitle: Text(
                  '${formatDateTime(e.item.occurredAt)}'
                  '${e.item.status == 'REVERSED' ? ' — annulée' : ''}'
                  ' · solde ${formatXaf(e.item.balanceAfter.minor)}',
                ),
                trailing: AmountText(e.item.amount.minor, isMovement: true),
                onTap: () =>
                    context.push('/operations/${e.item.transactionId}'),
              ),
            for (final ev in d.events)
              ListTile(
                dense: true,
                leading: const Icon(Icons.history),
                title: Text(
                  ev.action == WalletStatusAction.archived
                      ? 'Archivé'
                      : 'Réactivé',
                ),
                subtitle: Text(formatDateTime(ev.occurredAt)),
              ),
            for (final c in d.labelChanges.reversed)
              ListTile(
                dense: true,
                leading: const Icon(Icons.edit_outlined),
                title: Text('Renommé : « ${c.oldLabel} » → « ${c.newLabel} »'),
                subtitle: Text(formatDateTime(c.changedAt)),
              ),
          ],
        ),
      ),
    );
  }
}
