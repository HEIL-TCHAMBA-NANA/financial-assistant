import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/budget/application/budget_service.dart';
import 'package:financial_assistant/features/budget/domain/adjustment.dart';
import 'package:financial_assistant/features/budget/presentation/budget_providers.dart';
import 'package:financial_assistant/features/budget/presentation/cycle_screen.dart';
import 'package:financial_assistant/features/budget/presentation/messages.dart';

/// Proposition de rééquilibrage (US-056, US-057) : déplacements et
/// conséquences affichés d'abord ; rien n'est écrit sans accord.
class RebalanceScreen extends ConsumerStatefulWidget {
  const RebalanceScreen({super.key});

  @override
  ConsumerState<RebalanceScreen> createState() => _RebalanceScreenState();
}

class _RebalanceScreenState extends ConsumerState<RebalanceScreen> {
  bool _busy = false;

  Future<void> _apply(RebalanceProposal p) async {
    final ok = await confirmDialog(
      context,
      title: 'Appliquer ce rééquilibrage ?',
      message:
          'Les montants seront déplacés entre vos enveloppes. Le solde de vos '
          'portefeuilles ne change pas.',
      confirmLabel: 'Appliquer',
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      final owner = await ref.read(ownerProvider.future);
      await ref
          .read(adjustmentServiceProvider)
          .applyRebalance(
            ownerId: owner,
            idempotencyKey: 'ui-${const SecureUuidGenerator().newId()}',
            moves: p.moves,
          );
      if (!mounted) return;
      refreshBudget(ref);
      popWithMessage(context, 'Rééquilibrage appliqué.');
    } on Exception catch (e) {
      if (!mounted) return;
      refreshBudget(ref);
      showMessage(context, budgetErrorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final proposal = ref.watch(rebalanceProvider);
    final overview = ref.watch(budgetOverviewProvider).value;
    return Scaffold(
      appBar: AppBar(title: const Text('Rééquilibrage')),
      body: proposal.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(budgetErrorMessage(e))),
        data: (p) => overview == null
            ? const Center(child: CircularProgressIndicator())
            : _body(p, overview),
      ),
    );
  }

  Widget _body(RebalanceProposal p, BudgetOverview o) {
    final all = [for (final b in o.envelopes) b.envelope];
    final theme = Theme.of(context);
    if (p.moves.isEmpty && p.uncovered.isEmpty) {
      return const Center(child: Text('Aucune enveloppe n\'est en déficit.'));
    }
    final after = _after(p, o);
    BigInt before(String? id) => id == null
        ? o.unassignedTotal.minor
        : o.envelopes.firstWhere((b) => b.envelope.id == id).total.minor;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Proposition seulement : rien n\'est déplacé sans votre accord. '
          'Savings et la dîme ne sont jamais utilisées.',
        ),
        const SizedBox(height: 12),
        for (final m in p.moves)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.swap_horiz),
            title: Text(
              '${envelopeName(all, m.fromEnvelopeId)} → '
              '${envelopeName(all, m.toEnvelopeId)}',
            ),
            subtitle: Text(o.wallets[m.walletId]?.label ?? 'Portefeuille'),
            trailing: AmountText(BigInt.from(m.amountMinor)),
          ),
        if (after.isNotEmpty) ...[
          const Divider(),
          Text('Conséquences', style: theme.textTheme.titleMedium),
          for (final MapEntry(:key, :value) in after.entries)
            ListTile(
              key: Key('after-${envelopeName(all, key)}'),
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(envelopeName(all, key)),
              subtitle: Text('${formatXaf(before(key))} → ${formatXaf(value)}'),
            ),
        ],
        for (final MapEntry(:key, :value) in p.uncovered.entries)
          ListTile(
            key: Key('uncovered-${envelopeName(all, key)}'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.warning_amber_rounded),
            title: Text(
              '${envelopeName(all, key)} : ${formatXaf(value)} non couverts',
            ),
            subtitle: const Text(
              'Les enveloppes utilisables du même portefeuille ne suffisent '
              'pas. Un transfert entre portefeuilles peut aider.',
            ),
          ),
        const SizedBox(height: 12),
        if (p.moves.isNotEmpty)
          FilledButton(
            key: const Key('rebalance-apply'),
            onPressed: _busy ? null : () => _apply(p),
            child: const Text('Appliquer'),
          ),
      ],
    );
  }

  /// Total de chaque position touchée, après application.
  static Map<String?, BigInt> _after(RebalanceProposal p, BudgetOverview o) {
    final totals = <String?, BigInt>{
      null: o.unassignedTotal.minor,
      for (final b in o.envelopes) b.envelope.id: b.total.minor,
    };
    final touched = <String?>{};
    for (final m in p.moves) {
      final v = BigInt.from(m.amountMinor);
      totals[m.fromEnvelopeId] = totals[m.fromEnvelopeId]! - v;
      totals[m.toEnvelopeId] = totals[m.toEnvelopeId]! + v;
      touched
        ..add(m.fromEnvelopeId)
        ..add(m.toEnvelopeId);
    }
    return {for (final id in touched) id: totals[id]!};
  }
}
