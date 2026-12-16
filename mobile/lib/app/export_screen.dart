import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/app/export_service.dart';
import 'package:financial_assistant/core/backup/backup_action.dart';
import 'package:financial_assistant/core/security/security_providers.dart';
import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/widgets.dart';

final exportServiceProvider = Provider<ExportService>(
  (ref) => throw UnimplementedError('exportServiceProvider non fourni'),
);

/// Export des données (US-120, DM-20) : chiffré par défaut ; en clair
/// seulement sur demande, après avertissement et authentification.
class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({super.key});

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  bool _busy = false;

  Future<void> _csv(ExportKind kind) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _run(kind);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _run(ExportKind kind) async {
    final ok = await confirmDialog(
      context,
      title: 'Fichier lisible par tous',
      message:
          'Ce fichier ne sera pas chiffré. Toute personne ou application qui '
          'y accède pourra lire vos montants, vos notes et vos habitudes. '
          'Évitez un dossier partagé ou synchronisé en ligne, et supprimez le '
          'fichier quand vous n\'en avez plus besoin.',
      confirmLabel: 'J\'ai compris, exporter',
    );
    if (!ok || !mounted) return;
    if (!await confirmIdentity(ref, 'Exporter les données en clair')) {
      if (mounted) showMessage(context, 'Authentification requise.');
      return;
    }
    if (!mounted) return;
    String message;
    try {
      final owner = await ref.read(ownerProvider.future);
      final saved = await ref.read(exportServiceProvider).export(owner, kind);
      message = saved
          ? 'Fichier enregistré, conforme à vos soldes. Il n\'est pas chiffré.'
          : 'Export annulé : aucun fichier enregistré.';
    } on ExportException {
      message =
          'Export refusé : le contenu ne correspond pas à vos soldes. Aucun '
          'fichier n\'a été créé.';
    } on Exception {
      message = 'L\'export a échoué. Vos données ne sont pas modifiées.';
    }
    if (mounted) showMessage(context, message);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Exporter les données')),
    body: ListView(
      children: [
        const FictitiousDataBanner(),
        ListTile(
          key: const Key('export-encrypted'),
          leading: const Icon(Icons.lock_outline),
          title: const Text('Copie chiffrée (recommandé)'),
          subtitle: const Text(
            'Toutes vos données, protégées par votre clé de récupération. '
            'C\'est le même fichier que la sauvegarde : il se relit '
            'seulement dans cette application.',
          ),
          onTap: () => createBackup(context, ref),
        ),
        const Divider(),
        const ListTile(
          title: Text('Pour un tableur, non chiffré'),
          subtitle: Text(
            'À utiliser seulement si vous avez besoin de lire vos données '
            'ailleurs. Une authentification est demandée.',
          ),
        ),
        ListTile(
          key: const Key('export-operations'),
          enabled: !_busy,
          leading: const Icon(Icons.table_rows_outlined),
          title: const Text('Opérations (CSV)'),
          subtitle: const Text(
            'Une ligne par mouvement ; la somme donne vos soldes',
          ),
          onTap: () => _csv(ExportKind.operations),
        ),
        ListTile(
          key: const Key('export-report'),
          enabled: !_busy,
          leading: const Icon(Icons.summarize_outlined),
          title: const Text('Rapport par cycle (CSV)'),
          subtitle: const Text('Revenus et dépenses par catégorie'),
          onTap: () => _csv(ExportKind.report),
        ),
      ],
    ),
  );
}
