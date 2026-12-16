import 'package:financial_assistant/features/budget/domain/cycle.dart';

/// Récurrences (US-078, ADR-094). Une échéance n'est jamais de l'argent :
/// seule une confirmation crée une opération réelle (AC-078-01).
enum RecurrenceKind {
  expense('EXPENSE'),
  income('INCOME');

  const RecurrenceKind(this.code);

  final String code;

  static RecurrenceKind fromCode(String c) =>
      values.firstWhere((k) => k.code == c);
}

enum RecurrenceUnit {
  week('WEEK'),
  month('MONTH');

  const RecurrenceUnit(this.code);

  final String code;

  static RecurrenceUnit fromCode(String c) =>
      values.firstWhere((u) => u.code == c);
}

/// Dates d'un modèle : toutes les [every] semaines ou tous les [every] mois
/// depuis [firstOn], jusqu'à [endsOn] compris.
final class RecurrenceRule {
  const RecurrenceRule({
    required this.unit,
    required this.every,
    required this.firstOn,
    this.endsOn,
  });

  static const maxEvery = 12;

  final RecurrenceUnit unit;
  final int every;
  final CivilDay firstOn;
  final CivilDay? endsOn;

  /// Échéance de rang [n]. Toujours calculée depuis la première : un mois
  /// court ne décale pas les suivants (31 janvier, 28 février, 31 mars).
  CivilDay _at(int n) {
    if (unit == RecurrenceUnit.week) return firstOn.addDays(7 * every * n);
    final months = firstOn.month - 1 + every * n;
    final year = firstOn.year + months ~/ 12;
    final month = months % 12 + 1;
    final last = DateTime.utc(year, month + 1, 0).day;
    return CivilDay(year, month, firstOn.day < last ? firstOn.day : last);
  }

  /// Échéances jusqu'à [to] compris.
  Iterable<CivilDay> until(CivilDay to) sync* {
    final end = endsOn;
    for (var n = 0; ; n++) {
      final day = _at(n);
      if (day > to || (end != null && day > end)) return;
      yield day;
    }
  }

  bool includes(CivilDay day) => until(day).lastOrNull == day;
}

final class Recurrence {
  const Recurrence({
    required this.id,
    required this.kind,
    required this.label,
    required this.amountMinor,
    required this.rule,
    this.categoryId,
    this.envelopeId,
    this.walletId,
    this.sourceId,
  });

  final String id;
  final RecurrenceKind kind;
  final String label;

  /// Montant prévu d'une échéance non traitée.
  final int amountMinor;
  final RecurrenceRule rule;
  final String? categoryId;

  /// Dépense : enveloppe payeuse (Personal Usage sinon). Revenu : fonds
  /// affectés (répartition standard sinon).
  final String? envelopeId;

  /// Portefeuille proposé à la confirmation.
  final String? walletId;
  final String? sourceId;

  bool endedOn(CivilDay today) => rule.endsOn != null && rule.endsOn! < today;
}

/// Opération réelle active reliée à une échéance.
final class LinkedOperation {
  const LinkedOperation({
    required this.transactionId,
    required this.amountMinor,
    required this.date,
  });

  final String transactionId;

  /// Mouvement du portefeuille, frais compris.
  final int amountMinor;
  final CivilDay date;
}

/// Échéance traitée, telle qu'enregistrée. Ni [operation] ni [skipped] :
/// de nouveau à traiter (lien retiré ou opération annulée).
final class OccurrenceMark {
  const OccurrenceMark({
    required this.recurrenceId,
    required this.dueOn,
    required this.expectedMinor,
    required this.skipped,
    this.operation,
  });

  final String recurrenceId;
  final CivilDay dueOn;
  final int expectedMinor;
  final bool skipped;
  final LinkedOperation? operation;

  bool get settled => skipped || operation != null;
}

enum OccurrenceStatus { late, upcoming, realized, skipped }

final class Occurrence {
  const Occurrence({
    required this.recurrence,
    required this.dueOn,
    required this.expectedMinor,
    required this.status,
    this.operation,
  });

  final Recurrence recurrence;
  final CivilDay dueOn;
  final int expectedMinor;
  final OccurrenceStatus status;
  final LinkedOperation? operation;

  bool get pending =>
      status == OccurrenceStatus.late || status == OccurrenceStatus.upcoming;
}

/// Échéances déduites des modèles et de celles déjà traitées.
final class RecurrenceBook {
  RecurrenceBook(this.recurrences, List<OccurrenceMark> marks)
    : _marks = {
        for (final m in marks)
          if (m.settled) (m.recurrenceId, m.dueOn): m,
      };

  final List<Recurrence> recurrences;
  final Map<(String, CivilDay), OccurrenceMark> _marks;

  /// À traiter jusqu'à [to], et toutes celles déjà traitées, par date.
  List<Occurrence> occurrences(CivilDay today, {required CivilDay to}) {
    final byId = {for (final r in recurrences) r.id: r};
    return [
      for (final r in recurrences)
        for (final day in r.rule.until(to))
          if (!_marks.containsKey((r.id, day)))
            Occurrence(
              recurrence: r,
              dueOn: day,
              expectedMinor: r.amountMinor,
              status: day < today
                  ? OccurrenceStatus.late
                  : OccurrenceStatus.upcoming,
            ),
      for (final m in _marks.values)
        if (byId[m.recurrenceId] case final r?)
          Occurrence(
            recurrence: r,
            dueOn: m.dueOn,
            expectedMinor: m.expectedMinor,
            status: m.skipped
                ? OccurrenceStatus.skipped
                : OccurrenceStatus.realized,
            operation: m.operation,
          ),
    ]..sort((a, b) {
      final byDay = a.dueOn.compareTo(b.dueOn);
      return byDay != 0
          ? byDay
          : a.recurrence.label.compareTo(b.recurrence.label);
    });
  }

  bool settled(String id, CivilDay day) => _marks.containsKey((id, day));
}

enum RecurrenceErrorCode {
  notFound('RECURRENCE_NOT_FOUND'),
  invalidAmount('INVALID_AMOUNT'),
  invalidRule('INVALID_RULE'),
  invalidFirstDate('INVALID_FIRST_DATE'),
  invalidEndDate('INVALID_END_DATE'),
  invalidChoice('INVALID_CHOICE'),
  ended('RECURRENCE_ENDED'),
  occurrenceClosed('OCCURRENCE_CLOSED'),
  operationNotEligible('OPERATION_NOT_ELIGIBLE'),
  idempotencyConflict('IDEMPOTENCY_CONFLICT');

  const RecurrenceErrorCode(this.code);

  final String code;
}

final class RecurrenceException implements Exception {
  const RecurrenceException(this.code);

  final RecurrenceErrorCode code;

  @override
  String toString() => 'RecurrenceException(${code.code})';
}
