import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/wallets/application/wallet_service.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';
import 'package:financial_assistant/features/wallets/domain/wallet_error.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/features/wallets/presentation/messages.dart';
import 'package:financial_assistant/features/wallets/presentation/wallet_providers.dart';
import 'package:financial_assistant/features/wallets/presentation/widgets.dart';

/// Transfert entre portefeuilles ou frais isolés (US-027, US-028).
class MoveMoneyScreen extends ConsumerStatefulWidget {
  const MoveMoneyScreen({required this.walletId, super.key});

  final String walletId;

  @override
  ConsumerState<MoveMoneyScreen> createState() => _MoveMoneyState();
}

enum _Mode { transfer, fee }

class _MoveMoneyState extends ConsumerState<MoveMoneyScreen> {
  final _amount = TextEditingController();
  final _fee = TextEditingController();
  // Clé et date fixées une fois : une nouvelle tentative (après
  // confirmation de solde négatif, double appui) rejoue la même commande.
  final _key = 'ui-${const SecureUuidGenerator().newId()}';
  final _occurredAt = DateTime.now().toUtc();
  _Mode _mode = _Mode.transfer;
  TransferFeeMode _feeMode = TransferFeeMode.addedAtSource;
  String? _destination;

  /// Enveloppe source du transfert, reportée à l'identique sur la
  /// destination (H-4) ; enveloppe des frais isolés (H-2). `null` :
  /// Personal Usage.
  String? _envelopeId;

