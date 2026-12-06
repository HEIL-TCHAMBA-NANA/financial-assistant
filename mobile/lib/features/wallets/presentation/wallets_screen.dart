import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/wallets/presentation/messages.dart';
import 'package:financial_assistant/features/wallets/presentation/wallet_providers.dart';
import 'package:financial_assistant/features/wallets/presentation/widgets.dart';

/// Liste des portefeuilles actifs, trésorerie et alertes (US-025).
class WalletsScreen extends ConsumerWidget {
  const WalletsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallets = ref.watch(activeWalletsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Portefeuilles'),
        actions: [
          IconButton(
            tooltip: 'Portefeuilles archivés',
            icon: const Icon(Icons.inventory_2_outlined),
            onPressed: () => context.push('/wallets/archived'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/wallets/new'),
        icon: const Icon(Icons.add),
        label: const Text('Nouveau portefeuille'),
      ),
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
                  padding: const EdgeInsets.only(bottom: 96),
                  children: [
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
                            AmountText(
                              total.minor,
                              style: Theme.of(context).textTheme.headlineMedium,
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
