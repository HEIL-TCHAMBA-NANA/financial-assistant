import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/security/recovery_key.dart';
import 'package:financial_assistant/core/security/security_providers.dart';
import 'package:financial_assistant/core/security/security_store.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/security/presentation/security_providers.dart';

/// Affichage et confirmation de la clé de récupération (plan du lot 5, §3).
/// On n'arrive ici qu'après authentification (écran Réglages). La clé est
/// créée au premier affichage, puis confirmée par la saisie de 2 groupes.
class RecoveryKeyScreen extends ConsumerStatefulWidget {
  const RecoveryKeyScreen({super.key, this.random});

  /// Tirage des groupes à confirmer (remplaçable par les tests).
  final Random? random;

  @override
  ConsumerState<RecoveryKeyScreen> createState() => _RecoveryKeyState();
}

class _RecoveryKeyState extends ConsumerState<RecoveryKeyScreen> {
  late final Future<ActiveRecoveryKey> _key = ref
      .read(securityStoreProvider)
      .ensureRecoveryKey();
  List<int>? _ask;
  final _inputs = [TextEditingController(), TextEditingController()];
  String? _error;

  @override
  void dispose() {
    for (final c in _inputs) {
      c.dispose();
    }
    super.dispose();
  }

  void _startConfirmation() {
    final r = widget.random ?? Random.secure();
    final groups = <int>{};
    while (groups.length < 2) {
      groups.add(r.nextInt(RecoveryKey.groupCount) + 1);
    }
    setState(() {
      _ask = groups.toList()..sort();
      _error = null;
    });
  }

  Future<void> _confirm(ActiveRecoveryKey k) async {
    setState(() => _error = null);
    final ask = _ask!;
    for (var i = 0; i < ask.length; i++) {
      if (!k.key.groupMatches(ask[i], _inputs[i].text)) {
        setState(() => _error = 'Le groupe ${ask[i]} ne correspond pas.');
        return;
      }
    }
    await ref.read(securityStoreProvider).confirmRecoveryKey(k.id);
    ref.invalidate(activeRecoveryKeyProvider);
    if (mounted) popWithMessage(context, 'Clé de récupération confirmée.');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Clé de récupération')),
    body: FutureBuilder<ActiveRecoveryKey>(
      future: _key,
      builder: (context, snap) {
        final k = snap.data;
        if (k == null) {
          return Center(
            child: snap.hasError
                ? const Text('Clé indisponible.')
                : const CircularProgressIndicator(),
          );
        }
        final ask = _ask;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Cette clé est la seule façon de restaurer vos données sur un '
              'nouveau téléphone ou après une réinstallation. Notez-la sur '
              'papier, sans faute, et gardez un second exemplaire dans un '
              'autre lieu. Ne la photographiez pas et ne la partagez pas. '
              'Perdre à la fois la clé et le téléphone signifie perdre les '
              'données.',
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    for (final (i, g) in k.key.groups.indexed)
                      Text(
                        '${i + 1}. $g',
                        key: Key('group-${i + 1}'),
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '11 groupes de 5 caractères (chiffres et lettres, sans I, L, O '
              'ni U). Empreinte : ${k.key.fingerprint}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            if (k.confirmed && ask == null)
              const Text('Clé déjà confirmée.')
            else if (ask == null)
              FilledButton(
                onPressed: _startConfirmation,
                child: const Text('J\'ai noté la clé'),
              )
            else ...[
              Text(
                'Pour vérifier votre copie, saisissez les groupes '
                '${ask[0]} et ${ask[1]}.',
              ),
              for (var i = 0; i < 2; i++)
                TextField(
                  key: Key('confirm-${ask[i]}'),
                  controller: _inputs[i],
                  textCapitalization: TextCapitalization.characters,
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: InputDecoration(labelText: 'Groupe ${ask[i]}'),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => _confirm(k),
                child: const Text('Confirmer'),
              ),
            ],
          ],
        );
      },
    ),
  );
}
