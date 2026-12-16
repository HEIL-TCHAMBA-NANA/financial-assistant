import 'package:financial_assistant/features/budget/domain/envelope.dart';

/// Comment affecter les mouvements de portefeuille d'une écriture comptable
/// (plan V0.2 lot 1, §3 ; ADR-083). Les montants ne sont jamais fournis :
/// le registre les déduit des écritures, donc les positions restent égales
/// aux soldes par construction.
sealed class BudgetRule {
  const BudgetRule();
}

/// Tout vers la position non affectée (ouverture, ajustement).
final class Unassigned extends BudgetRule {
  const Unassigned();
}

/// Tout vers une enveloppe (dépense, frais, fonds affectés). Sans
/// enveloppe désignée : Personal Usage (hypothèse H-2 du plan).
final class ToEnvelope extends BudgetRule {
  const ToEnvelope([this.envelopeId]);

  final String? envelopeId;
}

/// Revenu libre : répartition selon la politique active (un seul
/// portefeuille, mouvement positif).
final class ByPolicy extends BudgetRule {
  const ByPolicy();
}

/// Transfert : le montant reçu quitte [envelopeId] dans le portefeuille
/// source et rejoint la même enveloppe dans le portefeuille de destination
/// (H-4) ; le reste du mouvement de la source (frais) est imputé à
/// [feeEnvelopeId], par défaut la même enveloppe. Sans enveloppe désignée :
/// Personal Usage (H-2).
final class TransferRule extends BudgetRule {
  const TransferRule({this.envelopeId, this.feeEnvelopeId});

  final String? envelopeId;
  final String? feeEnvelopeId;
}

/// Remboursement : enveloppe de la dépense d'origine.
final class LikeTransaction extends BudgetRule {
  const LikeTransaction(this.transactionId);

  final String transactionId;
}

/// Remboursement de frais : enveloppe qui avait payé les frais d'origine.
final class LikeFees extends BudgetRule {
  const LikeFees(this.transactionId);

  final String transactionId;
}

/// Erreurs du registre budgétaire.
enum BudgetErrorCode {
  envelopeNotFound('ENVELOPE_NOT_FOUND'),
  envelopeArchived('ENVELOPE_ARCHIVED'),
  ruleMismatch('BUDGET_RULE_MISMATCH'),
  noActivePolicy('NO_ACTIVE_POLICY'),
  invalidPolicy('INVALID_POLICY'),
  invalidAmount('INVALID_AMOUNT'),
  sameEnvelope('SAME_ENVELOPE'),
  envelopeNotEmpty('ENVELOPE_NOT_EMPTY'),
  invalidLabel('INVALID_LABEL'),
  idempotencyConflict('IDEMPOTENCY_CONFLICT'),
  inconsistent('BUDGET_INCONSISTENT'),

  /// Sortie de Savings sans justification (D-4, RM-017).
  derogationRequired('DEROGATION_REQUIRED'),
  invalidReason('INVALID_REASON'),

  /// Cycle financier (V0.2 lot 2).
  cycleNotClosable('CYCLE_NOT_CLOSABLE'),
  invalidClosure('INVALID_CLOSURE'),
  invalidStartDay('INVALID_START_DAY'),
  cycleChangePending('CYCLE_CHANGE_PENDING'),

  /// Planification (V0.3 lot 1).
  invalidPlan('INVALID_PLAN'),
  planBreakdownExceeds('PLAN_BREAKDOWN_EXCEEDS'),
  planCycleNotOpen('PLAN_CYCLE_NOT_OPEN'),
  planChanged('PLAN_CHANGED'),
  invalidThresholds('INVALID_THRESHOLDS'),

  /// Rééquilibrage et répartition alternative (V0.3 lot 1).
  proposalChanged('PROPOSAL_CHANGED'),
  alternativeUnavailable('ALTERNATIVE_UNAVAILABLE'),
  alternativeUnchanged('ALTERNATIVE_UNCHANGED'),

  /// Sources et revenus attendus (V0.3 lot 2).
  incomeSourceNotFound('INCOME_SOURCE_NOT_FOUND'),
  incomeSourceDuplicate('INCOME_SOURCE_DUPLICATE'),
  incomeSourceInUse('INCOME_SOURCE_IN_USE'),
  invalidSeason('INVALID_SEASON'),
  invalidExpectedDate('INVALID_EXPECTED_DATE'),
  expectedIncomeClosed('EXPECTED_INCOME_CLOSED'),
  incomeNotEligible('INCOME_NOT_ELIGIBLE'),

  /// Objectifs (V0.4 lot 3).
  goalNotFound('GOAL_NOT_FOUND'),
  goalClosed('GOAL_CLOSED'),
  goalOpen('GOAL_OPEN'),
  goalEnvelopeTaken('GOAL_ENVELOPE_TAKEN'),
  emergencyGoalExists('EMERGENCY_GOAL_EXISTS'),
  invalidGoal('INVALID_GOAL'),
  invalidGoalDate('INVALID_GOAL_DATE'),
  sourceInsufficient('SOURCE_INSUFFICIENT');

  const BudgetErrorCode(this.code);

  final String code;
}

final class BudgetException implements Exception {
  const BudgetException(this.code);

  final BudgetErrorCode code;

  @override
  String toString() => 'BudgetException(${code.code})';
}

/// Port du registre budgétaire, utilisé par les modules portefeuilles et
/// opérations **dans leur unité de travail** (INV-014) : un échec annule
/// aussi l'écriture comptable.
abstract interface class BudgetRegister {
  /// Enveloppes (actives et archivées) dans l'ordre d'affichage : sert au
  /// choix d'enveloppe dans les formulaires des autres modules.
  Future<List<Envelope>> envelopes(String ownerId);

  /// Enveloppes principales, sous-enveloppes de Savings par défaut et
  /// politique initiale (4000/3000/1000/1000/1000) ; idempotent.
  Future<void> ensureDefaults(String ownerId);

  /// Règle avec laquelle [transactionId] a été affectée, ou `null` si elle
  /// n'a pas de mouvement budgétaire (antérieure au registre) : sert de
  /// valeur par défaut à une correction.
  Future<BudgetRule?> ruleOf(String ownerId, String transactionId);

  /// Lignes budgétaires de la transaction [transactionId], déduites de ses
  /// écritures sur des portefeuilles. Idempotent : sans effet si la
  /// transaction a déjà son mouvement.
  ///
  /// Si l'opération fait sortir de l'argent de Savings (position propre ou
  /// sous-enveloppes) vers l'extérieur de Savings, [derogationReason] est
  /// exigée et tracée (D-4) ; sinon `DEROGATION_REQUIRED`.
  Future<void> recordTransaction({
    required String ownerId,
    required String transactionId,
    required BudgetRule rule,
    String? derogationReason,
  });

  /// Contre-passation : lignes exactement opposées à celles de
  /// [originalTransactionId] ; position non affectée si l'original n'avait
  /// pas de mouvement (antérieur au registre).
  Future<void> recordReversal({
    required String ownerId,
    required String reversalTransactionId,
    required String originalTransactionId,
  });
}
