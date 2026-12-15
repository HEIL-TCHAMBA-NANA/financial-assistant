import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/core/money/allocation.dart'
    show totalBasisPoints;
import 'package:financial_assistant/features/accounting/domain/accounting_ledger.dart';
import 'package:financial_assistant/features/accounting/domain/canonical_payload.dart';
import 'package:financial_assistant/features/budget/application/budget_command.dart';
import 'package:financial_assistant/features/budget/application/budget_repository.dart';
import 'package:financial_assistant/features/budget/domain/adjustment.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/wallets/domain/wallet_lookup.dart';

/// Rééquilibrage (US-056, US-057) et répartition alternative (US-050),
/// ADR-090. Une proposition est un calcul ; seul l'accord du propriétaire
/// écrit, en un mouvement budgétaire unique, sans effet comptable.
final class AdjustmentService {
  AdjustmentService({
    required this._repo,
    required this._ledger,
    required this._wallets,
    required UnitOfWork unitOfWork,
    DateTime Function()? clock,
  }) : _uow = unitOfWork,
       _clock = clock ?? (() => DateTime.now().toUtc());

  final BudgetRepository _repo;
  final AccountingLedger _ledger;
  final WalletLookup _wallets;
  final UnitOfWork _uow;
  final DateTime Function() _clock;

  // --- Rééquilibrage ------------------------------------------------------------

  Future<RebalanceProposal> rebalanceProposal(String ownerId) async {
    final active = {
      for (final w in await _wallets.activeWallets(ownerId)) w.id,
    };
    return RebalanceProposal.of(await _repo.envelopes(ownerId), {
      for (final p in await _repo.positions(ownerId))
        if (active.contains(p.walletId)) (p.walletId, p.envelopeId): p.minor,
    });
  }

  static String _text(List<EnvelopeMove> moves) => [
    for (final m in moves)
      '${m.walletId}/${m.fromEnvelopeId ?? ''}>${m.toEnvelopeId}'
          '=${m.amountMinor}',
  ].join(',');

  /// Applique exactement la proposition acceptée [moves]. Si les positions
  /// ont changé depuis, rien n'est écrit (`PROPOSAL_CHANGED`).
  Future<String> applyRebalance({
    required String ownerId,
    required String idempotencyKey,
    required List<EnvelopeMove> moves,
  }) => _run(
    ownerId,
    idempotencyKey,
    {
      'command': 'apply_rebalance',
      'version': '1',
      'owner_id': ownerId,
      'moves': _text(moves),
    },
    () async {
      final now = await rebalanceProposal(ownerId);
      if (moves.isEmpty || _text(now.moves) != _text(moves)) {
        throw const BudgetException(BudgetErrorCode.proposalChanged);
      }
      return _repo.insertMoves(
        ownerId: ownerId,
        moves: moves,
        note: 'Rééquilibrage accepté',
      );
    },
  );

  // --- Répartition alternative ----------------------------------------------------

  /// Répartition du revenu [transactionId], ou `null` s'il n'a pas été
  /// réparti par la politique (fonds affectés, opération d'un autre type).
  Future<IncomeAllocation?> incomeAllocation(
    String ownerId,
    String transactionId,
  ) => _repo.incomeAllocation(ownerId, transactionId);

  /// Répartit autrement un revenu, une seule fois, avec [basisPoints] par
  /// enveloppe principale (total 10 000). La politique ne change pas.
  /// Réduire la part de Savings exige [derogationReason] (RM-017, D-4).
  Future<String> applyAlternative({
    required String ownerId,
    required String idempotencyKey,
    required String transactionId,
    required Map<String, int> basisPoints,
    String? derogationReason,
  }) {
    final ordered = basisPoints.keys.toList()..sort();
    return _run(
      ownerId,
      idempotencyKey,
      {
        'command': 'apply_allocation_alternative',
        'version': '1',
        'owner_id': ownerId,
        'transaction_id': transactionId,
        'rules': [for (final k in ordered) '$k=${basisPoints[k]}'].join(','),
        'derogation_reason': ?(derogationReason == null
            ? null
            : CanonicalText(derogationReason)),
      },
      () async {
        final a = await _repo.incomeAllocation(ownerId, transactionId);
        if (a == null || a.cancelled || a.hasAlternative) {
          throw const BudgetException(BudgetErrorCode.alternativeUnavailable);
        }
        if (basisPoints.length != a.shares.length ||
            !a.shares.keys.every(basisPoints.containsKey) ||
            basisPoints.values.any((v) => v < 0 || v > totalBasisPoints) ||
            basisPoints.values.fold<int>(0, (t, v) => t + v) !=
                totalBasisPoints) {
          throw const BudgetException(BudgetErrorCode.invalidPolicy);
        }
        final moves = a.movesTo(a.sharesWith(basisPoints));
        if (moves.isEmpty) {
          throw const BudgetException(BudgetErrorCode.alternativeUnchanged);
        }
        final id = await _repo.insertMoves(
          ownerId: ownerId,
          moves: moves,
          note: 'Répartition alternative d\'un revenu',
          derogationReason: derogationReason,
        );
        await _repo.linkAlternative(
          ownerId: ownerId,
          movementId: id,
          incomeMovementId: a.movementId,
        );
        return id;
      },
    );
  }

  Future<String> _run(
    String ownerId,
    String key,
    Map<String, Object> payload,
    Future<String> Function() action,
  ) async => runBudgetCommand(
    receipts: _repo,
    ledger: _ledger,
    unitOfWork: _uow,
    clock: _clock,
    ownerId: ownerId,
    key: key,
    payload: payload,
    action: action,
  );
}
