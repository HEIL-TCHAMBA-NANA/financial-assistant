import 'package:financial_assistant/features/budget/application/budget_service.dart';
import 'package:financial_assistant/features/budget/application/plan_service.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/purchases/application/purchase_service.dart';

/// Enveloppes, budget du cycle et catégories pour évaluer un achat
/// (ADR-098). Placé dans `app`, seule couche qui connaît tous les modules.
final class AppPurchaseContext implements PurchaseContextSource {
  const AppPurchaseContext({required this._budget, required this._plans});

  final BudgetService _budget;
  final PlanService _plans;

  @override
  Future<PurchaseContext> context(String ownerId) async {
    final o = await _budget.overview(ownerId);
    final plan = await _plans.report(ownerId);
    return (
      envelopes: [
        for (final b in o.envelopes)
          if (!b.envelope.archived && b.envelope.code != EnvelopeCode.tithe)
            (
              id: b.envelope.id,
              label: b.envelope.isMain
                  ? b.envelope.label
                  : 'Savings › ${b.envelope.label}',
              balance: b.total.minor,
              plannedRemaining: plan.of(b.envelope.id)?.remaining,
            ),
      ],
      categories: [
        for (final c in plan.categories)
          if (!c.archived) (id: c.id, label: c.label, essential: c.essential),
      ],
      defaultEnvelopeId: o.envelopes
          .firstWhere((b) => b.envelope.code == EnvelopeCode.personalUsage)
          .envelope
          .id,
    );
  }
}
