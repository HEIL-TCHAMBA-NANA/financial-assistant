import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/data_revision.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/obligations/application/obligation_service.dart';
import 'package:financial_assistant/features/obligations/domain/obligation.dart';
import 'package:financial_assistant/features/obligations/presentation/messages.dart';
import 'package:financial_assistant/features/obligations/presentation/obligation_form_screen.dart';
import 'package:financial_assistant/features/obligations/presentation/obligation_providers.dart';
import 'package:financial_assistant/features/obligations/presentation/obligations_screen.dart';

/// Détail d'une dette ou d'un prêt : restant dû, échéance, opérations.
class ObligationDetailScreen extends ConsumerStatefulWidget {
  const ObligationDetailScreen({required this.obligationId, super.key});

  final String obligationId;

  @override
  ConsumerState<ObligationDetailScreen> createState() => _DetailState();
}

class _DetailState extends ConsumerState<ObligationDetailScreen> {
  bool _busy = false;

  Future<void> _run(
    Future<void> Function(ObligationService s, String owner, String key) action,
    String done,
  ) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action(
        ref.read(obligationServiceProvider),
        await ref.read(ownerProvider.future),
        'ui-${const SecureUuidGenerator().newId()}',
      );
      if (!mounted) return;
      ref.read(dataRevisionProvider.notifier).bump();
      showMessage(context, done);
    } on Exception catch (e) {
      if (mounted) showMessage(context, obligationErrorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _rename(Obligation o) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => TextPromptDialog(
        title: 'Renommer',
        label: 'Personne ou organisme',
        helper: 'Le nom change dans toutes ses dettes et tous ses prêts.',
        initialText: o.counterparty.label,
        maxLength: 60,
        singleLine: true,
      ),
    );
    if (name == null || !mounted) return;
    await _run(
      (s, owner, key) => s.renameCounterparty(
        ownerId: owner,
        idempotencyKey: key,
        counterpartyId: o.counterparty.id,
        label: name,
      ),
      'Nom modifié.',
    );
  }

  Future<void> _setDue(Obligation o, {required bool remove}) async {
    final day = remove ? null : await pickDueDate(context, o.dueOn);
    if ((day == null && !remove) || !mounted) return;
    await _run(
      (s, owner, key) => s.setDueOn(
        ownerId: owner,
        idempotencyKey: key,
        obligationId: o.id,
        dueOn: day,
      ),
      remove ? 'Échéance retirée.' : 'Échéance enregistrée.',
    );
  }

  Future<void> _writeOff(Obligation o) async {
    final ok = await confirmDialog(
      context,
      title: 'Passer ce prêt en perte ?',
      message:
          'Les ${formatMoney(o.remaining)} restants ne seront plus attendus. '
          'Votre argent réel ne change pas : il est déjà sorti. Vous pourrez '
          'annuler cette décision.',
      confirmLabel: 'Passer en perte',
    );
    if (!ok || !mounted) return;
    await _run(
      (s, owner, key) => s.writeOff(
        ownerId: owner,
        idempotencyKey: key,
        obligationId: o.id,
        occurredAt: DateTime.now().toUtc(),
      ),
      'Prêt passé en perte.',
    );
  }

  Future<void> _cancel(Obligation o, ObligationOperation op) async {
    final ok = await confirmDialog(
      context,
      title: 'Annuler cette opération ?',
      message:
          'Une contre-passation neutralisera son effet. L\'opération reste '
          'visible, marquée « annulée ».',
      confirmLabel: 'Annuler l\'opération',
    );
    if (!ok || !mounted) return;
    await _run(
      (s, owner, key) => s.cancelOperation(
        ownerId: owner,
        idempotencyKey: key,
        obligationId: o.id,
        transactionId: op.transactionId,
      ),
      'Opération annulée.',
    );
  }

  static String _operationText(Obligation o, ObligationOperation op) =>
      switch (op.role) {
        ObligationRole.origin =>
          o.kind == ObligationKind.debt ? 'Argent emprunté' : 'Argent prêté',
        ObligationRole.payment => 'Remboursement',
        ObligationRole.writeOff => 'Passage en perte',
      };

  @override
  Widget build(BuildContext context) {
    final report = ref.watch(obligationReportProvider);
    final o = report.value?.items
        .where((x) => x.id == widget.obligationId)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: Text(o?.counterparty.label ?? 'Dette ou prêt'),
        actions: [
          if (o != null)
            IconButton(
              key: const Key('obl-rename'),
              tooltip: 'Renommer',
              icon: const Icon(Icons.edit_outlined),
              onPressed: _busy ? null : () => _rename(o),
            ),
        ],
      ),
      body: report.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(obligationErrorMessage(e))),
        data: (r) => o == null
            ? const Center(child: Text('Dette ou prêt introuvable.'))
            : _body(r, o),
      ),
    );
  }

  Widget _body(ObligationReport r, Obligation o) {
    final debt = o.kind == ObligationKind.debt;
    Widget row(String label, String value, {Key? key}) => ListTile(
      key: key,
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      trailing: Text(value),
    );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          debt ? 'Je dois encore' : 'On me doit encore',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        Text(
          formatMoney(o.remaining),
          key: const Key('obl-remaining'),
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        row(
          debt ? 'Montant emprunté' : 'Montant prêté',
          formatMoney(o.initial),
        ),
        row('Déjà remboursé', formatXaf(o.repaid)),
        ListTile(
          key: const Key('obl-due'),
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: Text(statusText(o, r.today)),
          trailing: !o.isOpen
              ? null
              : o.dueOn == null
              ? const Icon(Icons.edit_calendar)
              : IconButton(
                  tooltip: 'Retirer l\'échéance',
                  icon: const Icon(Icons.clear),
                  onPressed: _busy ? null : () => _setDue(o, remove: true),
                ),
          onTap: !o.isOpen || _busy ? null : () => _setDue(o, remove: false),
        ),
        if (o.note != null) Text('Note : ${o.note}'),
        const SizedBox(height: 12),
        if (o.isOpen)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(
                key: const Key('obl-pay'),
                onPressed: _busy
                    ? null
                    : () => context.push('/obligations/${o.id}/pay'),
                child: Text(debt ? 'Rembourser' : 'Remboursement reçu'),
              ),
              if (!debt)
                OutlinedButton(
                  key: const Key('obl-write-off'),
                  onPressed: _busy ? null : () => _writeOff(o),
                  child: const Text('Passer en perte'),
                ),
            ],
          ),
        const Divider(height: 32),
        Text('Opérations', style: Theme.of(context).textTheme.titleMedium),
        for (final op in o.operations)
          ListTile(
            key: Key('operation-${op.transactionId}'),
            contentPadding: EdgeInsets.zero,
            title: Text(
              _operationText(o, op),
              style: op.cancelled
                  ? const TextStyle(decoration: TextDecoration.lineThrough)
                  : null,
            ),
            subtitle: Text(
              [
                shortDay(op.date),
                formatMoney(op.principal),
                if (op.charges.isPositive)
                  '+ ${formatMoney(op.charges)} de frais',
                if (op.cancelled) 'annulée',
              ].join(' · '),
            ),
            trailing:
                op.cancelled ||
                    (op.role == ObligationRole.origin && o.hasActiveFollowUp)
                ? null
                : IconButton(
                    tooltip: 'Annuler l\'opération',
                    icon: const Icon(Icons.undo),
                    onPressed: _busy ? null : () => _cancel(o, op),
                  ),
          ),
      ],
    );
  }
}
