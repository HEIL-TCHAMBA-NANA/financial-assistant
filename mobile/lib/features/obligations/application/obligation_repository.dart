import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/obligations/domain/obligation.dart';

/// Stockage des dettes et créances (schéma v12, ADR-093). Les montants
/// viennent toujours du registre comptable.
abstract interface class ObligationRepository {
  Future<List<Counterparty>> counterparties(String ownerId);

  /// Contrepartie de ce nom normalisé, ou `null`.
  Future<Counterparty?> counterpartyByKey(String ownerId, String labelSearch);

  Future<String> insertCounterparty({
    required String ownerId,
    required String label,
    required String labelSearch,
    required DateTime at,
  });

  Future<void> renameCounterparty({
    required String id,
    required String label,
    required String labelSearch,
    required DateTime at,
  });

  /// Les plus récentes d'abord.
  Future<List<Obligation>> obligations(String ownerId, {String? id});

  Future<String> insertObligation({
    required String ownerId,
    required ObligationKind kind,
    required String counterpartyId,
    required String accountId,
    required String? note,
    required CivilDay? dueOn,
    required DateTime at,
  });

  Future<void> setDueOn(String id, CivilDay? dueOn);

  Future<void> insertOperation({
    required String ownerId,
    required String obligationId,
    required String transactionId,
    required ObligationRole role,
  });
}
