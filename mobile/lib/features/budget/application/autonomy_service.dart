import 'package:financial_assistant/features/budget/application/budget_service.dart';
import 'package:financial_assistant/features/budget/application/goal_service.dart';
import 'package:financial_assistant/features/budget/domain/autonomy.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/budget/domain/income_outlook.dart';

/// Autonomie et patrimoine net (V0.4 lot 4, ADR-096). Lecture seule.
final class AutonomyService {
  const AutonomyService({
    required this._budget,
    required this._goals,
    required this._incomes,
    required this._obligations,
  });

  final BudgetService _budget;
  final GoalService _goals;
  final IncomeOutlookSource _incomes;
  final ObligationTotalsLookup _obligations;

  Future<AutonomyReport> report(String ownerId) async {
    final overview = await _budget.overview(ownerId);
    final goals = await _goals.report(ownerId);
    final today = goals.today;
    final outlook = await _incomes.outlook(
      ownerId,
      // Un cycle dure au plus 31 jours.
      to: today.addDays(31 * AutonomyReport.horizon),
    );
    final policy = (await _budget.policies(ownerId))
        .reduce((a, b) => a.version > b.version ? a : b);

    BigInt? position(bool Function(Envelope) test) => overview.envelopes
        .where(
          (b) => !b.envelope.isMain && !b.envelope.archived && test(b.envelope),
        )
        .firstOrNull
        ?.total
        .minor;
    bool named(Envelope e, String label) =>
        e.label.trim().toLowerCase() == label.toLowerCase();
    final emergencyGoal = goals.emergency;
    final emergencyId = emergencyGoal?.goal.envelopeId;
    final emergency = emergencyId == null
        ? position((e) => named(e, emergencyEnvelopeLabel))
        : position((e) => e.id == emergencyId);
    final transition = position(
      (e) => e.id != emergencyId && named(e, transitionEnvelopeLabel),
    );
    return AutonomyReport(
      today: today,
      needs: emergencyGoal?.needs ?? goals.observedNeeds,
      reserves: Reserves(
        available: overview.available.minor,
        transition: transition,
        emergency: emergency,
        otherSavings:
            overview.savingsTotal.minor -
            (transition ?? BigInt.zero) -
            (emergency ?? BigInt.zero),
        tithe: overview.tithe.minor,
        unassigned: overview.unassignedTotal.minor,
      ),
      outlook: outlook.next(AutonomyReport.horizon),
      incomeBasisPoints: policy.rules
          .where((r) => availableEnvelopes.contains(r.envelope.code))
          .fold(0, (t, r) => t + r.basisPoints),
      netWorth: NetWorth(
        treasury: overview.treasury.minor,
        obligations: await _obligations.totals(ownerId),
      ),
    );
  }
}
