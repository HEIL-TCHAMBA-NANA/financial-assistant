import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/ui/amount_mask.dart';
import 'package:financial_assistant/core/backup/backup_reminder_banner.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/core/ui/home_header.dart';
import 'package:financial_assistant/core/ui/navigation.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/features/wallets/presentation/messages.dart';
import 'package:financial_assistant/features/wallets/presentation/wallet_providers.dart';
import 'package:financial_assistant/features/wallets/presentation/widgets.dart';

/// Liste des portefeuilles actifs, trésorerie et alertes (US-025).
class WalletsScreen extends ConsumerWidget {
  const WalletsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallets = ref.watch(activeWalletsProvider);
    final orphans = ref.watch(orphanAccountsProvider).value ?? const [];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Accueil'),
        actions: [
          const AmountMaskButton(),
          IconButton(
            tooltip: 'Portefeuilles archivés',
            icon: const Icon(Icons.inventory_2_outlined),
            onPressed: () => context.push('/wallets/archived'),
          ),
          IconButton(
            key: const Key('open-settings'),
            tooltip: 'Réglages',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      bottomNavigationBar: const AppNavigationBar(current: AppTab.home),
      body: Column(
        children: [
          const FictitiousDataBanner(),
          Expanded(
            child: wallets.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(errorMessage(e))),
              data: (list) {
                final total = MoneyAggregate.sum([
                  for (final s in list) s.balance,
                ], Currency.xaf);
                final negative = [
                  for (final s in list)
                    if (s.balance.isNegative) s,
                ];
                return ListView(
                  padding: const EdgeInsets.only(bottom: 32),
                  children: [
                    // Dans la liste : avec de grands caractères, un bandeau
                    // fixe ne laisserait plus de place.
                    const BackupReminderBanner(),
                    Card(
                      margin: const EdgeInsets.all(16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Trésorerie',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            const SizedBox(height: 4),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: AmountText(
                                total.minor,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium,
                              ),
                            ),
                            Text(
                              'Somme des portefeuilles actifs. Les cartes liées '
                              'à un portefeuille ne sont pas comptées en plus.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                    ?ref.watch(homeHeaderProvider),
                    if (orphans.isNotEmpty)
                      Card(
                        margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                        color: Theme.of(context).colorScheme.secondaryContainer,
                        child: ListTile(
                          key: const Key('orphan-accounts'),
                          leading: const Icon(Icons.info_outline),
                          title: Text(
                            '${orphans.length} compte(s) hérité(s) sans portefeuille',
                          ),
                          subtitle: Text(
                            'Solde total : ${formatXaf(orphans.fold(BigInt.zero, (t, o) => t + o.balance.minor))}. '
                            'Issus d\'une ancienne version, ils ne sont pas '
                            'comptés dans la trésorerie ci-dessus et ne sont '
                            'jamais modifiés automatiquement.',
                          ),
                        ),
                      ),
                    for (final s in negative)
                      Card(
                        margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                        color: Theme.of(context).colorScheme.errorContainer,
                        child: ListTile(
                          leading: const Icon(Icons.warning_amber_rounded),
                          title: Text('« ${s.wallet.label} » est négatif'),
                          subtitle: const Text(
                            'Un portefeuille réel ne peut pas être négatif : '
                            'vérifiez les opérations et faites un rapprochement.',
                          ),
                          trailing: TextButton(
                            onPressed: () => context.push(
                              '/wallets/${s.wallet.id}/reconcile',
                            ),
                            child: const Text('Rapprocher'),
                          ),
                        ),
                      ),
                    ListTile(
                      title: Text(
                        'Portefeuilles',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    if (list.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(32),
                        child: Text(
                          'Aucun portefeuille. Créez votre caisse, votre compte '
                          'Mobile Money ou votre compte bancaire.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    for (final s in list)
                      ListTile(
                        leading: Icon(walletIcon(s.wallet.type)),
                        title: Text(s.wallet.label),
                        subtitle: Text(s.wallet.type.label),
                        trailing: moneyText(
                          s.balance,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        onTap: () => context.push('/wallets/${s.wallet.id}'),
                      ),
                    ListTile(
                      key: const Key('new-wallet'),
                      leading: const Icon(Icons.add),
                      title: const Text('Nouveau portefeuille'),
                      onTap: () => context.push('/wallets/new'),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
