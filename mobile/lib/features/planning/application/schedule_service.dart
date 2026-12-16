import 'package:financial_assistant/core/time/civil_time_zone.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/planning/domain/schedule.dart';

/// Échéancier (US-079) : assemble les lignes des modules, n'écrit rien.
final class ScheduleService {
  ScheduleService(this._sources, {DateTime Function()? clock})
    : _clock = clock ?? (() => DateTime.now().toUtc());

  final List<ScheduleSource> _sources;
  final DateTime Function() _clock;

  /// Profondeur du réalisé affiché.
  static const realizedDays = 30;

  Future<ScheduleReport> report(String ownerId, {int days = 30}) async {
    final today = CivilDay.parse(CivilTimeZone.africaDouala.dateOf(_clock()));
    final to = today.addDays(days);
    final from = today.addDays(-realizedDays);
    return ScheduleReport(
      today: today,
      to: to,
      realizedFrom: from,
      items: [
        for (final s in _sources)
          ...await s.items(ownerId, today: today, to: to, realizedFrom: from),
      ],
    );
  }
}
