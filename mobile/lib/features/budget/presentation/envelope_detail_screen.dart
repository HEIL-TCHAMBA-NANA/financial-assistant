import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/budget/application/budget_service.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/budget/presentation/budget_providers.dart';
import 'package:financial_assistant/features/budget/presentation/messages.dart';

/// Détail d'une enveloppe : position par portefeuille, renommage,
/// sous-enveloppes de Savings (US-042, RM-018).
class EnvelopeDetailScreen extends ConsumerWidget {
  const EnvelopeDetailScreen({required this.envelopeId, super.key});

  final String envelopeId;

  String _newKey() => 'ui-${const SecureUuidGenerator().newId()}';

  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function(BudgetService s, String owner) action,
    String done,
  ) async {
    try {
      final owner = await ref.read(ownerProvider.future);
      await action(ref.read(budgetServiceProvider), owner);
      refreshBudget(ref);
      if (context.mounted) showMessage(context, done);
    } on Exception catch (e) {
      if (context.mounted) showMessage(context, budgetErrorMessage(e));
    }
  }

  Future<String?> _askLabel(BuildContext context, String title, String init) =>
      showDialog<String>(
        context: context,
        builder: (_) => _LabelDialog(title: title, initial: init),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(budgetOverviewProvider);
    return overview.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(budgetErrorMessage(e))),
      ),
      data: (o) {
        final b = o.envelopes
            .where((b) => b.envelope.id == envelopeId)
            .firstOrNull;
        if (b == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Enveloppe introuvable.')),
          );
        }
        final e = b.envelope;
        final subs = [
          for (final s in o.envelopes)
            if (s.envelope.parentId == e.id) s,
        ];
        final theme = Theme.of(context);
        return Scaffold(
          appBar: AppBar(
            title: Text(e.label),
            actions: [
              IconButton(
                key: const Key('rename-envelope'),
                tooltip: 'Renommer',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () async {
                  final label = await _askLabel(context, 'Renommer', e.label);
                  if (label == null || !context.mounted) return;
                  await _run(
                    context,
                    ref,
                    (s, owner) => s.renameEnvelope(
                      ownerId: owner,
                      idempotencyKey: _newKey(),
                      envelopeId: e.id,
                      label: label,
                    ),
                    'Enveloppe renommée.',
                  );
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              ListTile(
                title: const Text('Total'),
                subtitle: e.code == EnvelopeCode.savings
                    ? Text(
                        'Position propre de Savings (non subdivisée)',
                        style: theme.textTheme.bodySmall,
                      )
                    : null,
                trailing: AmountText(
                  b.total.minor,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              if (e.code == EnvelopeCode.savings)
                ListTile(
                  dense: true,
                  title: const Text('Savings, sous-enveloppes comprises'),
                  trailing: AmountText(o.savingsTotal.minor),
                ),
              const Divider(),
              ListTile(
                title: Text(
                  'Par portefeuille',
                  style: theme.textTheme.labelLarge,
                ),
              ),
              if (b.byWallet.isEmpty)
                const ListTile(
                  title: Text('Aucun montant dans cette enveloppe.'),
                ),
              for (final MapEntry(:key, :value) in b.byWallet.entries)
                ListTile(
                  title: Text(o.wallets[key]?.label ?? key),
                  trailing: AmountText(value.minor),
                ),
              if (e.code == EnvelopeCode.savings) ...[
                const Divider(),
                ListTile(
                  title: Text(
                    'Sous-enveloppes',
                    style: theme.textTheme.labelLarge,
                  ),
                  trailing: TextButton.icon(
                    key: const Key('add-sub-envelope'),
                    icon: const Icon(Icons.add),
                    label: const Text('Ajouter'),
                    onPressed: () async {
                      final label = await _askLabel(
                        context,
                        'Nouvelle sous-enveloppe',
                        '',
                      );
                      if (label == null || !context.mounted) return;
                      await _run(
                        context,
                        ref,
                        (s, owner) => s.addSavingsSubEnvelope(
                          ownerId: owner,
                          idempotencyKey: _newKey(),
                          label: label,
                        ),
                        'Sous-enveloppe ajoutée.',
                      );
                    },
                  ),
                ),
                for (final s in subs)
                  ListTile(
                    contentPadding: const EdgeInsets.only(left: 32, right: 16),
                    title: Text(
                      s.envelope.archived
                          ? '${s.envelope.label} (archivée)'
                          : s.envelope.label,
                    ),
                    subtitle: AmountText(s.total.minor),
                    trailing: s.envelope.archived
                        ? TextButton(
                            onPressed: () => _run(
                              context,
                              ref,
                              (svc, owner) => svc.reactivateSubEnvelope(
                                ownerId: owner,
                                idempotencyKey: _newKey(),
                                envelopeId: s.envelope.id,
                              ),
                              'Sous-enveloppe réactivée.',
                            ),
                            child: const Text('Réactiver'),
                          )
                        : TextButton(
                            key: Key('archive-${s.envelope.label}'),
                            onPressed: () => _run(
                              context,
                              ref,
                              (svc, owner) => svc.archiveSubEnvelope(
                                ownerId: owner,
                                idempotencyKey: _newKey(),
                                envelopeId: s.envelope.id,
                              ),
                              'Sous-enveloppe archivée.',
                            ),
                            child: const Text('Archiver'),
                          ),
                  ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Une sous-enveloppe ne s\'archive que vide : aucun montant '
                    'n\'est jamais masqué.',
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _LabelDialog extends StatefulWidget {
  const _LabelDialog({required this.title, required this.initial});

  final String title;
  final String initial;

  @override
  State<_LabelDialog> createState() => _LabelDialogState();
}

class _LabelDialogState extends State<_LabelDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      key: const Key('envelope-label'),
      controller: _controller,
      autofocus: true,
      maxLength: BudgetService.maxLabelChars,
      decoration: const InputDecoration(labelText: 'Nom'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Annuler'),
      ),
      FilledButton(
        onPressed: () => Navigator.of(context).pop(_controller.text),
        child: const Text('Enregistrer'),
      ),
    ],
  );
}
