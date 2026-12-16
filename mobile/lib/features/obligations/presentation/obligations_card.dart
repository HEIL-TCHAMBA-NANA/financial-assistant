import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/features/obligations/domain/obligation.dart';
import 'package:financial_assistant/features/obligations/presentation/obligation_providers.dart';

/// Accès aux dettes et prêts depuis l'accueil, avec rappel des échéances
/// (US-071). Ces montants ne font pas partie de la trésorerie.
class ObligationsCard extends ConsumerWidget {
  const ObligationsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = ref.watch(obligationReportProvider).value;
    if (r == null) return const SizedBox.shrink();
    final debt = r.total(ObligationKind.debt);
    final receivable = r.total(ObligationKind.receivable);
    final late = r.count(DueState.late);
    final soon = r.count(DueState.soon);
    final reminder = [
      if (late > 0)
        late == 1 ? '1 échéance dépassée' : '$late échéances dépassées',
      if (soon > 0) soon == 1 ? '1 échéance proche' : '$soon échéances proches',
    ].join(' · ');
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: ListTile(
        key: const Key('dashboard-obligations'),
        dense: true,
        leading: Icon(
          late > 0 ? Icons.warning_amber_outlined : Icons.handshake_outlined,
        ),
        title: const Text('Dettes et prêts'),
        // Rien en cours : une seule ligne, la liste des portefeuilles prime.
        subtitle: debt == BigInt.zero && receivable == BigInt.zero
            ? null
            : Text(
                [
                  'Je dois ${formatXaf(debt)} · on me doit '
                      '${formatXaf(receivable)}',
                  if (reminder.isNotEmpty) reminder,
                ].join('\n'),
              ),
        onTap: () => context.push('/obligations'),
      ),
    );
  }
}
