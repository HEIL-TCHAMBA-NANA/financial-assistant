import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/budget/application/budget_service.dart';
import 'package:financial_assistant/features/budget/presentation/budget_providers.dart';
import 'package:financial_assistant/features/budget/presentation/messages.dart';

/// Met de côté de l'argent déjà présent, pour un objectif (US-064).
class GoalReserveScreen extends ConsumerStatefulWidget {
  const GoalReserveScreen({required this.goalId, super.key});

  final String goalId;

  @override
  ConsumerState<GoalReserveScreen> createState() => _GoalReserveState();
}

/// Position d'où vient l'argent ; [envelopeId] nul : non affecté.
typedef _Source = ({String walletId, String? envelopeId});

class _GoalReserveState extends ConsumerState<GoalReserveScreen> {
  final _amount = TextEditingController();
  final _key = 'ui-${const SecureUuidGenerator().newId()}';
  _Source? _source;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amount = parseXafInput(_amount.text);
    final source = _source;
    if (amount == null || amount.isZero || source == null) {
      setState(
        () => _error = source == null
            ? 'Choisissez d\'où vient l\'argent.'
            : 'Saisissez un montant entier de FCFA supérieur à 0.',
      );
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(goalServiceProvider)
          .reserve(
            ownerId: await ref.read(ownerProvider.future),
            idempotencyKey: _key,
            goalId: widget.goalId,
            walletId: source.walletId,
            fromEnvelopeId: source.envelopeId,
            amount: amount,
          );
      refreshBudget(ref);
      if (mounted) popWithMessage(context, 'Argent mis de côté.');
    } on Exception catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = budgetErrorMessage(e);
        });
      }
    }
  }

  /// Positions positives des portefeuilles actifs, hors l'objectif.
  List<(_Source, String)> _sources(BudgetOverview o, String target) => [
    for (final w in o.wallets.values)
      if (!w.archived) ...[
        if (o.unassigned[w.id] case final m? when m.minor > BigInt.zero)
          (
            (walletId: w.id, envelopeId: null),
            '${w.label} · Non affecté (${formatXaf(m.minor)})',
          ),
        for (final b in o.envelopes)
          if (b.envelope.id != target)
            if (b.byWallet[w.id] case final m? when m.minor > BigInt.zero)
              (
                (walletId: w.id, envelopeId: b.envelope.id),
                '${w.label} · '
                    '${b.envelope.isMain ? '' : 'Savings › '}'
                    '${b.envelope.label} (${formatXaf(m.minor)})',
              ),
      ],
  ];

  @override
  Widget build(BuildContext context) {
    final o = ref.watch(budgetOverviewProvider).value;
    final g = ref
        .watch(goalReportProvider)
        .value
        ?.goals
        .where((g) => g.goal.id == widget.goalId)
        .firstOrNull;
    if (o == null || g == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final sources = _sources(o, g.goal.envelopeId);
    return Scaffold(
      appBar: AppBar(title: const Text('Mettre de côté')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Pour « ${g.label} »'),
          const Text(
            'L\'argent reste dans le même portefeuille : il change seulement '
            'd\'enveloppe. Ce n\'est pas une dépense.',
          ),
          if (sources.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('Aucun argent disponible à mettre de côté.'),
            )
          else
            DropdownButtonFormField<_Source>(
              key: const Key('reserve-source'),
              isExpanded: true,
              initialValue: _source,
              decoration: const InputDecoration(labelText: 'Depuis'),
              items: [
                for (final (value, text) in sources)
                  DropdownMenuItem(
                    value: value,
                    child: Text(text, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) => setState(() => _source = v),
            ),
          TextField(
            key: const Key('reserve-amount'),
            controller: _amount,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Montant',
              suffixText: 'FCFA',
            ),
          ),
          const SizedBox(height: 12),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          FilledButton(
            key: const Key('reserve-submit'),
            onPressed: _busy ? null : _submit,
            child: const Text('Mettre de côté'),
          ),
        ],
      ),
    );
  }
}
