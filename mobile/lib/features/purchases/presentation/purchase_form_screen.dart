import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/data_revision.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/purchases/application/purchase_service.dart';
import 'package:financial_assistant/features/purchases/domain/purchase.dart';
import 'package:financial_assistant/features/purchases/presentation/purchase_providers.dart';

/// Saisie ou modification ([purchaseId]) d'un achat envisagé.
class PurchaseFormScreen extends ConsumerStatefulWidget {
  const PurchaseFormScreen({this.purchaseId, super.key});

  final String? purchaseId;

  @override
  ConsumerState<PurchaseFormScreen> createState() => _FormState();
}

class _FormState extends ConsumerState<PurchaseFormScreen> {
  final _label = TextEditingController();
  final _amount = TextEditingController();
  final _key = 'ui-${const SecureUuidGenerator().newId()}';
  String? _envelopeId;
  String? _categoryId;
  PurchasePriority _priority = PurchasePriority.normal;
  bool _urgent = false;
  bool _loaded = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _label.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _load(PurchaseReport r) {
    _loaded = true;
    _envelopeId = r.context.defaultEnvelopeId;
    final d = widget.purchaseId == null
        ? null
        : r.purchase(widget.purchaseId!)?.details;
    if (d == null) return;
    _label.text = d.label;
    _amount.text = '${d.amountMinor}';
    // Enveloppe ou catégorie archivée depuis : à choisir de nouveau.
    _envelopeId = r.context.envelopes
        .where((e) => e.id == d.envelopeId)
        .firstOrNull
        ?.id;
    _categoryId = r.context.categories
        .where((c) => c.id == d.categoryId)
        .firstOrNull
        ?.id;
    _priority = d.priority;
    _urgent = d.urgent;
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final details = PurchaseDetails(
      label: _label.text,
      amountMinor: parseXafInput(_amount.text)?.minor ?? 0,
      envelopeId: _envelopeId ?? '',
      categoryId: _categoryId,
      priority: _priority,
      urgent: _urgent,
    );
    try {
      final owner = await ref.read(ownerProvider.future);
      final s = ref.read(purchaseServiceProvider);
      final id = widget.purchaseId;
      if (id == null) {
        await s.create(ownerId: owner, idempotencyKey: _key, details: details);
      } else {
        await s.update(
          ownerId: owner,
          idempotencyKey: _key,
          purchaseId: id,
          details: details,
        );
      }
      ref.read(dataRevisionProvider.notifier).bump();
      if (mounted) popWithMessage(context, 'Achat envisagé enregistré.');
    } on Exception catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = purchaseErrorMessage(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ref.watch(purchaseReportProvider).value;
    if (r != null && !_loaded) _load(r);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.purchaseId == null ? 'Nouvel achat' : 'Modifier l\'achat',
        ),
      ),
      body: r == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(padding: const EdgeInsets.all(16), children: _fields(r)),
    );
  }

  List<Widget> _fields(PurchaseReport r) => [
    TextField(
      key: const Key('purchase-label'),
      controller: _label,
      maxLength: 60,
      decoration: const InputDecoration(labelText: 'Que voulez-vous acheter ?'),
    ),
    TextField(
      key: const Key('purchase-amount'),
      controller: _amount,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(
        labelText: 'Montant',
        suffixText: 'FCFA',
      ),
    ),
    DropdownButtonFormField<String>(
      key: const Key('purchase-envelope'),
      isExpanded: true,
      initialValue: _envelopeId,
      decoration: const InputDecoration(labelText: 'Payé avec l\'enveloppe'),
      items: [
        for (final e in r.context.envelopes)
          DropdownMenuItem(
            value: e.id,
            child: Text(
              '${e.label} (${formatXaf(e.balance)})',
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: (v) => setState(() => _envelopeId = v),
    ),
    DropdownButtonFormField<String?>(
      key: const Key('purchase-category'),
      isExpanded: true,
      initialValue: _categoryId,
      decoration: const InputDecoration(labelText: 'Catégorie (facultative)'),
      items: [
        const DropdownMenuItem(child: Text('Aucune')),
        for (final c in r.context.categories)
          DropdownMenuItem(
            value: c.id,
            child: Text(
              c.essential ? '${c.label} (essentiel)' : c.label,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: (v) => setState(() => _categoryId = v),
    ),
    DropdownButtonFormField<PurchasePriority>(
      key: const Key('purchase-priority'),
      isExpanded: true,
      initialValue: _priority,
      decoration: const InputDecoration(labelText: 'Priorité'),
      items: [
        for (final p in PurchasePriority.values)
          DropdownMenuItem(value: p, child: Text(purchasePriorityText(p))),
      ],
      onChanged: (v) => setState(() => _priority = v!),
    ),
    SwitchListTile(
      key: const Key('purchase-urgent'),
      contentPadding: EdgeInsets.zero,
      title: const Text('C\'est une urgence'),
      subtitle: const Text('Aucun délai de réflexion.'),
      value: _urgent,
      onChanged: (v) => setState(() => _urgent = v),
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
      key: const Key('purchase-submit'),
      onPressed: _busy ? null : _submit,
      child: const Text('Enregistrer'),
    ),
  ];
}
