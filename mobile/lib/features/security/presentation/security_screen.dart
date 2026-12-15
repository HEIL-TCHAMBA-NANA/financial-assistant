import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/backup/backup_archive.dart';
import 'package:financial_assistant/core/backup/backup_messages.dart';
import 'package:financial_assistant/core/backup/backup_providers.dart';
import 'package:financial_assistant/core/security/lock_policy.dart';
import 'package:financial_assistant/core/security/security_providers.dart';
import 'package:financial_assistant/core/ui/navigation.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/security/presentation/security_providers.dart';

/// Réglages de sécurité (ADR-081). Toute modification exige une nouvelle
/// authentification de l'appareil.
class SecurityScreen extends ConsumerWidget {
  const SecurityScreen({super.key});

  Future<void> _changeTimeout(BuildContext context, WidgetRef ref) async {
    final current = ref.read(lockTimeoutProvider);
    final picked = await showDialog<LockTimeout>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Verrouillage en arrière-plan'),
        children: [
          for (final t in LockTimeout.values)
            ListTile(
              key: Key('timeout-${t.seconds}'),
              title: Text(t.label),
              trailing: t == current ? const Icon(Icons.check) : null,
              onTap: () => Navigator.of(context).pop(t),
            ),
        ],
      ),
    );
    if (picked == null || picked == current || !context.mounted) return;
    if (!await confirmIdentity(ref, 'Modifier le délai de verrouillage')) {
      if (context.mounted) showMessage(context, 'Authentification requise.');
      return;
    }
    await ref.read(lockTimeoutProvider.notifier).change(picked);
    if (context.mounted) showMessage(context, 'Délai enregistré.');
  }

  Future<void> _backup(BuildContext context, WidgetRef ref) async {
    if (!await confirmIdentity(ref, 'Créer une sauvegarde')) {
      if (context.mounted) showMessage(context, 'Authentification requise.');
      return;
    }
    try {
      final info = await ref.read(backupServiceProvider).create();
      ref.invalidate(backupReminderProvider);
      if (!context.mounted) return;
      showMessage(
        context,
        info == null
            ? 'Sauvegarde annulée : aucun fichier enregistré.'
            : 'Sauvegarde chiffrée et vérifiée (${info.wallets} '
                  'portefeuille(s), ${info.transactions} opération(s)). '
                  'Gardez-la avec votre clé de récupération, en lieux séparés.',
      );
    } on BackupException catch (e) {
      if (context.mounted) showMessage(context, backupMessage(e.code));
    } on Exception {
      if (context.mounted) showMessage(context, backupMessage('BACKUP_FAILED'));
    }
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final ok = await confirmDialog(
      context,
      title: 'Restaurer une sauvegarde',
      message:
          'L\'application va se verrouiller. Choisissez ensuite le fichier et '
          'saisissez la clé de récupération. Les données actuelles seront '
          'mises de côté, jamais effacées.',
      confirmLabel: 'Continuer',
    );
    if (ok) ref.read(restoreRequestProvider)();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timeout = ref.watch(lockTimeoutProvider);
    final recovery = ref.watch(activeRecoveryKeyProvider);
    final recoveryStatus = recovery.when(
      data: (k) => k == null
          ? 'Pas encore créée'
          : k.confirmed
          ? 'Notée et confirmée'
          : 'Créée, non confirmée : notez-la',
      loading: () => '…',
      error: (_, _) => 'Indisponible',
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Réglages')),
      bottomNavigationBar: const AppNavigationBar(current: 3),
      body: ListView(
        children: [
          const FictitiousDataBanner(),
          ListTile(
            key: const Key('open-profile'),
            leading: const Icon(Icons.person_outline),
            title: const Text('Profil et préférences'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/profile'),
          ),
          const Divider(),
          const ListTile(
            title: Text('Sécurité'),
            subtitle: Text(
              'Base chiffrée sur ce téléphone. L\'application se verrouille '
              'à l\'extinction de l\'écran, à la fermeture et après le délai '
              'ci-dessous en arrière-plan.',
            ),
          ),
          ListTile(
            key: const Key('lock-timeout'),
            leading: const Icon(Icons.timer_outlined),
            title: const Text('Verrouillage en arrière-plan'),
            subtitle: Text(timeout.label),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _changeTimeout(context, ref),
          ),
          ListTile(
            key: const Key('recovery-key'),
            leading: const Icon(Icons.key_outlined),
            title: const Text('Clé de récupération'),
            subtitle: Text(recoveryStatus),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              if (!await confirmIdentity(
                ref,
                'Afficher la clé de récupération',
              )) {
                if (context.mounted) {
                  showMessage(context, 'Authentification requise.');
                }
                return;
              }
              if (context.mounted) await context.push('/settings/recovery-key');
            },
          ),
          const Divider(),
          const ListTile(
            title: Text('Sauvegarde'),
            subtitle: Text(
              'Fichier chiffré par votre clé de récupération, à enregistrer '
              'hors du téléphone. Sans ce fichier et cette clé, une perte du '
              'téléphone signifie la perte des données.',
            ),
          ),
          ListTile(
            key: const Key('create-backup'),
            leading: const Icon(Icons.save_alt),
            title: const Text('Créer une sauvegarde'),
            subtitle: const Text(
              'Chiffrée, vérifiée, puis enregistrée où vous voulez',
            ),
            onTap: () => _backup(context, ref),
          ),
          ListTile(
            key: const Key('restore-backup'),
            leading: const Icon(Icons.settings_backup_restore),
            title: const Text('Restaurer une sauvegarde'),
            onTap: () => _restore(context, ref),
          ),
          ListTile(
            key: const Key('recovery-copies'),
            leading: const Icon(Icons.history),
            title: const Text('Copies de récupération'),
            subtitle: const Text(
              'Anciennes données mises de côté par une restauration',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/recovery-copies'),
          ),
        ],
      ),
    );
  }
}
