import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/budget/presentation/budget_providers.dart';
import 'package:financial_assistant/features/budget/presentation/cycle_screen.dart';
import 'package:financial_assistant/features/budget/presentation/messages.dart';

/// Source d'un revenu enregistré (US-075) : métadonnée, sans effet sur les
/// montants.
class IncomeSourceScreen extends ConsumerStatefulWidget {
  const IncomeSourceScreen({required this.transactionId, super.key});

  final String transactionId;

  @override
  ConsumerState<IncomeSourceScreen> createState() => _IncomeSourceState();
}

class _IncomeSourceState extends ConsumerState<IncomeSourceScreen> {
  bool _busy = false;

  Future<void> _choose(String? sourceId) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final owner = await ref.read(ownerProvider.future);
      await ref
          .read(incomeServiceProvider)
          .setIncomeSource(
            ownerId: owner,
            idempotencyKey: 'ui-${const SecureUuidGenerator().newId()}',
            transactionId: widget.transactionId,
            sourceId: sourceId,
          );
      if (!mounted) return;
      refreshBudget(ref);
      popWithMessage(context, 'Source du revenu enregistrée.');
    } on Exception catch (e) {
      if (mounted) showMessage(context, budgetErrorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(incomeSourceProvider(widget.transactionId));
    return Scaffold(
      appBar: AppBar(title: const Text('Source du revenu')),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(budgetErrorMessage(e))),
        data: (d) {
          final income = d.income;
          if (income == null) {
            return Center(
              child: Text(budgetErrorText(BudgetErrorCode.incomeNotEligible)),
            );
          }
          Widget option(String label, String? id) => ListTile(
            key: Key('choose-$label'),
            enabled: !_busy,
            title: Text(label),
            trailing: income.sourceId == id ? const Icon(Icons.check) : null,
            onTap: () => _choose(id),
          );
          return ListView(
            children: [
              ListTile(
                title: Text(
                  '${formatXaf(BigInt.from(income.income.amountMinor))} · '
                  '${formatDay(income.income.date)}',
                ),
                subtitle: const Text('Ce choix ne change aucun montant.'),
              ),
              for (final s in d.sources)
                if (!s.archived || s.id == income.sourceId)
                  option(s.label, s.id),
              option('Non précisée', null),
              if (d.sources.isEmpty)
                const ListTile(
                  subtitle: Text(
                    'Ajoutez vos sources dans « Revenus et prévisions », '
                    'depuis le cycle.',
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
