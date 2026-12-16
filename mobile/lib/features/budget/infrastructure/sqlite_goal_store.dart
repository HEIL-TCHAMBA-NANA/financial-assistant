import 'package:drift/drift.dart';

import 'package:financial_assistant/core/database/app_database.dart'
    show AppDatabase;
import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/features/budget/application/goal_repository.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/goal.dart';

/// Objectifs SQLite (schéma v14, ADR-095).
final class SqliteGoalStore implements GoalRepository {
  SqliteGoalStore(this._db, {this._ids = const SecureUuidGenerator()});

  final AppDatabase _db;
  final IdGenerator _ids;

  static int _ms(DateTime t) => t.toUtc().millisecondsSinceEpoch;

  @override
  Future<List<Goal>> goals(String ownerId) async {
    final versions = <String, List<GoalVersion>>{};
    for (final r
        in await _db
            .customSelect(
              'SELECT * FROM goal_versions WHERE owner_id = ? '
              'ORDER BY goal_id, version',
              variables: [Variable(ownerId)],
            )
            .get()) {
      (versions[r.read<String>('goal_id')] ??= []).add(
        GoalVersion(
          version: r.read<int>('version'),
          status: GoalStatus.fromCode(r.read<String>('status')),
          settings: GoalSettings(
            label: r.read<String>('label'),
            targetMinor: r.read<int?>('target_minor'),
            months: r.read<int?>('months'),
            monthlyMinor: r.read<int?>('monthly_minor'),
            dueOn: switch (r.read<String?>('due_on')) {
              final String s => CivilDay.parse(s),
              null => null,
            },
            priority: GoalPriority.fromRank(r.read<int>('priority')),
          ),
          reserved: BigInt.parse(r.read<String>('reserved_minor')),
          at: DateTime.fromMillisecondsSinceEpoch(
            r.read<int>('created_at'),
            isUtc: true,
          ),
        ),
      );
    }
    return [
      for (final r
          in await _db
              .customSelect(
                'SELECT * FROM goals WHERE owner_id = ? ORDER BY created_at, id',
                variables: [Variable(ownerId)],
              )
              .get())
        Goal(
          id: r.read<String>('id'),
          kind: GoalKind.fromCode(r.read<String>('kind')),
          envelopeId: r.read<String>('envelope_id'),
          versions: versions[r.read<String>('id')]!,
        ),
    ];
  }

  @override
  Future<String> insertGoal({
    required String ownerId,
    required GoalKind kind,
    required String envelopeId,
    required DateTime at,
  }) async {
    final id = _ids.newId();
    await _db.customStatement(
      'INSERT INTO goals (id, owner_id, envelope_id, kind, created_at) '
      'VALUES (?, ?, ?, ?, ?)',
      [id, ownerId, envelopeId, kind.code, _ms(at)],
    );
    return id;
  }

  @override
  Future<void> insertVersion({
    required String ownerId,
    required String goalId,
    required GoalVersion version,
  }) {
    final s = version.settings;
    return _db.customStatement(
      'INSERT INTO goal_versions (goal_id, owner_id, version, status, label, '
      'target_minor, months, monthly_minor, due_on, priority, '
      'reserved_minor, created_at) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [
        goalId,
        ownerId,
        version.version,
        version.status.code,
        s.label,
        s.targetMinor,
        s.months,
        s.monthlyMinor,
        s.dueOn?.toString(),
        s.priority.rank,
        '${version.reserved}',
        _ms(version.at),
      ],
    );
  }
}
