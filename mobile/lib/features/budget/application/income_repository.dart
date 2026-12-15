import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/income.dart';

/// Stockage des sources et des revenus attendus (schéma v11, ADR-091).
abstract interface class IncomeRepository {
  /// Sources actives d'abord.
  Future<List<IncomeSource>> sources(String ownerId);

  Future<bool> activeSourceLabelExists(
    String ownerId,
    String labelSearch, {
    String? exceptId,
  });

  Future<String> insertSource({
    required String ownerId,
    required String label,
    required String labelSearch,
    required IncomeNature nature,
    required Season? season,
    required DateTime at,
  });

  Future<void> updateSource({
    required String sourceId,
    required String label,
    required String labelSearch,
    required IncomeNature nature,
    required Season? season,
    required DateTime at,
  });

  Future<void> setSourceArchived(String sourceId, DateTime? archivedAt);

  /// Toutes les attentes, annulées comprises, par date prévue.
  Future<List<ExpectedIncome>> expected(String ownerId);

  Future<String> insertExpected({
    required String ownerId,
    required String sourceId,
    required int amountMinor,
    required CivilDay expectedOn,
    required DateTime at,
  });

  Future<void> cancelExpected(String id, DateTime at);

  Future<void> setReceived(String id, String? transactionId);

  Future<List<RealIncome>> realIncomes(String ownerId);

  Future<void> setTransactionSource({
    required String ownerId,
    required String transactionId,
    required String? sourceId,
    required DateTime at,
  });
}
