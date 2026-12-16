import 'package:financial_assistant/features/budget/application/income_service.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/income.dart';
import 'package:financial_assistant/features/obligations/application/obligation_service.dart';
import 'package:financial_assistant/features/obligations/domain/obligation.dart';
import 'package:financial_assistant/features/planning/application/recurrence_service.dart';
import 'package:financial_assistant/features/planning/domain/recurrence.dart';
import 'package:financial_assistant/features/planning/domain/schedule.dart';

/// Lignes de l'échéancier fournies par chaque module (ADR-094). Placé dans
/// `app`, seule couche qui connaît tous les modules.
final class RecurrenceSchedule implements ScheduleSource {
  const RecurrenceSchedule(this._service);

  final RecurrenceService _service;

  @override
  Future<List<ScheduleItem>> items(
    String ownerId, {
    required CivilDay today,
    required CivilDay to,
    required CivilDay realizedFrom,
  }) async => [
    for (final o in await _service.occurrences(ownerId, to: to))
      if (o.status != OccurrenceStatus.skipped)
        ScheduleItem(
          origin: ScheduleOrigin.recurrence,
          label: o.recurrence.label,
          incoming: o.recurrence.kind == RecurrenceKind.income,
          route: switch (o.operation) {
            final op? => '/operations/${op.transactionId}',
            null => '/recurrences/${o.recurrence.id}/due/${o.dueOn}',
          },
          dueOn: o.dueOn,
          expectedMinor: o.expectedMinor,
          realizedMinor: o.operation?.amountMinor,
          realizedOn: o.operation?.date,
        ),
  ];
}

final class ExpectedIncomeSchedule implements ScheduleSource {
  const ExpectedIncomeSchedule(this._service);

  final IncomeService _service;

  @override
  Future<List<ScheduleItem>> items(
    String ownerId, {
    required CivilDay today,
    required CivilDay to,
    required CivilDay realizedFrom,
  }) async {
    final (:sources, :expected) = await _service.expectations(ownerId);
    final labels = {for (final IncomeSource s in sources) s.id: s.label};
    return [
      for (final ExpectedView v in expected)
        ScheduleItem(
          origin: ScheduleOrigin.expectedIncome,
          label: labels[v.expected.sourceId] ?? 'Revenu',
          incoming: true,
          route: switch (v.received) {
            final r? => '/operations/${r.transactionId}',
            null => '/cycle/income',
          },
          dueOn: v.expected.expectedOn,
          expectedMinor: v.expected.amountMinor,
          realizedMinor: v.received?.amountMinor,
          realizedOn: v.received?.date,
        ),
    ];
  }
}

/// Dettes et prêts : reste dû à l'échéance, et remboursements faits.
final class ObligationSchedule implements ScheduleSource {
  const ObligationSchedule(this._service);

  final ObligationService _service;

  @override
  Future<List<ScheduleItem>> items(
    String ownerId, {
    required CivilDay today,
    required CivilDay to,
    required CivilDay realizedFrom,
  }) async => [
    for (final o in (await _service.report(ownerId)).items) ...[
      if (o.isOpen && o.dueOn != null)
        ScheduleItem(
          origin: _origin(o),
          label: o.counterparty.label,
          incoming: o.kind == ObligationKind.receivable,
          route: '/obligations/${o.id}',
          dueOn: o.dueOn,
          expectedMinor: o.remaining.minor,
        ),
      for (final p in o.operations)
        if (p.role == ObligationRole.payment && !p.cancelled)
          ScheduleItem(
            origin: _origin(o),
            label: o.counterparty.label,
            incoming: o.kind == ObligationKind.receivable,
            route: '/obligations/${o.id}',
            realizedMinor: p.principal.minor + p.charges.minor,
            realizedOn: p.date,
          ),
    ],
  ];

  static ScheduleOrigin _origin(Obligation o) => o.kind == ObligationKind.debt
      ? ScheduleOrigin.debt
      : ScheduleOrigin.receivable;
}
