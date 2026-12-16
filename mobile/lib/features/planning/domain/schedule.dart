import 'package:financial_assistant/features/budget/domain/cycle.dart';

/// Échéancier unique (US-079, ADR-094) : lecture seule, l'attendu et le
/// réalisé ne sont jamais additionnés ensemble (AC-079-01).
enum ScheduleOrigin { recurrence, expectedIncome, debt, receivable }

final class ScheduleItem {
  const ScheduleItem({
    required this.origin,
    required this.label,
    required this.incoming,
    required this.route,
    this.dueOn,
    this.expectedMinor,
    this.realizedMinor,
    this.realizedOn,
  }) : assert(
         (realizedMinor == null) == (realizedOn == null) &&
             (realizedOn != null || (dueOn != null && expectedMinor != null)),
         'attendu complet, ou réalisé complet',
       );

  final ScheduleOrigin origin;
  final String label;

  /// Entrée d'argent, sinon sortie.
  final bool incoming;

  /// Écran où agir sur cette ligne.
  final String route;

  /// Date et montant attendus ; absents d'un paiement sans échéance.
  final CivilDay? dueOn;
  final int? expectedMinor;

  /// Opération réelle.
  final int? realizedMinor;
  final CivilDay? realizedOn;

  bool get realized => realizedOn != null;
}

/// Lignes fournies par un module, à partir de ses propres données.
abstract interface class ScheduleSource {
  /// Attendus jusqu'à [to] (retards compris) et réalisés depuis
  /// [realizedFrom]. Des lignes hors de ces bornes sont ignorées.
  Future<List<ScheduleItem>> items(
    String ownerId, {
    required CivilDay today,
    required CivilDay to,
    required CivilDay realizedFrom,
  });
}

final class ScheduleReport {
  ScheduleReport({
    required this.today,
    required CivilDay to,
    required CivilDay realizedFrom,
    required Iterable<ScheduleItem> items,
  }) : late = _expected(items, (d) => d < today),
       upcoming = _expected(items, (d) => d >= today && d <= to),
       realized = [
         for (final i in items)
           if (i.realized && i.realizedOn! >= realizedFrom) i,
       ]..sort((a, b) => b.realizedOn!.compareTo(a.realizedOn!));

  /// Rappel dans l'application.
  static const reminderDays = 7;

  final CivilDay today;

  /// Attendus dont la date est passée, les plus anciens d'abord.
  final List<ScheduleItem> late;
  final List<ScheduleItem> upcoming;

  /// Les plus récents d'abord.
  final List<ScheduleItem> realized;

  int get soon =>
      upcoming.where((i) => i.dueOn! <= today.addDays(reminderDays)).length;

  static List<ScheduleItem> _expected(
    Iterable<ScheduleItem> items,
    bool Function(CivilDay) test,
  ) => [
    for (final i in items)
      if (!i.realized && test(i.dueOn!)) i,
  ]..sort((a, b) => a.dueOn!.compareTo(b.dueOn!));

  /// Total des entrées ou des sorties d'une section.
  static BigInt total(List<ScheduleItem> items, {required bool incoming}) =>
      items
          .where((i) => i.incoming == incoming)
          .fold(
            BigInt.zero,
            (t, i) => t + BigInt.from(i.realizedMinor ?? i.expectedMinor!),
          );
}