  /// Enveloppe des frais d'un transfert ; `null` : la même que le montant.
  String? _feeEnvelopeId;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _fee.dispose();
    super.dispose();
  }

  Money? get _amountValue => parseXafInput(_amount.text);
  Money? get _feeValue => _fee.text.trim().isEmpty
      ? Money.zero(Currency.xaf)
      : parseXafInput(_fee.text);

  String _preview() {
    final a = _amountValue;
    final f = _feeValue;
    if (_mode == _Mode.fee) {
      return a == null ? '' : 'Frais à enregistrer : ${formatMoney(a)}';
    }
    if (a == null || f == null) return '';
    final debited = _feeMode == TransferFeeMode.addedAtSource
        ? a.minor + f.minor
        : a.minor;
    final received = _feeMode == TransferFeeMode.addedAtSource
        ? a.minor
        : a.minor - f.minor;
    return 'Débité : ${formatXaf(BigInt.from(debited))} · '
        'Reçu : ${formatXaf(BigInt.from(received))} · '
        'Frais : ${formatMoney(f)}';
  }

  Future<void> _submit({
    bool confirmNegative = false,
    String? derogationReason,
  }) async {
    final amount = _amountValue;
    final fee = _feeValue;
    if (amount == null || amount.isZero || fee == null) {
      setState(() => _error = 'Saisissez des montants entiers de FCFA.');
      return;
    }
    if (_mode == _Mode.transfer && _destination == null) {
      setState(() => _error = 'Choisissez le portefeuille de destination.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final owner = await ref.read(ownerProvider.future);
      final s = ref.read(walletServiceProvider);
      if (_mode == _Mode.transfer) {
        await s.transfer(
          ownerId: owner,
          idempotencyKey: _key,
          sourceWalletId: widget.walletId,
          destinationWalletId: _destination!,
          amount: amount,
          fee: fee,
          feeMode: _feeMode,
          occurredAt: _occurredAt,
          confirmNegativeBalance: confirmNegative,
          envelopeId: _envelopeId,
          feeEnvelopeId: _feeEnvelopeId,
          derogationReason: derogationReason,
        );
      } else {
        await s.recordFee(
          ownerId: owner,
          idempotencyKey: _key,
          walletId: widget.walletId,
          fee: amount,
          occurredAt: _occurredAt,
          confirmNegativeBalance: confirmNegative,
          envelopeId: _envelopeId,
          derogationReason: derogationReason,
        );
      }
      refreshWallets(ref);
      if (!mounted) return;
      popWithMessage(
        context,
        _mode == _Mode.transfer
            ? 'Transfert enregistré.'
            : 'Frais enregistrés.',
      );
    } on WalletException catch (e) {
      if (!mounted) return;
      if (e.code == WalletErrorCode.negativeBalanceConfirmationRequired) {
        setState(() => _busy = false);
        final ok = await confirmDialog(
          context,
          title: 'Le solde deviendra négatif',
          message:
              'Une opération réellement effectuée est toujours enregistrée. '
              'Mais un portefeuille réel ne peut pas être négatif : une '
              'opération a peut-être été oubliée. Un rapprochement vous sera '
              'demandé. Aucune correction ne sera faite automatiquement.',
          confirmLabel: 'Confirmer l\'opération',
        );
        if (ok) {
          await _submit(
            confirmNegative: true,
            derogationReason: derogationReason,
          );
        }
        return;
      }
      setState(() => _error = errorMessage(e));
    } on BudgetException catch (e) {
      if (!mounted) return;
      if (e.code == BudgetErrorCode.derogationRequired &&
          derogationReason == null) {
        setState(() => _busy = false);
        final reason = await askDerogationReason(context);
        if (reason != null) {
          await _submit(
            confirmNegative: confirmNegative,
            derogationReason: reason,
          );
        }
        return;
      }
      setState(() => _error = errorMessage(e));
    } on Exception catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted && _busy) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final list =
        ref.watch(activeWalletsProvider).value ?? const <WalletSummary>[];
    final others = [
      for (final s in list)
        if (s.wallet.id != widget.walletId) s.wallet,
    ];
    final source = [
      for (final s in list)
        if (s.wallet.id == widget.walletId) s,
    ].firstOrNull;
    final envelopes =
        ref.watch(walletEnvelopeChoicesProvider).value ?? const <Envelope>[];
    String name(Envelope e) => e.isMain ? e.label : 'Savings › ${e.label}';
    final usage = envelopes
        .where((e) => e.code == EnvelopeCode.personalUsage)
        .firstOrNull;
    final defaultLabel = '${usage?.label ?? 'Personal Usage'} (par défaut)';
    final hasFee = (_feeValue?.minor ?? 0) > 0;
    return Scaffold(
      appBar: AppBar(title: const Text('Transfert ou frais')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (source != null)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(walletIcon(source.wallet.type)),
              title: Text('Depuis « ${source.wallet.label} »'),
              trailing: moneyText(source.balance),
            ),
          SegmentedButton<_Mode>(
            segments: const [
              ButtonSegment(value: _Mode.transfer, label: Text('Transfert')),
              ButtonSegment(value: _Mode.fee, label: Text('Frais isolés')),
            ],
            selected: {_mode},
            onSelectionChanged: (s) => setState(() => _mode = s.first),
          ),
          const SizedBox(height: 16),
          if (_mode == _Mode.transfer) ...[
            DropdownButtonFormField<String>(
              isExpanded: true,
              key: const Key('transfer-destination'),
              initialValue: _destination,
              decoration: const InputDecoration(labelText: 'Vers'),
              items: [
                for (final w in others)
                  DropdownMenuItem(value: w.id, child: Text(w.label)),
              ],
              onChanged: (v) => setState(() => _destination = v),
            ),
            if (others.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('Créez d\'abord un autre portefeuille actif.'),
              ),
            const SizedBox(height: 8),
          ],
          TextField(
            key: const Key('move-amount'),
            controller: _amount,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: _mode == _Mode.transfer
                  ? 'Montant'
                  : 'Montant des frais',
              suffixText: 'FCFA',
            ),
          ),
          if (_mode == _Mode.transfer) ...[
            const SizedBox(height: 8),
            TextField(
              key: const Key('move-fee'),
              controller: _fee,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Frais (facultatif)',
                suffixText: 'FCFA',
              ),
            ),
            RadioGroup<TransferFeeMode>(
              groupValue: _feeMode,
              onChanged: (v) => setState(() => _feeMode = v ?? _feeMode),
              child: const Column(
                children: [
                  RadioListTile(
                    value: TransferFeeMode.addedAtSource,
                    title: Text('Frais payés en plus par la source'),
                  ),
                  RadioListTile(
                    value: TransferFeeMode.deductedAtDestination,
                    title: Text('Frais retenus sur le montant reçu'),
                  ),
                ],
              ),
            ),
          ],
          DropdownButtonFormField<String?>(
            key: const Key('move-envelope'),
            isExpanded: true,
            initialValue: envelopes.any((e) => e.id == _envelopeId)
                ? _envelopeId
                : null,
            decoration: InputDecoration(
              labelText: 'Enveloppe',
              helperText: _mode == _Mode.transfer
                  ? 'Le montant quitte cette enveloppe à la source et la '
                        'retrouve à la destination.'
                  : null,
              helperMaxLines: 2,
            ),
            items: [
              DropdownMenuItem(child: Text(defaultLabel)),
              for (final e in envelopes)
                DropdownMenuItem(value: e.id, child: Text(name(e))),
            ],
            onChanged: (v) => setState(() => _envelopeId = v),
          ),
          if (_mode == _Mode.transfer && hasFee)
            DropdownButtonFormField<String?>(
              key: const Key('move-fee-envelope'),
              isExpanded: true,
              initialValue: envelopes.any((e) => e.id == _feeEnvelopeId)
                  ? _feeEnvelopeId
                  : null,
              decoration: const InputDecoration(
                labelText: 'Enveloppe des frais',
              ),
              items: [
                const DropdownMenuItem(child: Text('Même enveloppe')),
                for (final e in envelopes)
                  DropdownMenuItem(value: e.id, child: Text(name(e))),
              ],
              onChanged: (v) => setState(() => _feeEnvelopeId = v),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(_preview()),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: Text(_busy ? 'Enregistrement…' : 'Enregistrer'),
          ),
        ],
      ),
    );
  }
}
