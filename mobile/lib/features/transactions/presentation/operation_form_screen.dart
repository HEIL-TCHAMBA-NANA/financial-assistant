import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/time/civil_time_zone.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/transactions/domain/category.dart';
import 'package:financial_assistant/features/transactions/domain/operation.dart';
import 'package:financial_assistant/features/transactions/presentation/messages.dart';
import 'package:financial_assistant/features/transactions/presentation/operations_providers.dart';
import 'package:financial_assistant/features/wallets/application/wallet_service.dart'
    show WalletSummary;
import 'package:financial_assistant/features/wallets/presentation/wallet_providers.dart'
    show activeWalletsProvider, refreshWallets;

/// Formulaire d'opération : nouveau revenu ou dépense, remboursement d'une
/// dépense, ou correction (US-032 à US-036, US-039). La date réelle se
/// choisit ; la date de saisie est toujours l'horloge de l'appareil.
class OperationFormScreen extends ConsumerStatefulWidget {
  const OperationFormScreen({super.key, this.refundOf, this.correctId});

  /// Dépense à rembourser.
  final String? refundOf;

  /// Opération à corriger.
  final String? correctId;

  @override
  ConsumerState<OperationFormScreen> createState() => _FormState();
}

class _FormState extends ConsumerState<OperationFormScreen> {
  final _amount = TextEditingController();
  final _fee = TextEditingController();
  final _note = TextEditingController();
  // Clé fixée par formulaire : une nouvelle tentative rejoue la commande.
  final _key = 'ui-${const SecureUuidGenerator().newId()}';
  OperationKind _kind = OperationKind.expense;
  String? _walletId;
  String? _categoryId;
  DateTime _day = DateTime.now();
  DateTime? _fixedOccurredAt;
  bool _busy = false;
  bool _prefilled = false;
  String? _error;

  bool get _isRefund => widget.refundOf != null;
  bool get _isCorrection => widget.correctId != null;

  @override
  void dispose() {
    _amount.dispose();
    _fee.dispose();
    _note.dispose();
    super.dispose();
  }

  /// Date réelle : aujourd'hui = maintenant ; jour passé = midi à Douala.
  /// Fixée au premier envoi pour que les nouvelles tentatives soient
  /// identiques (idempotence).
  DateTime _occurredAt() => _fixedOccurredAt ??= () {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = DateTime(_day.year, _day.month, _day.day);
    if (picked == today) return now.toUtc();
    return DateTime.utc(
      picked.year,
      picked.month,
      picked.day,
      12,
    ).subtract(CivilTimeZone.africaDouala.offset);
  }();

  Future<void> _prefill() async {
    if (_prefilled) return;
    _prefilled = true;
    if (_isCorrection) {
      final d = await ref.read(
        operationDetailProvider(widget.correctId!).future,
      );
      final it = d.item;
      setState(() {
        _kind = OperationKind.values.firstWhere(
          (k) => k.transactionKind == it.kind,
        );
        _walletId = it.movements.isEmpty ? null : it.movements.first.walletId;
        _categoryId = it.categoryId;
        final net = it.movements.fold(0, (t, m) => t + m.amount.minor).abs();
        _amount.text = '$net';
        _note.text = it.note ?? '';
        final parts = it.occurredOn?.split('-');
        if (parts != null) {
          _day = DateTime(
            int.parse(parts[0]),
            int.parse(parts[1]),
            int.parse(parts[2]),
          );
        }
      });
    } else if (_isRefund) {
      setState(() => _kind = OperationKind.expenseRefund);
    }
  }

