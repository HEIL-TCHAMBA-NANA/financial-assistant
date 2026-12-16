import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/planning/domain/recurrence.dart';

/// Stockage des récurrences (schéma v13, ADR-094).
abstract interface class RecurrenceRepository {
  Future<List<Recurrence>> recurrences(String ownerId);

  Future<String> insert({
    required String ownerId,
    required Recurrence draft,
    required DateTime at,
  });

  /// Nature, rythme et première date ne changent jamais.
  Future<void> update(Recurrence recurrence, DateTime at);

  /// Échéances enregistrées. Une opération corrigée est remplacée par sa
  /// version active ; annulée, elle n'est plus reliée.
  Future<List<OccurrenceMark>> marks(String ownerId);

  /// Enregistre l'état d'une échéance : réalisée ([transactionId]), ignorée
  /// ([skipped]), ou de nouveau à traiter.
  Future<void> setMark({
    required String ownerId,
    required String recurrenceId,
    required CivilDay dueOn,
    required int expectedMinor,
    required DateTime at,
    String? transactionId,
    bool skipped = false,
  });

  /// Opérations actives de cette nature, les plus récentes d'abord, hors
  /// revenus déjà liés à un revenu attendu.
  Future<List<LinkedOperation>> operations(String ownerId, RecurrenceKind kind);
}
