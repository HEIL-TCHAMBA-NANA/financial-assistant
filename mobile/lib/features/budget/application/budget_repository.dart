import 'package:financial_assistant/core/commands/receipt_store.dart';
import 'package:financial_assistant/features/budget/domain/adjustment.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';

/// Somme exacte des lignes d'une position (portefeuille × enveloppe, ou
/// non affectée si [envelopeId] est nul).
typedef PositionSum = ({String walletId, String? envelopeId, BigInt minor});

/// Stockage du module budget (schéma v6), hors registre des mouvements
/// issus des écritures (voir `BudgetRegister`).
abstract interface class BudgetRepository implements ReceiptStore {
  Future<List<Envelope>> envelopes(String ownerId);

  Future<Envelope?> envelope(String ownerId, String envelopeId);

  Future<AllocationPolicy?> activePolicy(String ownerId);

  /// Toutes les versions, de la plus récente à la plus ancienne.
  Future<List<AllocationPolicy>> policies(String ownerId);

  /// Positions non nulles, toutes enveloppes et portefeuilles confondus.
  Future<List<PositionSum>> positions(String ownerId);

  /// Mouvement purement budgétaire dont les lignes s'annulent (INV-008).
  Future<String> insertReallocation({
    required String ownerId,
    required String walletId,
    required String? fromEnvelopeId,
    required String? toEnvelopeId,
    required int amountMinor,
    String? note,
    String? derogationReason,
    required DateTime at,
  });

  /// Plusieurs déplacements en un seul mouvement budgétaire (AC-057-01).
  Future<String> insertMoves({
    required String ownerId,
    required List<EnvelopeMove> moves,
    required String note,
    String? derogationReason,
  });

  /// Répartition par politique du revenu [transactionId] (US-050).
  Future<IncomeAllocation?> incomeAllocation(
    String ownerId,
    String transactionId,
  );

  Future<void> linkAlternative({
    required String ownerId,
    required String movementId,
    required String incomeMovementId,
  });

  /// Remplace la politique active par une nouvelle version (RM-020).
  Future<String> insertPolicyVersion({
    required String ownerId,
    required RoundingMode rounding,
    required List<({String envelopeId, int basisPoints})> rules,
    required DateTime at,
  });

  Future<String> insertSubEnvelope({
    required String ownerId,
    required String label,
    required DateTime at,
  });

  Future<void> renameEnvelope(String envelopeId, String label);

  Future<void> setArchived(String envelopeId, DateTime? at);
}
