import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/income.dart';
import 'package:financial_assistant/features/planning/application/recurrence_repository.dart';
import 'package:financial_assistant/features/planning/domain/recurrence.dart';

/// Revenus récurrents, pour l'estimation de fin de cycle (ADR-094).
final class RecurringIncomes implements RecurringIncomeLookup {
  const RecurringIncomes(this._repo);

  final RecurrenceRepository _repo;

  @override
  Future<List<RecurringIncome>> recurringIncomes(
    String ownerId, {
    required CivilDay today,
    required CivilDay to,
  }) async {
    final book = RecurrenceBook(
      await _repo.recurrences(ownerId),
      await _repo.marks(ownerId),
    );
    return [
      for (final o in book.occurrences(today, to: to))
        if (o.recurrence.kind == RecurrenceKind.income &&
            o.status != OccurrenceStatus.skipped)
          (
            dueOn: o.dueOn,
            minor: o.expectedMinor,
            received: o.status == OccurrenceStatus.realized,
          ),
    ];
  }
}
