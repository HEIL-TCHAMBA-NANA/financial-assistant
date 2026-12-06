import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/features/wallets/domain/text_rules.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';
import 'package:financial_assistant/features/wallets/presentation/format.dart';
import 'package:financial_assistant/features/wallets/presentation/messages.dart';
import 'package:financial_assistant/features/wallets/presentation/wallet_providers.dart';
import 'package:financial_assistant/features/wallets/presentation/widgets.dart';

/// Rapprochement (US-029, US-030) : comparer le solde réel au solde
/// enregistré ; en cas d'écart, chercher la cause avant tout ajustement.
class ReconcileScreen extends ConsumerStatefulWidget {
  const ReconcileScreen({required this.walletId, super.key});

  final String walletId;

  @override
  ConsumerState<ReconcileScreen> createState() => _ReconcileState();
}

class _ReconcileState extends ConsumerState<ReconcileScreen> {
  final _observed = TextEditingController();
  final _note = TextEditingController();
  final _checkKey = 'ui-${const SecureUuidGenerator().newId()}';
  final _adjustKey = 'ui-${const SecureUuidGenerator().newId()}';
  Reconciliation? _result;
  bool _causeReviewed = false;
  AdjustmentReason? _reason;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _observed.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final observed = parseXafInput(_observed.text);
    if (observed == null) {
      setState(() => _error = 'Saisissez le montant réellement constaté.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final owner = await ref.read(ownerProvider.future);
      final r = await ref
          .read(walletServiceProvider)
          .checkBalance(
            ownerId: owner,
            idempotencyKey: _checkKey,
            walletId: widget.walletId,
            observed: observed,
          );
      setState(() => _result = r);
    } on Exception catch (e) {
      setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _adjust(Reconciliation r) async {
    if (_reason == null) {
      setState(() => _error = 'Choisissez le motif de l\'ajustement.');
      return;
    }
    final gain = !r.difference.isNegative;
    final ok = await confirmDialog(
      context,
      title: 'Confirmer l\'ajustement',
      message:
          'Une écriture d\'ajustement (${gain ? 'gain' : 'perte'}) de '
          '${formatXaf(r.difference.minor.abs())} sera enregistrée, séparée '
          'des revenus et dépenses. Elle restera visible et pourra être '
          'contre-passée.',
      confirmLabel: 'Ajuster',
    );
    if (!ok) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final owner = await ref.read(ownerProvider.future);
      await ref
          .read(walletServiceProvider)
          .adjustBalance(
            ownerId: owner,
            idempotencyKey: _adjustKey,
            reconciliationId: r.id,
            reason: _reason!,
            causeReviewed: _causeReviewed,
            confirmed: true,
            note: _note.text.trim().isEmpty ? null : _note.text,
          );
      refreshWallets(ref);
      if (!mounted) return;
      popWithMessage(context, 'Ajustement enregistré.');
    } on Exception catch (e) {
      setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = _result;
    return Scaffold(
      appBar: AppBar(title: const Text('Rapprochement')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Comptez ce que contient réellement le portefeuille (espèces, '
            'solde affiché par l\'opérateur ou la banque) et saisissez-le.',
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('observed-amount'),
            controller: _observed,
            enabled: r == null,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Montant réel constaté',
              suffixText: 'FCFA',
            ),
          ),
          const SizedBox(height: 12),
          if (r == null)
            FilledButton(
              onPressed: _busy ? null : _check,
              child: const Text('Comparer'),
            ),
          if (r != null) ...[
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Solde enregistré'),
              trailing: moneyText(r.expected),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Solde réel'),
              trailing: moneyText(r.observed),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Écart (réel − enregistré)'),
              trailing: AmountText(r.difference.minor),
            ),
            if (r.status == ReconciliationStatus.matched)
              const Card(
                child: ListTile(
                  leading: Icon(Icons.check_circle_outline),
                  title: Text('Les soldes concordent. Aucun ajustement.'),
                ),
              ),
            if (r.status == ReconciliationStatus.difference) ...[
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Avant d\'ajuster, recherchez la cause : opération '
                    'oubliée (dépense, transfert, frais), erreur de saisie ou '
                    'de comptage. Si vous la trouvez, enregistrez plutôt '
                    'l\'opération réelle puis refaites un contrôle.',
                  ),
                ),
              ),
              CheckboxListTile(
                key: const Key('cause-reviewed'),
                contentPadding: EdgeInsets.zero,
                value: _causeReviewed,
                onChanged: (v) => setState(() => _causeReviewed = v ?? false),
                title: const Text(
                  'J\'ai recherché la cause de l\'écart sans la trouver',
                ),
              ),
              DropdownButtonFormField<AdjustmentReason>(
                isExpanded: true,
                key: const Key('adjust-reason'),
                initialValue: _reason,
                decoration: const InputDecoration(labelText: 'Motif'),
                items: [
                  for (final a in AdjustmentReason.values)
                    DropdownMenuItem(value: a, child: Text(a.label)),
                ],
                onChanged: (v) => setState(() => _reason = v),
              ),
              TextField(
                key: const Key('adjust-note'),
                controller: _note,
                maxLength: maxNoteChars,
                maxLines: 3,
                minLines: 1,
                decoration: const InputDecoration(
                  labelText: 'Note (facultative)',
                ),
              ),
              FilledButton(
                onPressed: _busy || !_causeReviewed ? null : () => _adjust(r),
                child: const Text('Demander l\'ajustement'),
              ),
            ],
          ],
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
    );
  }
}
