import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/backup/backup_messages.dart';
import 'package:financial_assistant/core/backup/backup_providers.dart';
import 'package:financial_assistant/core/backup/recovery_copies.dart';
import 'package:financial_assistant/core/security/security_providers.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/core/ui/widgets.dart';

/// Copies de récupération (MNT-004, politique P-1, ADR-088) : consultation,
/// et suppression d'une seule copie à la fois après double confirmation
/// puis authentification.
class RecoveryCopiesScreen extends ConsumerStatefulWidget {
  const RecoveryCopiesScreen({super.key});

  @override
  ConsumerState<RecoveryCopiesScreen> createState() =>
      _RecoveryCopiesScreenState();
}

class _RecoveryCopiesScreenState extends ConsumerState<RecoveryCopiesScreen> {
  bool _busy = false;

  Future<void> _delete(RecoveryCopy copy) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _confirmAndDelete(copy);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmAndDelete(RecoveryCopy copy) async {
    final date = formatDateTime(copy.createdAt);
    final first = await confirmDialog(
      context,
      title: 'Supprimer cette copie ?',
      message:
          'Copie du $date (${formatFileSize(copy.sizeBytes)}).\n\n'
          '${copy.readable ? '' : 'Elle est illisible avec la clé de ce '
                    'téléphone, ou endommagée.\n\n'}'
          'Faites d\'abord une sauvegarde (Réglages → Créer une sauvegarde) '
          'et copiez-la hors du téléphone. Vos données actuelles ne sont pas '
          'concernées.',
      confirmLabel: 'Continuer',
    );
    if (!first || !mounted) return;
    final second = await confirmDialog(
      context,
      title: 'Suppression définitive',
      message:
          'La copie du $date sera effacée de ce téléphone. Cette action ne '
          'peut pas être annulée.',
      confirmLabel: 'Supprimer définitivement',
    );
    if (!second || !mounted) return;
    if (!await confirmIdentity(ref, 'Supprimer une copie de récupération')) {
      if (mounted) showMessage(context, 'Authentification requise.');
      return;
    }
    // Session verrouillée pendant l'authentification : rien n'est supprimé.
    if (!mounted) return;
    String message;
    try {
      await ref.read(recoveryCopyStoreProvider).delete(copy.instant);
      message = 'Copie du $date supprimée.';
    } on RecoveryCopyException catch (e) {
      message = backupMessage(e.code);
    } on Exception {
      message = backupMessage('DELETE_FAILED');
    }
    if (!mounted) return;
    ref.invalidate(recoveryCopiesProvider);
    showMessage(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final copies = ref.watch(recoveryCopiesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Copies de récupération')),
      body: ListView(
        children: [
          const ListTile(
            leading: Icon(Icons.info_outline),
            subtitle: Text(
              'Quand vous restaurez une sauvegarde, les données précédentes '
              'sont mises de côté ici. Ces copies restent sur ce téléphone, '
              'chiffrées par la clé de ce téléphone : elles ne remplacent pas '
              'une sauvegarde. Rien n\'est supprimé automatiquement.',
            ),
          ),
          const Divider(),
          ...copies.when(
            loading: () => const [Center(child: CircularProgressIndicator())],
            error: (e, _) => [
              ListTile(
                leading: const Icon(Icons.error_outline),
                title: const Text('Copies non vérifiables'),
                subtitle: Text(
                  e is RecoveryCopyException
                      ? backupMessage(e.code)
                      : 'Les copies n\'ont pas pu être lues. Rien n\'a été '
                            'modifié.',
                ),
              ),
            ],
            data: (list) => list.isEmpty
                ? const [
                    ListTile(
                      title: Text('Aucune copie'),
                      subtitle: Text(
                        'Aucune restauration n\'a remplacé de données sur ce '
                        'téléphone.',
                      ),
                    ),
                  ]
                : [for (final c in list) _tile(c)],
          ),
        ],
      ),
    );
  }

  Widget _tile(RecoveryCopy c) => ListTile(
    key: Key('copy-${c.instant}'),
    leading: Icon(c.readable ? Icons.inventory_2_outlined : Icons.warning),
    title: Text('Restauration du ${formatDateTime(c.createdAt)}'),
    subtitle: Text(
      [
        '${formatFileSize(c.sizeBytes)} · '
            '${c.readable ? 'schéma v${c.schemaVersion}' : 'illisible avec la '
                      'clé de ce téléphone, ou endommagée'}',
        if (c.protected) 'Protégée : toujours conservée',
      ].join('\n'),
    ),
    trailing: c.protected
        ? const Icon(Icons.lock_outline)
        : IconButton(
            key: Key('delete-${c.instant}'),
            tooltip: 'Supprimer cette copie',
            icon: const Icon(Icons.delete_outline),
            onPressed: _busy ? null : () => _delete(c),
          ),
  );
}
