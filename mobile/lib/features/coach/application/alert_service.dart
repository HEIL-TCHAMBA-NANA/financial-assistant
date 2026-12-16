import 'package:financial_assistant/features/coach/domain/alert.dart';

/// Faits nécessaires aux règles, assemblés par la couche `app`.
abstract interface class CoachFactsSource {
  Future<CoachFacts> facts(String ownerId);
}

abstract interface class CoachRepository {
  Future<bool> spiritualEnabled(String ownerId);

  Future<void> setSpiritual(String ownerId, DateTime at, {required bool on});

  /// Codes des règles désactivées.
  Future<Set<String>> disabledRules(String ownerId);

  Future<void> setRule(
    String ownerId,
    String rule,
    DateTime at, {
    required bool on,
  });

  Future<Set<String>> readKeys(String ownerId);

  Future<void> markRead(String ownerId, Iterable<String> keys, DateTime at);
}

/// Centre d'alertes (V0.5 lot 1, ADR-097). Une alerte ne bloque rien et ne
/// change aucun solde (AC-109-01).
final class AlertService {
  AlertService({
    required this._facts,
    required this._repo,
    DateTime Function()? clock,
  }) : _clock = clock ?? (() => DateTime.now().toUtc());

  final CoachFactsSource _facts;
  final CoachRepository _repo;
  final DateTime Function() _clock;

  Future<AlertReport> report(String ownerId) async {
    final s = await settings(ownerId);
    final read = await _repo.readKeys(ownerId);
    final active = evaluateAlerts(await _facts.facts(ownerId))
        .where((a) => s.active(a.rule));
    return AlertReport(
      unread: [
        for (final a in active)
          if (!read.contains(a.key)) a,
      ],
      read: [
        for (final a in active)
          if (read.contains(a.key)) a,
      ],
    );
  }

  Future<AlertSettings> settings(String ownerId) async => AlertSettings(
    spiritual: await _repo.spiritualEnabled(ownerId),
    disabled: await _repo.disabledRules(ownerId),
  );

  Future<void> markRead(String ownerId, Iterable<Alert> alerts) =>
      _repo.markRead(ownerId, alerts.map((a) => a.key), _clock());

  /// Une règle essentielle reste active (AC-110-01).
  Future<void> setRule(String ownerId, AlertRule rule, {required bool on}) {
    if (rule.essential) throw ArgumentError.value(rule, 'rule');
    return _repo.setRule(ownerId, rule.code, _clock(), on: on);
  }

  Future<void> setSpiritual(String ownerId, {required bool on}) =>
      _repo.setSpiritual(ownerId, _clock(), on: on);
}

final class AlertSettings {
  const AlertSettings({required this.spiritual, required this.disabled});

  final bool spiritual;
  final Set<String> disabled;

  /// Choix du propriétaire pour cette règle seule.
  bool enabled(AlertRule r) => r.essential || !disabled.contains(r.code);

  bool active(AlertRule r) => enabled(r) && (spiritual || !r.spiritual);
}

final class AlertReport {
  const AlertReport({required this.unread, required this.read});

  final List<Alert> unread;

  /// Lues, mais dont la situation dure encore.
  final List<Alert> read;
}
