import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/data_revision.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/obligations/application/obligation_service.dart';
import 'package:financial_assistant/features/obligations/domain/obligation.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

/// Service des dettes et créances, fourni par la couche `app` (ou un test).
final obligationServiceProvider = Provider<ObligationService>(
  (ref) => throw UnimplementedError('obligationServiceProvider non fourni'),
);

final obligationReportProvider = FutureProvider<ObligationReport>((ref) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(ownerProvider.future);
  return ref.watch(obligationServiceProvider).report(owner);
});

typedef ObligationChoices = ({
  List<Wallet> wallets,
  List<Envelope> envelopes,
  List<Counterparty> counterparties,
});

/// Choix proposés par les formulaires.
final obligationChoicesProvider = FutureProvider<ObligationChoices>((
  ref,
) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(ownerProvider.future);
  final service = ref.watch(obligationServiceProvider);
  return (
    wallets: await service.activeWallets(owner),
    envelopes: await service.activeEnvelopes(owner),
    counterparties: await service.counterparties(owner),
  );
});

/// Date courte JJ/MM/AAAA.
String shortDay(CivilDay d) => d.toString().split('-').reversed.join('/');