  Future<void> _submit({bool confirmNegative = false}) async {
    final amount = parseXafInput(_amount.text);
    final fee = _fee.text.trim().isEmpty ? null : parseXafInput(_fee.text);
    if (amount == null ||
        amount.isZero ||
        (_fee.text.trim().isNotEmpty && fee == null)) {
      setState(
        () => _error = 'Saisissez un montant entier de FCFA supérieur à 0.',
      );
      return;
    }
    if (_walletId == null) {
      setState(() => _error = 'Choisissez un portefeuille.');
      return;
    }
    final note = _note.text.trim().isEmpty ? null : _note.text;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final owner = await ref.read(operationsOwnerProvider.future);
      final s = ref.read(operationsServiceProvider);
      final at = _occurredAt();
      if (_isCorrection) {
        await s.correct(
          ownerId: owner,
          idempotencyKey: _key,
          transactionId: widget.correctId!,
          walletId: _walletId!,
          amount: amount,
          occurredAt: at,
          categoryId: _categoryId,
          note: note,
          fee: _kind == OperationKind.expense ? fee : null,
          confirmNegativeBalance: confirmNegative,
        );
      } else if (_isRefund) {
        await s.recordRefund(
          ownerId: owner,
          idempotencyKey: _key,
          expenseTransactionId: widget.refundOf!,
          walletId: _walletId!,
          amount: amount,
          occurredAt: at,
          note: note,
        );
      } else if (_kind == OperationKind.income) {
        await s.recordIncome(
          ownerId: owner,
          idempotencyKey: _key,
          walletId: _walletId!,
          amount: amount,
          occurredAt: at,
          categoryId: _categoryId,
          note: note,
        );
      } else {
        await s.recordExpense(
          ownerId: owner,
          idempotencyKey: _key,
          walletId: _walletId!,
          amount: amount,
          occurredAt: at,
          categoryId: _categoryId,
          note: note,
          fee: fee,
          confirmNegativeBalance: confirmNegative,
        );
      }
      refreshWallets(ref);
      ref.invalidate(operationDetailProvider);
      if (!mounted) return;
      popWithMessage(context, 'Opération enregistrée.');
    } on OperationException catch (e) {
      if (!mounted) return;
      if (e.code == OperationErrorCode.negativeBalanceConfirmationRequired) {
        setState(() => _busy = false);
        final ok = await confirmDialog(
          context,
          title: 'Le solde deviendra négatif',
          message:
              'Une dépense réellement effectuée est toujours enregistrée, mais '
              'un rapprochement vous sera demandé. Aucune correction ne sera '
              'faite automatiquement.',
          confirmLabel: 'Confirmer la dépense',
        );
        if (ok) await _submit(confirmNegative: true);
        return;
      }
      setState(() => _error = operationErrorMessage(e));
    } on Exception catch (e) {
      if (mounted) setState(() => _error = operationErrorMessage(e));
    } finally {
      if (mounted && _busy) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _prefill());
    final wallets =
        ref.watch(activeWalletsProvider).value ?? const <WalletSummary>[];
    final categories =
        ref.watch(categoriesProvider).value ?? const <Category>[];
    final kindForCategory = _kind == OperationKind.income
        ? CategoryKind.income
        : CategoryKind.expense;
    final usable = [
      for (final c in categories)
        if (c.kind == kindForCategory && (!c.archived || c.id == _categoryId))
          c,
    ];
    final title = _isCorrection
        ? 'Corriger l\'opération'
        : _isRefund
        ? 'Remboursement de dépense'
        : 'Nouvelle opération';
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (!_isRefund && !_isCorrection)
            SegmentedButton<OperationKind>(
              segments: const [
                ButtonSegment(
                  value: OperationKind.expense,
                  label: Text('Dépense'),
                ),
                ButtonSegment(
                  value: OperationKind.income,
                  label: Text('Revenu'),
                ),
              ],
              selected: {_kind},
              onSelectionChanged: (s) => setState(() {
                _kind = s.first;
                _categoryId = null;
              }),
            ),
          if (_isRefund)
            const Text(
              'Le remboursement diminue la dépense d\'origine. Ce n\'est pas un '
              'revenu : il n\'entre ni dans la répartition ni dans la dîme.',
            ),
          if (_isCorrection)
            const Text(
              'L\'opération d\'origine sera annulée par une contre-passation et '
              'remplacée par celle-ci ; les deux restent visibles.',
            ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: const Key('op-wallet'),
            isExpanded: true,
            initialValue: wallets.any((s) => s.wallet.id == _walletId)
                ? _walletId
                : null,
            decoration: const InputDecoration(labelText: 'Portefeuille'),
            items: [
              for (final s in wallets)
                DropdownMenuItem(
                  value: s.wallet.id,
                  child: Text(s.wallet.label),
                ),
            ],
            onChanged: (v) => setState(() => _walletId = v),
          ),
          TextField(
            key: const Key('op-amount'),
            controller: _amount,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Montant',
              suffixText: 'FCFA',
            ),
          ),
          if (_kind == OperationKind.expense && !_isRefund)
            TextField(
              key: const Key('op-fee'),
              controller: _fee,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Frais (facultatif, non remboursables)',
                suffixText: 'FCFA',
              ),
            ),
          if (!_isRefund &&
              !(_isCorrection && _kind == OperationKind.expenseRefund))
            DropdownButtonFormField<String?>(
              key: const Key('op-category'),
              isExpanded: true,
              initialValue: usable.any((c) => c.id == _categoryId)
                  ? _categoryId
                  : null,
              decoration: const InputDecoration(labelText: 'Catégorie'),
              items: [
                const DropdownMenuItem(child: Text('Non classée')),
                for (final c in usable)
                  DropdownMenuItem(value: c.id, child: Text(c.label)),
              ],
              onChanged: (v) => setState(() => _categoryId = v),
            ),
          ListTile(
            key: const Key('op-date'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event),
            title: const Text('Date réelle de l\'opération'),
            subtitle: Text(
              '${_day.day.toString().padLeft(2, '0')}/'
              '${_day.month.toString().padLeft(2, '0')}/${_day.year}',
            ),
            trailing: const Icon(Icons.edit_calendar),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _day,
                firstDate: DateTime(2000),
                lastDate: DateTime.now(),
                helpText: 'Date réelle (pas de date future)',
              );
              if (picked != null) {
                setState(() {
                  _day = picked;
                  _fixedOccurredAt = null;
                });
              }
            },
          ),
          TextField(
            key: const Key('op-note'),
            controller: _note,
            maxLength: 280,
            minLines: 1,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Note (facultative)'),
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
