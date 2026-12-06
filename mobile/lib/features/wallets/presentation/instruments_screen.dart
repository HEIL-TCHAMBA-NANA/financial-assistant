import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/features/wallets/domain/text_rules.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';
import 'package:financial_assistant/features/wallets/presentation/messages.dart';
import 'package:financial_assistant/features/wallets/presentation/wallet_providers.dart';
import 'package:financial_assistant/features/wallets/presentation/widgets.dart';

/// Instruments d'accès (cartes liées) d'un portefeuille : ni compte ni
/// solde propre, aucun numéro ni secret (ADR-073).
class InstrumentsScreen extends ConsumerWidget {
  const InstrumentsScreen({required this.walletId, super.key});

  final String walletId;

  static String _key() => 'ui-${const SecureUuidGenerator().newId()}';

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final input = await showDialog<(InstrumentKind, String)>(
      context: context,
      builder: (context) => const _AddInstrumentDialog(),
    );
    if (input == null || !context.mounted) return;
    final (kind, text) = input;
    try {
      final owner = await ref.read(ownerProvider.future);
      await ref
          .read(walletServiceProvider)
          .addInstrument(
            ownerId: owner,
            idempotencyKey: _key(),
            walletId: walletId,
            kind: kind,
            label: text,
          );
      refreshWallets(ref);
      if (context.mounted) showMessage(context, 'Carte ajoutée.');
    } on Exception catch (e) {
      if (context.mounted) showMessage(context, errorMessage(e));
    }
  }

  Future<void> _deactivate(
    BuildContext context,
    WidgetRef ref,
    AccessInstrument i,
  ) async {
    final ok = await confirmDialog(
      context,
      title: 'Désactiver « ${i.label} » ?',
      message: 'La désactivation est définitive.',
      confirmLabel: 'Désactiver',
    );
    if (!ok || !context.mounted) return;
    try {
      final owner = await ref.read(ownerProvider.future);
      await ref
          .read(walletServiceProvider)
          .deactivateInstrument(
            ownerId: owner,
            idempotencyKey: _key(),
            instrumentId: i.id,
          );
      refreshWallets(ref);
    } on Exception catch (e) {
      if (context.mounted) showMessage(context, errorMessage(e));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(walletDetailProvider(walletId));
    return Scaffold(
      appBar: AppBar(title: const Text('Cartes liées')),
      floatingActionButton: detail.value?.wallet.archived ?? true
          ? null
          : FloatingActionButton(
              tooltip: 'Ajouter une carte liée',
              onPressed: () => _add(context, ref),
              child: const Icon(Icons.add),
            ),
      body: detail.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(errorMessage(e))),
        data: (d) => d.instruments.isEmpty
            ? const Center(child: Text('Aucune carte liée.'))
            : ListView(
                children: [
                  for (final i in d.instruments)
                    ListTile(
                      leading: const Icon(Icons.credit_card),
                      title: Text(i.label),
                      subtitle: Text(
                        '${i.kind.label} — ${i.active ? 'active' : 'désactivée'}',
                      ),
                      trailing: i.active
                          ? TextButton(
                              onPressed: () => _deactivate(context, ref, i),
                              child: const Text('Désactiver'),
                            )
                          : null,
                    ),
                ],
              ),
      ),
    );
  }
}

class _AddInstrumentDialog extends StatefulWidget {
  const _AddInstrumentDialog();

  @override
  State<_AddInstrumentDialog> createState() => _AddInstrumentDialogState();
}

class _AddInstrumentDialogState extends State<_AddInstrumentDialog> {
  final _label = TextEditingController();
  InstrumentKind _kind = InstrumentKind.virtualCard;

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Ajouter une carte liée'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<InstrumentKind>(
            isExpanded: true,
            initialValue: _kind,
            decoration: const InputDecoration(labelText: 'Type'),
            items: [
              for (final k in InstrumentKind.values)
                DropdownMenuItem(value: k, child: Text(k.label)),
            ],
            onChanged: (v) => setState(() => _kind = v ?? _kind),
          ),
          TextField(
            key: const Key('instrument-label'),
            controller: _label,
            maxLength: maxLabelChars,
            decoration: const InputDecoration(labelText: 'Libellé'),
          ),
          const Text(
            'Aucun numéro de carte, code, CVV ni PIN n\'est demandé ni '
            'enregistré. La carte donne accès au solde de ce portefeuille : '
            'elle n\'ajoute aucun argent à votre trésorerie.',
            style: TextStyle(fontSize: 12),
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
        onPressed: () => Navigator.of(context).pop((_kind, _label.text)),
        child: const Text('Ajouter'),
      ),
    ],
  );
}
