import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'package:financial_assistant/app/restore_panel.dart';
import 'package:financial_assistant/core/backup/document_store.dart';

import 'package:financial_assistant/app/session_controller.dart';
import 'package:financial_assistant/core/config/app_environment.dart';

/// Messages des refus et échecs (aucun détail technique sensible).
String sessionMessage(String? code) => switch (code) {
  null => 'Authentifiez-vous pour accéder à vos données.',
  'AUTH_FAILED' => 'Authentification annulée ou refusée. Réessayez.',
  'AUTH_LOCKED_OUT' =>
    'Trop d\'essais. Patientez quelques instants, puis réessayez.',
  'AUTH_UNAVAILABLE' =>
    'L\'authentification de l\'appareil est indisponible. Réessayez.',
  'NO_DEVICE_LOCK' =>
    'Aucun verrouillage d\'écran n\'est configuré sur ce téléphone. '
        'Configurez un code, un schéma ou une empreinte dans les réglages '
        'Android, puis réessayez. Vos données restent chiffrées.',
  'KEY_MISSING' =>
    'La clé de cette base n\'est plus disponible sur ce téléphone '
        '(réinstallation ou effacement des données de sécurité). Les données '
        'ne peuvent être rouvertes qu\'en restaurant une sauvegarde avec la '
        'clé de récupération. Aucune nouvelle base n\'a été créée et rien n\'a '
        'été effacé.',
  'KEY_UNREADABLE' =>
    'Le magasin de clés Android ne répond pas. Redémarrez le téléphone, puis '
        'réessayez. Rien n\'a été modifié.',
  'DATABASE_UNREADABLE' =>
    'La base ne peut pas être lue (clé incorrecte ou fichier endommagé). '
        'Rien n\'a été modifié. Ne désinstallez pas l\'application.',
  'PLAIN_DATABASE_REFUSED' =>
    'Une base non chiffrée a été trouvée : elle est refusée en production.',
  'ENCRYPTED_DATABASE_UNEXPECTED' =>
    'La base est chiffrée alors que cette version de développement est '
        'configurée sans chiffrement.',
  'ENCRYPTION_NOT_APPLIED' =>
    'Le chiffrement n\'a pas pu être vérifié : ouverture refusée.',
  'CONVERSION_FAILED' =>
    'La base de développement n\'a pas pu être chiffrée. L\'original est '
        'intact.',
  _ => 'Ouverture impossible. Rien n\'a été modifié.',
};

/// Écran affiché tant que la session n'est pas déverrouillée.
class LockScreen extends StatelessWidget {
  const LockScreen({
    super.key,
    required this.controller,
    this.documents = const AndroidDocumentStore(),
    this.workDir = getTemporaryDirectory,
  });

  final SessionController controller;
  final DocumentStore documents;
  final Future<Directory> Function() workDir;

  @override
  Widget build(BuildContext context) {
    final phase = controller.phase;
    if (phase == SessionPhase.restoring ||
        (phase == SessionPhase.unlocking && controller.restoring)) {
      return Scaffold(
        body: SafeArea(
          child: RestorePanel(
            controller: controller,
            documents: documents,
            workDir: workDir,
          ),
        ),
      );
    }
    final dev = controller.environment == AppEnvironment.dev;
    final retryable = switch (controller.reason) {
      'NO_DEVICE_LOCK' ||
      'KEY_UNREADABLE' ||
      'DATABASE_UNREADABLE' ||
      'CONVERSION_FAILED' => true,
      _ => phase != SessionPhase.blocked,
    };
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                phase == SessionPhase.blocked
                    ? Icons.error_outline
                    : Icons.lock,
                size: 64,
              ),
              const SizedBox(height: 16),
              Text(
                dev ? 'Financial Assistant DEV' : 'Financial Assistant',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              Text(
                phase == SessionPhase.devWithoutDeviceLock
                    ? 'Développement : aucun verrouillage d\'écran sur cet '
                          'appareil. En production, l\'accès serait refusé.'
                    : sessionMessage(controller.reason),
                key: const Key('lock-message'),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              if (phase == SessionPhase.unlocking)
                const Center(child: CircularProgressIndicator())
              else if (phase == SessionPhase.devWithoutDeviceLock)
                FilledButton(
                  onPressed: controller.continueWithoutDeviceLock,
                  child: const Text('Continuer (développement uniquement)'),
                )
              else if (retryable)
                FilledButton.icon(
                  key: const Key('unlock'),
                  onPressed: controller.unlock,
                  icon: const Icon(Icons.fingerprint),
                  label: const Text('Déverrouiller'),
                ),
              if (controller.canRestore &&
                  (phase == SessionPhase.locked ||
                      phase == SessionPhase.blocked))
                TextButton(
                  key: const Key('open-restore'),
                  onPressed: controller.beginRestore,
                  child: const Text('Restaurer une sauvegarde'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
