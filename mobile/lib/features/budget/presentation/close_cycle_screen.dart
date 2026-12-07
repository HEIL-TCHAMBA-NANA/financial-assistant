import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/budget/application/budget_service.dart';
import 'package:financial_assistant/features/budget/application/cycle_service.dart';
import 'package:financial_assistant/features/budget/domain/cycle_ledger.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/budget/presentation/budget_providers.dart';
import 'package:financial_assistant/features/budget/presentation/cycle_screen.dart';
import 'package:financial_assistant/features/budget/presentation/messages.dart';

/// Clôture du premier cycle terminé (US-058, US-059, D-1, D-2) : le reste
/// positif de Personal Usage et Personal Help est proposé vers Savings ;
/// le propriétaire valide chaque montant et peut en conserver une part.
/// Les déficits sont reportés tels quels et peuvent être qualifiés.
class CloseCycleScreen extends ConsumerStatefulWidget {
  const CloseCycleScreen({super.key});

  @override
  ConsumerState<CloseCycleScreen> createState() => _CloseCycleState();
}

class _CloseCycleState extends ConsumerState<CloseCycleScreen> {
  final _key = 'ui-${const SecureUuidGenerator().newId()}';
  final _amounts = <String, TextEditingController>{};
  final _causes = <String, OverrunCause?>{};
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final c in _amounts.values) {
      c.dispose();
    }
    super.dispose();
  }

  String _id(Sweep s) => '${s.walletId}/${s.envelopeId}';

  TextEditingController _field(Sweep s) => _amounts.putIfAbsent(
    _id(s),
    () => TextEditingController(text: '${s.amountMinor}'),
  );

  Future<void> _submit(ClosureProposal p, List<Envelope> envelopes) async {
    final sweeps = <Sweep>[];
    for (final s in p.sweeps) {
      final text = _field(s).text.trim();
      final v = text.isEmpty ? 0 : parseXafInput(text)?.minor;
      if (v == null || v > s.amountMinor) {
        setState(
          () => _error =
              'Chaque versement est un nombre entier de FCFA, au plus égal au '
              'reste proposé.',
        );
        return;
      }
      sweeps.add((
        walletId: s.walletId,
        envelopeId: s.envelopeId,
        amountMinor: v,
      ));
    }
    final total = sweeps.fold(0, (t, s) => t + s.amountMinor);
    final ok = await confirmDialog(
      context,
      title: 'Clôturer le cycle',
      message:
          'Le bilan du cycle ${formatCycle(p.cycle)} sera figé. '
          '${formatXaf(BigInt.from(total))} seront versés à Savings. '
          'La trésorerie ne change pas. Une clôture ne se défait pas.',
      confirmLabel: 'Clôturer',
    );
    if (!ok || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final owner = await ref.read(ownerProvider.future);
      await ref
          .read(cycleServiceProvider)
          .close(
            ownerId: owner,
            idempotencyKey: _key,
            cycleStart: p.cycle.start,
            sweeps: sweeps,
            overrunCauses: {
              for (final MapEntry(:key, :value) in _causes.entries) key: ?value,
            },
          );
      refreshBudget(ref);
      if (mounted) popWithMessage(context, 'Cycle clôturé.');
    } on Exception catch (e) {
      if (mounted) setState(() => _error = budgetErrorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final proposal = ref.watch(closureProposalProvider);
    final overview = ref.watch(budgetOverviewProvider).value;
    final envelopes = <Envelope>[
      for (final b in overview?.envelopes ?? const <EnvelopeBalance>[])
        b.envelope,
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Clôture du cycle')),
      body: proposal.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(budgetErrorMessage(e))),
        data: (p) {
          if (p == null) {
            return const Center(child: Text('Aucun cycle à clôturer.'));
          }
          final theme = Theme.of(context);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Cycle ${formatCycle(p.cycle)}',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              const Text(
                'Restes de Personal Usage et Personal Help : proposés vers '
                'Savings. Diminuez un montant pour garder une part pour vos '
                'besoins immédiats (0 = tout garder). Help et Tithe ne '
                'changent pas.',
              ),
              if (p.sweeps.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('Aucun reste positif à verser.'),
                ),
              for (final s in p.sweeps)
                TextField(
                  key: Key('sweep-${_id(s)}'),
                  controller: _field(s),
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText:
                        '${overview?.wallets[s.walletId]?.label ?? 'Portefeuille'} › '
                        '${envelopeName(envelopes, s.envelopeId)}',
                    helperText:
                        'Reste : ${formatXaf(BigInt.from(s.amountMinor))}',
                    suffixText: 'FCFA',
                  ),
                ),
              if (p.deficits.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text('Déficits', style: theme.textTheme.labelLarge),
                const Text(
                  'Reportés tels quels au cycle suivant, jamais compensés '
                  'automatiquement. Vous pouvez en indiquer la cause.',
                ),
                for (final id in p.deficits)
                  DropdownButtonFormField<OverrunCause?>(
                    key: Key('cause-$id'),
                    isExpanded: true,
                    initialValue: _causes[id],
                    decoration: InputDecoration(
                      labelText:
                          '${envelopeName(envelopes, id)} '
                          '(${formatXaf(p.summary[id]!.closing)})',
                    ),
                    items: const [
                      DropdownMenuItem(child: Text('Cause non précisée')),
                      DropdownMenuItem(
                        value: OverrunCause.urgency,
                        child: Text('Urgence'),
                      ),
                      DropdownMenuItem(
                        value: OverrunCause.insufficientBudget,
                        child: Text('Budget insuffisant'),
                      ),
                    ],
                    onChanged: (v) => setState(() => _causes[id] = v),
                  ),
              ],
              const SizedBox(height: 16),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _error!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
              FilledButton(
                key: const Key('close-cycle-submit'),
                onPressed: _busy ? null : () => _submit(p, envelopes),
                child: Text(_busy ? 'Clôture…' : 'Clôturer le cycle'),
              ),
            ],
          );
        },
      ),
    );
  }
}
