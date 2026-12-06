import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/features/wallets/domain/text_rules.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';
import 'package:financial_assistant/features/wallets/presentation/format.dart';
import 'package:financial_assistant/features/wallets/presentation/messages.dart';
import 'package:financial_assistant/features/wallets/presentation/wallet_providers.dart';
import 'package:financial_assistant/features/wallets/presentation/widgets.dart';

/// Création d'un portefeuille avec solde d'ouverture facultatif (US-023,
/// US-024). Clé d'idempotence et date fixées à l'ouverture du formulaire :
/// une nouvelle tentative après erreur réseau-less ou double appui ne
/// crée jamais de doublon.
class CreateWalletScreen extends ConsumerStatefulWidget {
  const CreateWalletScreen({super.key});

  @override
  ConsumerState<CreateWalletScreen> createState() => _CreateWalletState();
}

class _CreateWalletState extends ConsumerState<CreateWalletScreen> {
  final _label = TextEditingController();
  final _opening = TextEditingController();
  final _key = 'ui-${const SecureUuidGenerator().newId()}';
  final _occurredAt = DateTime.now().toUtc();
  WalletType _type = WalletType.cash;
  bool _busy = false;
  String? _labelError;
  String? _openingError;

  @override
  void dispose() {
    _label.dispose();
    _opening.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final opening = _opening.text.trim().isEmpty
        ? null
        : parseXafInput(_opening.text);
    setState(() {
      _labelError = null;
      _openingError = _opening.text.trim().isNotEmpty && opening == null
          ? 'Nombre entier de FCFA, sans signe ni décimale.'
          : null;
    });
    if (_openingError != null) return;
    setState(() => _busy = true);
    try {
      final owner = await ref.read(ownerProvider.future);
      final wallet = await ref
          .read(walletServiceProvider)
          .createWallet(
            ownerId: owner,
            idempotencyKey: _key,
            label: _label.text,
            type: _type,
            occurredAt: _occurredAt,
            opening: opening,
          );
      refreshWallets(ref);
      if (!mounted) return;
      popWithMessage(context, 'Portefeuille « ${wallet.label} » créé.');
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() => _labelError = errorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Nouveau portefeuille')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          key: const Key('wallet-label'),
          controller: _label,
          maxLength: maxLabelChars,
          decoration: InputDecoration(
            labelText: 'Libellé',
            hintText: 'Ex. Caisse, Orange Money, Banque',
            errorText: _labelError,
            errorMaxLines: 3,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<WalletType>(
          isExpanded: true,
          key: const Key('wallet-type'),
          initialValue: _type,
          decoration: const InputDecoration(labelText: 'Type'),
          items: [
            for (final t in WalletType.values)
              DropdownMenuItem(value: t, child: Text(t.label)),
          ],
          onChanged: (t) => setState(() => _type = t ?? _type),
        ),
        const SizedBox(height: 16),
        TextField(
          key: const Key('wallet-opening'),
          controller: _opening,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Solde d\'ouverture (FCFA, facultatif)',
            helperText:
                'Ce que contient réellement ce portefeuille aujourd\'hui. '
                'Ce n\'est pas un revenu.',
            helperMaxLines: 2,
            errorText: _openingError,
            suffixText: 'FCFA',
          ),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: Text(_busy ? 'Création…' : 'Créer le portefeuille'),
        ),
      ],
    ),
  );
}
