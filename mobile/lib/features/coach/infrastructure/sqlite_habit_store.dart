import 'package:drift/drift.dart';

import 'package:financial_assistant/core/database/app_database.dart'
    show AppDatabase;
import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/time/civil_time_zone.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/coach/application/habit_service.dart';
import 'package:financial_assistant/features/coach/domain/habits.dart';

/// Niveau, engagements et bilans (schéma v17, ADR-099), et faits lus dans
/// les registres sans jamais y écrire.
final class SqliteHabitStore implements HabitRepository {
  const SqliteHabitStore(this._db, {this._ids = const SecureUuidGenerator()});

  final AppDatabase _db;
  final IdGenerator _ids;

  static const _zone = CivilTimeZone.africaDouala;

  static int _ms(DateTime t) => t.toUtc().millisecondsSinceEpoch;
  static DateTime _time(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
  static CivilDay _day(int ms) => CivilDay.parse(_zone.dateOf(_time(ms)));

  Future<List<QueryRow>> _rows(String sql, String ownerId) =>
      _db.customSelect(sql, variables: [Variable(ownerId)]).get();

  @override
  Future<CoachLevel?> level(String ownerId) async {
    final rows = await _rows(
      'SELECT level FROM coach_levels WHERE owner_id = ?',
      ownerId,
    );
    if (rows.isEmpty) return null;
    final code = rows.single.read<String>('level');
    return CoachLevel.values.where((l) => l.code == code).firstOrNull;
  }

  @override
  Future<void> setLevel(String ownerId, CoachLevel? level, DateTime at) =>
      _db.customStatement(
        'INSERT INTO coach_levels (owner_id, level, updated_at) '
        'VALUES (?, ?, ?) ON CONFLICT (owner_id) DO UPDATE SET '
        'level = excluded.level, updated_at = excluded.updated_at',
        [ownerId, level?.code ?? 'ADAPTIVE', _ms(at)],
      );

  @override
  Future<Map<HabitKind, DateTime>> commitments(String ownerId) async => {
    for (final r in await _rows(
      'SELECT kind, started_at FROM commitments '
      'WHERE owner_id = ? AND ended_at IS NULL ORDER BY started_at, id',
      ownerId,
    ))
      HabitKind.fromCode(r.read<String>('kind')): _time(
        r.read<int>('started_at'),
      ),
  };

  @override
  Future<void> startCommitment(String ownerId, HabitKind kind, DateTime at) =>
      _db.customStatement(
        'INSERT INTO commitments (id, owner_id, kind, started_at) '
        'VALUES (?, ?, ?, ?) '
        'ON CONFLICT (owner_id, kind) WHERE ended_at IS NULL DO NOTHING',
        [_ids.newId(), ownerId, kind.code, _ms(at)],
      );

  @override
  Future<void> endCommitment(String ownerId, HabitKind kind, DateTime at) =>
      _db.customStatement(
        // Une horloge reculée ne doit pas empêcher d'arrêter.
        'UPDATE commitments SET ended_at = max(started_at, ?) '
        'WHERE owner_id = ? AND kind = ? AND ended_at IS NULL',
        [_ms(at), ownerId, kind.code],
      );

  @override
  Future<List<ReviewRecord>> reviews(String ownerId, ReviewKind kind) async => [
    for (final r
        in await _db
            .customSelect(
              'SELECT period_start, note, reviewed_at FROM financial_reviews '
              'WHERE owner_id = ? AND kind = ? ORDER BY period_start DESC',
              variables: [Variable(ownerId), Variable(kind.code)],
            )
            .get())
      (
        start: CivilDay.parse(r.read<String>('period_start')),
        note: r.read<String?>('note'),
        at: _time(r.read<int>('reviewed_at')),
      ),
  ];

  @override
  Future<void> saveReview(
    String ownerId,
    ReviewKind kind,
    CivilDay start,
    String? note,
    DateTime at,
  ) => _db.customStatement(
    'INSERT INTO financial_reviews (owner_id, kind, period_start, note, '
    'reviewed_at) VALUES (?, ?, ?, ?, ?) '
    'ON CONFLICT (owner_id, kind, period_start) DO NOTHING',
    [ownerId, kind.code, '$start', note, _ms(at)],
  );

  /// Jours avec une opération du propriétaire, ou confirmés sans opération.
  Future<Set<CivilDay>> coveredDays(String ownerId) async => {
    for (final r in await _rows(
      'SELECT DISTINCT cd.occurred_on AS v FROM transaction_civil_dates cd '
      'JOIN transactions t ON t.id = cd.transaction_id '
      "WHERE t.owner_id = ? AND t.status = 'POSTED' AND t.kind <> 'REVERSAL'",
      ownerId,
    ))
      CivilDay.parse(r.read<String>('v')),
    for (final r in await reviews(ownerId, ReviewKind.day)) r.start,
  };

  /// Portefeuilles actifs et jours de vérification de leur solde.
  Future<List<WalletChecks>> walletChecks(String ownerId) async {
    final checks = <String, Set<CivilDay>>{};
    for (final r in await _rows(
      'SELECT wallet_id, checked_at FROM reconciliations WHERE owner_id = ?',
      ownerId,
    )) {
      (checks[r.read<String>('wallet_id')] ??= {}).add(
        _day(r.read<int>('checked_at')),
      );
    }
    return [
      for (final r in await _rows(
        'SELECT w.id, w.label, w.created_at FROM wallets w '
        'JOIN accounts a ON a.id = w.account_id '
        'WHERE w.owner_id = ? AND a.archived_at IS NULL '
        'ORDER BY w.created_at, w.id',
        ownerId,
      ))
        (
          id: r.read<String>('id'),
          label: r.read<String>('label'),
          since: _day(r.read<int>('created_at')),
          checkedOn: checks[r.read<String>('id')] ?? const {},
        ),
    ];
  }

  /// Sous-enveloppes ayant reçu de l'argent pendant [c], hors annulations
  /// et remboursements.
  Future<Set<String>> fundedEnvelopes(String ownerId, Cycle c) async => {
    for (final r in await _rows(
      'SELECT l.envelope_id, m.created_at, cd.occurred_on '
      'FROM budget_lines l JOIN budget_movements m ON m.id = l.movement_id '
      'LEFT JOIN transaction_civil_dates cd '
      'ON cd.transaction_id = m.transaction_id '
      'WHERE m.owner_id = ? AND l.amount_minor > 0 '
      "AND l.envelope_id IS NOT NULL AND m.kind NOT IN ('REFUND', "
      "'REVERSAL', 'MIGRATION_INIT') AND NOT EXISTS (SELECT 1 "
      'FROM budget_movements r WHERE r.reversal_of = m.id)',
      ownerId,
    ))
      if (c.contains(switch (r.read<String?>('occurred_on')) {
        final String s => CivilDay.parse(s),
        null => _day(r.read<int>('created_at')),
      }))
        r.read<String>('envelope_id'),
  };
}
