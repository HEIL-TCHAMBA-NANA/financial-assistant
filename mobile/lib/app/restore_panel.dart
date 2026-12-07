import 'dart:io';

import 'package:flutter/material.dart';

import 'package:financial_assistant/app/session_controller.dart';
import 'package:financial_assistant/core/backup/backup_messages.dart';
import 'package:financial_assistant/core/backup/document_store.dart';
import 'package:financial_assistant/core/security/recovery_key.dart';

/// Parcours de restauration (US-119, ADR-085), affiché hors session : base
/// fermée, rien n'est lisible avant la fin. Exige le fichier de sauvegarde
/// et la clé de récupération, puis une authentification de l'appareil.
class RestorePanel extends StatefulWidget {
  const RestorePanel({
    super.key,
    required this.controller,
    required this.documents,
    required this.workDir,
  });

  final SessionController controller;
  final DocumentStore documents;
  final Future<Directory> Function() workDir;

  @override
  State<RestorePanel> createState() => _RestorePanelState();
}

class _RestorePanelState extends State<RestorePanel> {
  final _key = TextEditingController();
  File? _file;
  String? _error;
  bool _picking = false;

  @override
  void dispose() {
    _key.dispose();
    final f = _file;
    if (f != null && f.existsSync()) f.deleteSync();
    super.dispose();
  }

  Future<void> _pick() async {
    setState(() => _picking = true);
    try {
      final dir = await widget.workDir();
      final f = File('${dir.path}/restore-input.fabackup');
      if (await widget.documents.open(f)) {
        setState(() {
          _file = f;
          _error = null;
        });
      }
    } on Object {
      setState(() => _error = backupMessage('RESTORE_FAILED'));
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  String? _keyError(RecoveryKeyError e) => switch (e) {
    InvalidCharacter(:final character, :final group) =>
      'Caractère « $character » invalide dans le groupe $group.',
    WrongLength(:final actual) =>
      'La clé compte ${RecoveryKey.encodedLength} caractères ; vous en avez '
          'saisi $actual.',
    ChecksumMismatch() => 'Clé mal recopiée : vérifiez chaque groupe.',
  };

  Future<void> _restore() async {
    final f = _file;
    if (f == null) {
      setState(() => _error = backupMessage('NO_FILE'));
      return;
    }
    final RecoveryKey key;
    try {
      key = RecoveryKey.parse(_key.text);
    } on RecoveryKeyError catch (e) {
      setState(() => _error = _keyError(e));
      return;
    }
    setState(() => _error = null);
    await widget.controller.restore(f, key);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final busy = c.phase == SessionPhase.unlocking;
    final error = _error ?? (c.reason == null ? null : backupMessage(c.reason));
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          'Restaurer une sauvegarde',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 12),
        const Text(
          'Il faut le fichier de sauvegarde et la clé de récupération notée '
          'lors de sa création. Les données actuelles de ce téléphone ne sont '
          'pas effacées : elles sont mises de côté. Si la restauration '
          'échoue, rien n\'est modifié.',
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          key: const Key('restore-pick'),
          onPressed: busy || _picking ? null : _pick,
          icon: const Icon(Icons.folder_open),
          label: Text(
            _file == null ? 'Choisir le fichier' : 'Fichier choisi ✓',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('restore-key'),
          controller: _key,
          enabled: !busy,
          autocorrect: false,
          enableSuggestions: false,
          textCapitalization: TextCapitalization.characters,
          style: const TextStyle(fontFamily: 'monospace'),
          decoration: const InputDecoration(
            labelText: 'Clé de récupération',
            helperText: '11 groupes de 5 caractères (tirets facultatifs)',
          ),
        ),
        const SizedBox(height: 16),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              error,
              key: const Key('restore-error'),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        if (busy)
          const Center(child: CircularProgressIndicator())
        else ...[
          FilledButton(
            key: const Key('restore-submit'),
            onPressed: _restore,
            child: const Text('Restaurer'),
          ),
          TextButton(
            key: const Key('restore-cancel'),
            onPressed: c.cancelRestore,
            child: const Text('Annuler'),
          ),
        ],
      ],
    );
  }
}
