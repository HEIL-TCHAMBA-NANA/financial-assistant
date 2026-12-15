import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/backup/backup_providers.dart';

/// Bandeau de l'accueil quand aucune sauvegarde n'a été faite depuis plus
/// de 7 jours (MNT-005). Rien d'autre : ni notification, ni permission.
class BackupReminderBanner extends ConsumerWidget {
  const BackupReminderBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final due = ref.watch(backupReminderProvider).value ?? false;
    if (!due) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Material(
      key: const Key('backup-reminder'),
      color: scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Row(
          children: [
            Icon(Icons.backup_outlined, color: scheme.onSecondaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Aucune sauvegarde depuis plus de 7 jours.',
                style: TextStyle(color: scheme.onSecondaryContainer),
              ),
            ),
            TextButton(
              onPressed: () => context.push('/settings'),
              child: const Text('Sauvegarder'),
            ),
          ],
        ),
      ),
    );
  }
}
