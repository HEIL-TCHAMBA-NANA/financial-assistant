import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/features/wallets/application/wallet_service.dart';
import 'package:financial_assistant/features/wallets/presentation/messages.dart';
import 'package:financial_assistant/features/wallets/presentation/wallet_providers.dart';
import 'package:financial_assistant/features/wallets/presentation/widgets.dart';

/// Portefeuilles archivés : consultation et réactivation explicite (US-031).
class ArchivedWalletsScreen extends ConsumerWidget {
  const ArchivedWalletsScreen({super.key});

  Future<void> _reactivate(
    BuildContext context,
    WidgetRef ref,
    WalletSummary s,
  ) async {
    final ok = await confirmDialog(
      context,
      title: 'Réactiver « ${s.wallet.label} » ?',
      message:
          'Le portefeuille pourra de nouveau recevoir des opérations. '
          'La réactivation est enregistrée dans son historique. Ses cartes '
          'désactivées le restent.',
      confirmLabel: 'Réactiver',
    );
    if (!ok) return;
    try {
      final owner = await ref.read(ownerProvider.future);
      await ref
          .read(walletServiceProvider)
          .reactivateWallet(
            ownerId: owner,
            idempotencyKey: 'ui-${const SecureUuidGenerator().newId()}',
            walletId: s.wallet.id,
          );
      refreshWallets(ref);
      if (context.mounted) showMessage(context, 'Portefeuille réactivé.');
    } on Exception catch (e) {
      if (context.mounted) showMessage(context, errorMessage(e));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final archived = ref.watch(archivedWalletsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Portefeuilles archivés')),
      body: archived.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(errorMessage(e))),
        data: (list) => list.isEmpty
            ? const Center(child: Text('Aucun portefeuille archivé.'))
            : ListView(
                children: [
                  for (final s in list)
                    ListTile(
                      leading: Icon(walletIcon(s.wallet.type)),
                      title: Text(s.wallet.label),
                      subtitle: const Text('Archivé — historique consultable'),
                      onTap: () => context.push('/wallets/${s.wallet.id}'),
                      trailing: TextButton(
                        onPressed: () => _reactivate(context, ref, s),
                        child: const Text('Réactiver'),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
