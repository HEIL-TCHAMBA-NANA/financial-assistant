import 'package:financial_assistant/features/budget/domain/goal.dart';

/// Stockage des objectifs (schéma v14, ADR-095).
abstract interface class GoalRepository {
  Future<List<Goal>> goals(String ownerId);

  Future<String> insertGoal({
    required String ownerId,
    required GoalKind kind,
    required String envelopeId,
    required DateTime at,
  });

  Future<void> insertVersion({
    required String ownerId,
    required String goalId,
    required GoalVersion version,
  });
}
