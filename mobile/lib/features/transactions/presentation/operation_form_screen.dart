import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/time/civil_time_zone.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/accounting/domain/transaction_kind.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/transactions/domain/category.dart';
import 'package:financial_assistant/features/transactions/domain/operation.dart';
import 'package:financial_assistant/features/transactions/presentation/messages.dart';
import 'package:financial_assistant/features/transactions/presentation/operations_providers.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

/// Formulaire d'opération : nouveau revenu ou dépense, remboursement d'une
/// dépense, ou correction (US-032 à US-036, US-039). La date réelle se
/// choisit ; la date de saisie est toujours l'horloge de l'appareil.
class OperationFormScreen extends ConsumerStatefulWidget {
  const OperationFormScreen({
    super.key,
    this.refundOf,
    this.feeRefundOf,
    this.correctId,
    this.draft = const {},
  });

  /// Dépense à rembourser.
  final String? refundOf;

  /// Opération dont les frais sont à rembourser (ADR-101).
  final String? feeRefundOf;

  /// Nouvelle dépense préremplie : amount, envelope, category, note. Rien
  /// n'est enregistré sans validation.
  final Map<String, String> draft;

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

  /// Enveloppe choisie : dépense (Personal Usage par défaut, H-2), revenu
  /// affecté (H-1) ; en correction, `null` garde l'affectation d'origine.
  String? _envelopeId;

  /// Revenu : affecté entièrement à une enveloppe plutôt que réparti.
  bool _earmarked = false;
  DateTime _day = DateTime.now();
  DateTime? _fixedOccurredAt;
  bool _busy = false;
  bool _prefilled = false;
  String? _error;

  bool get _isFeeRefund => widget.feeRefundOf != null;
  bool get _isRefund => widget.refundOf != null || _isFeeRefund;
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

  /// Propose le portefeuille de la dernière opération, ou le seul actif
  /// (ADR-100). Un choix déjà fait n'est jamais remplacé.
  Future<void> _suggestWallet() async {
    final wallets = await ref.read(walletChoicesProvider.future);
    final owner = await ref.read(operationsOwnerProvider.future);
    final last = await ref
        .read(operationsServiceProvider)
        .history(
          owner,
          filter: const HistoryFilter(
            kinds: {TransactionKind.expense, TransactionKind.income},
          ),
          limit: 1,
        );
    final id = last.items.firstOrNull?.movements.firstOrNull?.walletId;
    final wallet =
        wallets.where((w) => w.id == id).firstOrNull ??
        (wallets.length == 1 ? wallets.single : null);
    if (mounted && _walletId == null && wallet != null) {
      setState(() => _walletId = wallet.id);
    }
  }

