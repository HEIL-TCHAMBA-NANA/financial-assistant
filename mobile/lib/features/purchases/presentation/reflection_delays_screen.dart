import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/data_revision.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/purchases/domain/purchase.dart';
import 'package:financial_assistant/features/purchases/presentation/purchase_providers.dart';

/// Réglage des délais de réflexion (DM-17).
class ReflectionDelaysScreen extends ConsumerStatefulWidget {
  const ReflectionDelaysScreen({super.key});

  @override
  ConsumerState<ReflectionDelaysScreen> createState() => _DelaysState();
}

class _DelaysState extends ConsumerState<ReflectionDelaysScreen> {
  final _from = [for (var i = 0; i < 3; i++) TextEditingController()];
  final _hours = [for (var i = 0; i < 3; i++) TextEditingController()];
  bool _loaded = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [..._from, ..._hours]) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill(ReflectionDelays d) {
    for (final (i, t) in d.tiers.indexed) {
      _from[i].text = '${t.from}';
      _hours[i].text = '${t.hours}';
    }
  }

  Future<void> _save() async {
    // Texte illisible : valeur refusée par la validation du service.
    DelayTier tier(int i) => (
      from: parseXafInput(_from[i].text)?.minor ?? 0,
      hours: int.tryParse(_hours[i].text.trim()) ?? -1,
    );
    try {
      final owner = await ref.read(ownerProvider.future);
      await ref
          .read(purchaseServiceProvider)
          .saveDelays(owner, ReflectionDelays(tier(0), tier(1), tier(2)));
      ref.read(dataRevisionProvider.notifier).bump();
      if (mounted) popWithMessage(context, 'Délais enregistrés.');
    } on Exception catch (e) {
      if (mounted) setState(() => _error = purchaseErrorMessage(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(reflectionDelaysProvider).value;
    if (d != null && !_loaded) {
      _loaded = true;
      _fill(d);
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Délais de réflexion')),
      body: d == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Un conseil avant un achat non essentiel, jamais un '
                  'blocage. Un changement vaut pour les achats notés ou '
                  'modifiés ensuite.',
                ),
                for (var i = 0; i < 3; i++)
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          key: Key('delay-from-$i'),
                          controller: _from[i],
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'À partir de',
                            suffixText: 'FCFA',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          key: Key('delay-hours-$i'),
                          controller: _hours[i],
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Attendre',
                            suffixText: 'h',
                          ),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 12),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                FilledButton(
                  key: const Key('delays-save'),
                  onPressed: _save,
                  child: const Text('Enregistrer'),
                ),
                TextButton(
                  key: const Key('delays-reset'),
                  onPressed: () =>
                      setState(() => _fill(ReflectionDelays.standard)),
                  child: const Text('Reprendre les délais par défaut'),
                ),
              ],
            ),
    );
  }
}
