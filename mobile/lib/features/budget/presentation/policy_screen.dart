import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/budget/presentation/budget_providers.dart';
import 'package:financial_assistant/features/budget/presentation/messages.dart';

/// Pourcentage saisi (« 40 », « 12,5 », « 33.33 ») en points de base, sans
/// virgule flottante ; `null` si invalide.
int? parsePercentToBasisPoints(String text) {
  final m = RegExp(r'^\s*(\d{1,3})(?:[.,](\d{1,2}))?\s*$').firstMatch(text);
  if (m == null) return null;
  final whole = int.parse(m.group(1)!);
  final frac = int.parse((m.group(2) ?? '').padRight(2, '0'));
  final bp = whole * 100 + frac;
  return bp > 10000 ? null : bp;
}

String formatBasisPoints(int bp) {
  final whole = bp ~/ 100;
  final frac = bp % 100;
  if (frac == 0) return '$whole %';
  final f = frac % 10 == 0 ? '${frac ~/ 10}' : frac.toString().padLeft(2, '0');
  return '$whole,$f %';
}

/// Politique de répartition des revenus libres (US-043, US-049, RM-020) :
/// une modification crée une nouvelle version, appliquée aux revenus
/// enregistrés après elle (non rétroactive).
class PolicyScreen extends ConsumerStatefulWidget {
  const PolicyScreen({super.key});

  @override
  ConsumerState<PolicyScreen> createState() => _PolicyState();
}

class _PolicyState extends ConsumerState<PolicyScreen> {
  final _fields = <String, TextEditingController>{};
  String _key = 'ui-${const SecureUuidGenerator().newId()}';
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _field(AllocationRule r) => _fields.putIfAbsent(
    r.envelope.id,
    () => TextEditingController(
      text: formatBasisPoints(r.basisPoints).replaceAll(' %', ''),
    ),
  );

  int? _total() {
    var t = 0;
    for (final c in _fields.values) {
      final bp = parsePercentToBasisPoints(c.text);
      if (bp == null) return null;
      t += bp;
    }
    return t;
  }

  Future<void> _submit() async {
    final parsed = {
      for (final MapEntry(:key, :value) in _fields.entries)
        key: parsePercentToBasisPoints(value.text),
    };
    if (parsed.values.any((v) => v == null) || _total() != 10000) {
      setState(
        () => _error =
            'Chaque part doit être un pourcentage (2 décimales au plus) '
            'et le total doit faire 100 %.',
      );
      return;
    }
    final ok = await confirmDialog(
      context,
      title: 'Nouvelle version de la politique',
      message:
          'Elle s\'appliquera aux revenus enregistrés à partir de maintenant. '
          'Les répartitions passées ne changent pas.',
      confirmLabel: 'Enregistrer',
    );
    if (!ok || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final owner = await ref.read(ownerProvider.future);
      await ref
          .read(budgetServiceProvider)
          .changePolicy(
            ownerId: owner,
            idempotencyKey: _key,
            basisPoints: {
              for (final MapEntry(:key, :value) in parsed.entries) key: value!,
            },
          );
      _key = 'ui-${const SecureUuidGenerator().newId()}';
      refreshBudget(ref);
      if (mounted) showMessage(context, 'Nouvelle version enregistrée.');
    } on Exception catch (e) {
      if (mounted) setState(() => _error = budgetErrorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final policies = ref.watch(policiesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Politique de répartition')),
      body: policies.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(budgetErrorMessage(e))),
        data: (list) {
          if (list.isEmpty) {
            return const Center(child: Text('Aucune politique.'));
          }
          final active = list.first;
          for (final r in active.rules) {
            _field(r);
          }
          final total = _total();
          final theme = Theme.of(context);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Version ${active.version} en vigueur depuis le '
                '${formatDateTime(active.createdAt)}.',
                key: const Key('policy-version'),
              ),
              const SizedBox(height: 4),
              const Text(
                'Un revenu libre est réparti selon ces parts ; un revenu '
                'affecté (don destiné) va entièrement à l\'enveloppe choisie.',
              ),
              const SizedBox(height: 8),
              for (final r in active.rules)
                TextField(
                  key: Key('policy-${r.envelope.code.code}'),
                  controller: _field(r),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: r.envelope.label,
                    suffixText: '%',
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  total == null
                      ? 'Total : saisie invalide'
                      : 'Total : ${formatBasisPoints(total)}',
                  key: const Key('policy-total'),
                  style: total == 10000
                      ? null
                      : TextStyle(color: theme.colorScheme.error),
                ),
              ),
              const SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: false,
                onChanged: null,
                title: Text('Compensation cumulative des arrondis'),
                subtitle: Text(
                  'Méthode prête, désactivée en attente de votre validation '
                  '(US-144). Les arrondis suivent la méthode des plus forts '
                  'restes, sans perte d\'un seul franc.',
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _error!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
              FilledButton(
                key: const Key('policy-submit'),
                onPressed: _busy ? null : _submit,
                child: Text(
                  _busy ? 'Enregistrement…' : 'Créer une nouvelle version',
                ),
              ),
              const Divider(height: 32),
              Text('Historique', style: theme.textTheme.labelLarge),
              for (final p in list)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Version ${p.version}'
                    '${identical(p, active) ? ' (en vigueur)' : ''}',
                  ),
                  subtitle: Text(
                    '${formatDateTime(p.createdAt)} · '
                    '${[for (final r in p.rules) '${r.envelope.label} ${formatBasisPoints(r.basisPoints)}'].join(' · ')}',
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
