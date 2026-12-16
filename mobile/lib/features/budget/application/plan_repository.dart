import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/cycle_ledger.dart';
import 'package:financial_assistant/features/budget/domain/plan.dart';

/// Ligne budgétaire d'une dépense, avec sa catégorie d'origine.
typedef SpendingFact = ({LineFact line, String? categoryId});

/// Stockage de la planification (schéma v9, ADR-089).
abstract interface class PlanRepository {
  /// Version la plus récente du plan du cycle commençant à [cycleStart].
  Future<CyclePlan?> plan(String ownerId, CivilDay cycleStart);

  /// Dernière version du plan de chaque cycle planifié, par premier jour.
  Future<Map<CivilDay, int>> planVersions(String ownerId);

  /// Plan du dernier cycle planifié avant [cycleStart].
  Future<CyclePlan?> planBefore(String ownerId, CivilDay cycleStart);

  Future<String> insertPlan({
    required String ownerId,
    required CivilDay cycleStart,
    required int version,
    required List<PlanLine> lines,
    required DateTime at,
  });

  Future<AlertThresholds?> thresholds(String ownerId);

  Future<void> insertThresholds(
    String ownerId,
    AlertThresholds thresholds,
    DateTime at,
  );

  /// Catégories de dépense, actives d'abord.
  Future<List<PlanCategory>> expenseCategories(String ownerId);

  /// Lignes d'enveloppe des dépenses, remboursements, frais et transferts
  /// (le principal d'un transfert s'annule, seuls ses frais restent), et de
  /// leurs annulations. Ni revenu, ni réaffectation, ni ajustement.
  Future<List<SpendingFact>> spendingFacts(String ownerId);
}
