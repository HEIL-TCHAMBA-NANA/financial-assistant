import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/transactions/domain/category.dart';
import 'package:financial_assistant/features/transactions/presentation/messages.dart';
import 'package:financial_assistant/features/transactions/presentation/operations_providers.dart';

/// Catégories personnalisables (US-035) : ajout, renommage, archivage.
/// L'archivage conserve l'historique.
class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  static String _key() => 'ui-${const SecureUuidGenerator().newId()}';

  Future<String?> _askLabel(
    BuildContext context,
    String title,
    String initial,
  ) => showDialog<String>(
    context: context,
    builder: (context) => _LabelDialog(title: title, initial: initial),
  );

  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function(String owner) action,
  ) async {
    try {
      final owner = await ref.read(operationsOwnerProvider.future);
      await action(owner);
      ref.invalidate(categoriesProvider);
    } on Exception catch (e) {
      if (context.mounted) showMessage(context, operationErrorMessage(e));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);
    final s = ref.read(operationsServiceProvider);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Catégories'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Dépenses'),
              Tab(text: 'Revenus'),
            ],
          ),
        ),
        body: categories.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text(operationErrorMessage(e))),
          data: (list) => TabBarView(
            children: [
              for (final kind in [CategoryKind.expense, CategoryKind.income])
                ListView(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.add),
                      title: const Text('Ajouter une catégorie'),
                      onTap: () async {
                        final label = await _askLabel(
                          context,
                          'Nouvelle catégorie',
                          '',
                        );
                        if (label == null || !context.mounted) {
                          return;
                        }
                        await _run(
                          context,
                          ref,
                          (o) => s.addCategory(
                            ownerId: o,
                            idempotencyKey: _key(),
                            kind: kind,
                            label: label,
                          ),
                        );
                      },
                    ),
                    for (final c in list.where((c) => c.kind == kind))
                      ListTile(
                        title: Text(
                          c.label,
                          style: c.archived
                              ? const TextStyle(color: Colors.grey)
                              : null,
                        ),
                        subtitle: c.archived
                            ? const Text('Archivée — historique conservé')
                            : c.essential
                            ? const Text('Dépense essentielle')
                            : null,
                        trailing: c.archived
                            ? null
                            : PopupMenuButton<String>(
                                onSelected: (v) async {
                                  if (v == 'rename') {
                                    final label = await _askLabel(
                                      context,
                                      'Renommer',
                                      c.label,
                                    );
                                    if (label == null || !context.mounted) {
                                      return;
                                    }
                                    await _run(
                                      context,
                                      ref,
                                      (o) => s.renameCategory(
                                        ownerId: o,
                                        idempotencyKey: _key(),
                                        categoryId: c.id,
                                        label: label,
                                      ),
                                    );
                                  } else if (v == 'essential') {
                                    await _run(
                                      context,
                                      ref,
                                      (o) => s.setCategoryEssential(
                                        ownerId: o,
                                        idempotencyKey: _key(),
                                        categoryId: c.id,
                                        essential: !c.essential,
                                      ),
                                    );
                                  } else {
                                    await _run(
                                      context,
                                      ref,
                                      (o) => s.archiveCategory(
                                        ownerId: o,
                                        idempotencyKey: _key(),
                                        categoryId: c.id,
                                      ),
                                    );
                                  }
                                },
                                itemBuilder: (context) => [
                                  if (c.kind == CategoryKind.expense)
                                    PopupMenuItem(
                                      value: 'essential',
                                      child: Text(
                                        c.essential
                                            ? 'Marquer non essentielle'
                                            : 'Marquer essentielle',
                                      ),
                                    ),
                                  const PopupMenuItem(
                                    value: 'rename',
                                    child: Text('Renommer'),
                                  ),
                                  const PopupMenuItem(
                                    value: 'archive',
                                    child: Text('Archiver'),
                                  ),
                                ],
                              ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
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
  late final _c = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      key: const Key('category-label'),
      controller: _c,
      autofocus: true,
      maxLength: 60,
      decoration: const InputDecoration(labelText: 'Nom'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Annuler'),
      ),
      FilledButton(
        onPressed: () => Navigator.of(context).pop(_c.text),
        child: const Text('Enregistrer'),
      ),
    ],
  );
}
