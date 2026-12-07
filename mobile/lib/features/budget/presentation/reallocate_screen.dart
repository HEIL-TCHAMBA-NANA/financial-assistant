import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/budget/application/budget_service.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/budget/presentation/budget_providers.dart';
import 'package:financial_assistant/features/budget/presentation/messages.dart';

/// Valeur de liste pour la position non affectée (les identifiants
/// d'enveloppe sont des UUID : aucune collision possible).
const _unassigned = '__unassigned__';

/// Réaffectation dans un portefeuille, entre deux positions (US-148 :
/// initialisation des affectations existantes ; ADR-028 : couverture d'un
/// déficit). Aucun effet comptable.
class ReallocateScreen extends ConsumerStatefulWidget {
  const ReallocateScreen({super.key});

  @override
  ConsumerState<ReallocateScreen> createState() => _ReallocateState();
}

class _ReallocateState extends ConsumerState<ReallocateScreen> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  final _key = 'ui-${const SecureUuidGenerator().newId()}';
  String? _walletId;
  String _from = _unassigned;
  String? _to;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  String? _id(String v) => v == _unassigned ? null : v;

  BigInt _position(BudgetOverview o, String v) {
    if (_walletId == null) return BigInt.zero;
    final m = v == _unassigned
        ? o.unassigned[_walletId]
        : o.envelopes
              .where((b) => b.envelope.id == v)
              .firstOrNull
              ?.byWallet[_walletId];
    return m?.minor ?? BigInt.zero;
  }

  Future<void> _submit({String? derogationReason}) async {
    final amount = parseXafInput(_amount.text);
    if (amount == null || amount.isZero) {
      setState(
        () => _error = 'Saisissez un montant entier de FCFA supérieur à 0.',
      );
      return;
    }
    if (_walletId == null || _to == null) {
      setState(() => _error = 'Choisissez le portefeuille et la destination.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final owner = await ref.read(ownerProvider.future);
      await ref
          .read(budgetServiceProvider)
          .reallocate(
            ownerId: owner,
            idempotencyKey: _key,
            walletId: _walletId!,
            fromEnvelopeId: _id(_from),
            toEnvelopeId: _id(_to!),
            amount: amount,
            note: _note.text.trim().isEmpty ? null : _note.text,
            derogationReason: derogationReason,
          );
      refreshBudget(ref);
      if (mounted) popWithMessage(context, 'Réaffectation enregistrée.');
    } on BudgetException catch (e) {
      if (!mounted) return;
      if (e.code == BudgetErrorCode.derogationRequired &&
          derogationReason == null) {
        setState(() => _busy = false);
        final reason = await askDerogationReason(context);
        if (reason != null) await _submit(derogationReason: reason);
        return;
      }
      setState(() => _error = budgetErrorMessage(e));
    } on Exception catch (e) {
      if (mounted) setState(() => _error = budgetErrorMessage(e));
    } finally {
      if (mounted && _busy) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = ref.watch(budgetOverviewProvider).value;
    if (o == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final wallets = [
      for (final w in o.wallets.values)
        if (!w.archived) w,
    ];
    final positions = <(String, String)>[
      (_unassigned, 'Non affecté'),
      for (final b in o.envelopes)
        if (!b.envelope.archived)
          (
            b.envelope.id,
            b.envelope.isMain
                ? b.envelope.label
                : 'Savings › ${b.envelope.label}',
          ),
    ];
    DropdownMenuItem<String> item((String, String) p) => DropdownMenuItem(
      value: p.$1,
      child: Text('${p.$2} (${formatXaf(_position(o, p.$1))})'),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Réaffecter')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Déplace de l\'argent d\'une position à une autre dans un même '
            'portefeuille. Le solde du portefeuille ne change pas.',
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: const Key('realloc-wallet'),
            isExpanded: true,
            initialValue: _walletId,
            decoration: const InputDecoration(labelText: 'Portefeuille'),
            items: [
              for (final w in wallets)
                DropdownMenuItem(value: w.id, child: Text(w.label)),
            ],
            onChanged: (v) => setState(() => _walletId = v),
          ),
          DropdownButtonFormField<String>(
            key: ValueKey('realloc-from-$_walletId'),
            isExpanded: true,
            initialValue: _from,
            decoration: const InputDecoration(labelText: 'Depuis'),
            items: [for (final p in positions) item(p)],
            onChanged: (v) => setState(() => _from = v ?? _from),
          ),
          DropdownButtonFormField<String>(
            key: ValueKey('realloc-to-$_walletId'),
            isExpanded: true,
            initialValue: _to,
            decoration: const InputDecoration(labelText: 'Vers'),
            items: [for (final p in positions) item(p)],
            onChanged: (v) => setState(() => _to = v),
          ),
          TextField(
            key: const Key('realloc-amount'),
            controller: _amount,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Montant',
              suffixText: 'FCFA',
            ),
          ),
          TextField(
            key: const Key('realloc-note'),
            controller: _note,
            maxLength: 280,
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
            key: const Key('realloc-submit'),
            onPressed: _busy ? null : _submit,
            child: Text(_busy ? 'Enregistrement…' : 'Enregistrer'),
          ),
        ],
      ),
    );
  }
}
