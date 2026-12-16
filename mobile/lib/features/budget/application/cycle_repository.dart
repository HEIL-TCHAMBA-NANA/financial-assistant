import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/cycle_ledger.dart';

/// Stockage du cycle financier (schéma v7, ADR-084).
abstract interface class CycleRepository {
  Future<List<CycleSetting>> settings(String ownerId);

  Future<void> insertSetting({
    required String ownerId,
    required int startDay,
    required CivilDay effectiveFrom,
    required DateTime at,
  });

  /// Règle de report par enveloppe principale.
  Future<Map<String, CarryRule>> carryRules(String ownerId);

  /// Clôtures et leurs bilans figés, dans l'ordre des cycles.
  Future<List<ClosureRecord>> closures(String ownerId);

  /// Toutes les lignes budgétaires avec leur date et leur rattachement.
  Future<List<LineFact>> lineFacts(String ownerId);

  Future<String> insertClosure({
    required String ownerId,
    required Cycle cycle,
    required DateTime closedAt,
    required List<ClosureLine> lines,
  });

  Future<void> linkClosureMovement({
    required String ownerId,
    required String closureId,
    required String movementId,
  });

  /// Dérogations Savings (D-4), les plus récentes d'abord.
  Future<List<DerogationRecord>> derogations(String ownerId);
}

final class DerogationRecord {
  const DerogationRecord({
    required this.movementId,
    required this.amountMinor,
    required this.reason,
    required this.createdAt,
    required this.date,
    this.essential = false,
    this.cancelled = false,
  });

  final String movementId;
  final int amountMinor;
  final String reason;
  final DateTime createdAt;
  final CivilDay date;

  /// Dépense d'une catégorie essentielle (DM-04).
  final bool essential;

  /// Opération annulée ou corrigée : conservée, mais sans effet.
  final bool cancelled;
}
