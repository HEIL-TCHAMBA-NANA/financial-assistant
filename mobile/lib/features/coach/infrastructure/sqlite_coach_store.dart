import 'package:drift/drift.dart';

import 'package:financial_assistant/core/database/app_database.dart'
    show AppDatabase;
import 'package:financial_assistant/features/coach/application/alert_service.dart';

/// Préférences du coach et alertes lues (schéma v15, ADR-097).
final class SqliteCoachStore implements CoachRepository {
  const SqliteCoachStore(this._db);

  final AppDatabase _db;

  static int _ms(DateTime t) => t.toUtc().millisecondsSinceEpoch;

  Future<Set<String>> _strings(String sql, String ownerId) async => {
    for (final r
        in await _db.customSelect(sql, variables: [Variable(ownerId)]).get())
      r.read<String>('v'),
  };

  @override
  Future<bool> spiritualEnabled(String ownerId) async {
    final r = await _db
        .customSelect(
          'SELECT spiritual_enabled AS v FROM coach_preferences '
          'WHERE owner_id = ?',
          variables: [Variable(ownerId)],
        )
        .getSingleOrNull();
    return r == null || r.read<int>('v') == 1;
  }

  @override
  Future<void> setSpiritual(String ownerId, DateTime at, {required bool on}) =>
      _db.customStatement(
        'INSERT INTO coach_preferences (owner_id, spiritual_enabled, '
        'updated_at) VALUES (?, ?, ?) ON CONFLICT (owner_id) DO UPDATE SET '
        'spiritual_enabled = excluded.spiritual_enabled, '
        'updated_at = excluded.updated_at',
        [ownerId, on ? 1 : 0, _ms(at)],
      );

  @override
  Future<Set<String>> disabledRules(String ownerId) => _strings(
    'SELECT rule AS v FROM alert_rule_settings '
    'WHERE owner_id = ? AND enabled = 0',
    ownerId,
  );

  @override
  Future<void> setRule(
    String ownerId,
    String rule,
    DateTime at, {
    required bool on,
  }) => _db.customStatement(
    'INSERT INTO alert_rule_settings (owner_id, rule, enabled, updated_at) '
    'VALUES (?, ?, ?, ?) ON CONFLICT (owner_id, rule) DO UPDATE SET '
    'enabled = excluded.enabled, updated_at = excluded.updated_at',
    [ownerId, rule, on ? 1 : 0, _ms(at)],
  );

  @override
  Future<Set<String>> readKeys(String ownerId) => _strings(
    'SELECT alert_key AS v FROM alert_reads WHERE owner_id = ?',
    ownerId,
  );

  @override
  Future<void> markRead(String ownerId, Iterable<String> keys, DateTime at) =>
      _db.transaction(() async {
        for (final k in keys) {
          await _db.customStatement(
            'INSERT INTO alert_reads (owner_id, alert_key, read_at) '
            'VALUES (?, ?, ?) ON CONFLICT (owner_id, alert_key) DO NOTHING',
            [ownerId, k, _ms(at)],
          );
        }
      });
}