  /// Remboursement : propose le portefeuille qui avait payé, s'il est
  /// encore actif.
  Future<void> _suggestOriginWallet(String originId) async {
    final wallets = await ref.read(walletChoicesProvider.future);
    final origin = await ref.read(operationDetailProvider(originId).future);
    final paid = origin.item.movements
        .where((m) => m.amount.minor < 0)
        .firstOrNull
        ?.walletId;
    if (mounted && _walletId == null && wallets.any((w) => w.id == paid)) {
      setState(() => _walletId = paid);
    }
  }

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
      await _suggestOriginWallet(widget.refundOf ?? widget.feeRefundOf!);
    } else if (widget.draft.isNotEmpty) {
      final d = widget.draft;
      setState(() {
        _amount.text = d['amount'] ?? '';
        _note.text = d['note'] ?? '';
        _envelopeId = d['envelope'];
        _categoryId = d['category'];
      });
    }
    if (!_isCorrection && !_isRefund) await _suggestWallet();
  }

  Future<void> _submit({
    bool confirmNegative = false,
    String? derogationReason,
  }) async {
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
      final envelopeId = _kind == OperationKind.income && !_earmarked
          ? null
          : _envelopeId;
      if (_kind == OperationKind.income &&
          _earmarked &&
          envelopeId == null &&
          !_isCorrection) {
        setState(() {
          _busy = false;
          _error = 'Choisissez l\'enveloppe des fonds affectés.';
        });
        return;
      }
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
          envelopeId: _kind == OperationKind.expenseRefund ? null : envelopeId,
          derogationReason: derogationReason,
        );
      } else if (_isFeeRefund) {
        await s.recordFeeRefund(
          ownerId: owner,
          idempotencyKey: _key,
          originalTransactionId: widget.feeRefundOf!,
          walletId: _walletId!,
          amount: amount,
          occurredAt: at,
          note: note,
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
          earmarkedEnvelopeId: envelopeId,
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
          envelopeId: envelopeId,
          derogationReason: derogationReason,
        );
      }
      refreshAll(ref);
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
        if (ok) {
          await _submit(
            confirmNegative: true,
            derogationReason: derogationReason,
          );
        }
        return;
      }
      setState(() => _error = operationErrorMessage(e));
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
      setState(() => _error = operationErrorMessage(e));
    } on Exception catch (e) {
      if (mounted) setState(() => _error = operationErrorMessage(e));
    } finally {
      if (mounted && _busy) setState(() => _busy = false);
    }
  }

  /// Champ « Enveloppe » (plan V0.2 lot 1, §3 et §6). Un remboursement suit
  /// toujours l'enveloppe de la dépense : pas de choix.
  List<Widget> _envelopeFields(List<Envelope> envelopes) {
    if (_isRefund || _kind == OperationKind.expenseRefund) return const [];
    final isIncome = _kind == OperationKind.income;
    String name(Envelope e) => e.isMain ? e.label : 'Savings › ${e.label}';
    final personalUsage = envelopes
        .where((e) => e.code == EnvelopeCode.personalUsage)
        .firstOrNull;
    final dropdown = DropdownButtonFormField<String?>(
      key: const Key('op-envelope'),
      isExpanded: true,
      initialValue: envelopes.any((e) => e.id == _envelopeId)
          ? _envelopeId
          : null,
      decoration: const InputDecoration(labelText: 'Enveloppe'),
      items: [
        DropdownMenuItem(
          child: Text(
            _isCorrection
                ? 'Comme l\'opération d\'origine'
                : isIncome
                ? 'Choisir une enveloppe'
                : '${personalUsage?.label ?? 'Personal Usage'} (par défaut)',
          ),
        ),
        for (final e in envelopes)
          DropdownMenuItem(value: e.id, child: Text(name(e))),
      ],
      onChanged: (v) => setState(() => _envelopeId = v),
    );
    if (!isIncome) return [dropdown];
    return [
      const SizedBox(height: 12),
      SegmentedButton<bool>(
        key: const Key('op-income-mode'),
        segments: const [
          ButtonSegment(value: false, label: Text('Répartition standard')),
          ButtonSegment(value: true, label: Text('Fonds affectés')),
        ],
        selected: {_earmarked},
        onSelectionChanged: (s) => setState(() {
          _earmarked = s.first;
          if (!_earmarked) _envelopeId = null;
        }),
      ),
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          _earmarked
              ? 'Don destiné à un usage précis : tout le montant va à '
                    'l\'enveloppe choisie, sans répartition.'
              : _isCorrection
              ? 'Le revenu corrigé garde l\'affectation de l\'origine.'
              : 'Le revenu est réparti selon la politique en vigueur.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
      if (_earmarked) dropdown,
    ];
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _prefill());
    final choices = ref.watch(walletChoicesProvider).value;
    final wallets = choices ?? const <Wallet>[];
    final categories =
        ref.watch(categoriesProvider).value ?? const <Category>[];
    final envelopes =
        ref.watch(envelopeChoicesProvider).value ?? const <Envelope>[];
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
        : _isFeeRefund
        ? 'Remboursement de frais'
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
                _envelopeId = null;
                _earmarked = false;
              }),
            ),
          if (_isRefund)
            Text(
              'Le remboursement diminue ${_isFeeRefund ? 'les frais' : 'la dépense'} '
              'd\'origine. Ce n\'est pas un revenu : il n\'entre ni dans la répartition ni dans la dîme.',
            ),
          if (_isCorrection)
            const Text(
              'L\'opération d\'origine sera annulée par une contre-passation et '
              'remplacée par celle-ci ; les deux restent visibles.',
            ),
          const SizedBox(height: 12),
          if (choices != null && choices.isEmpty)
            ListTile(
              key: const Key('op-no-wallet'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.info_outline),
              title: const Text('Créez d\'abord un portefeuille'),
              subtitle: const Text('Caisse, Mobile Money ou carte prépayée.'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/wallets/new'),
            ),
          DropdownButtonFormField<String>(
            key: const Key('op-wallet'),
            isExpanded: true,
            initialValue: wallets.any((w) => w.id == _walletId)
                ? _walletId
                : null,
            decoration: const InputDecoration(labelText: 'Portefeuille'),
            items: [
              for (final w in wallets)
                DropdownMenuItem(value: w.id, child: Text(w.label)),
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
                labelText: 'Frais (facultatif)',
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
          ..._envelopeFields(envelopes),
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
