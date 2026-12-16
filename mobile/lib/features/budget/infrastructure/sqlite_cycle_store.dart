import 'package:drift/drift.dart';

import 'package:financial_assistant/core/database/app_database.dart'
    show AppDatabase;
import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/time/civil_time_zone.dart';
import 'package:financial_assistant/features/budget/application/cycle_repository.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/cycle_ledger.dart';

/// Cycle financier SQLite (schéma v7, ADR-084).
final class SqliteCycleStore implements CycleRepository {
  SqliteCycleStore(this._db, {this._ids = const SecureUuidGenerator()});

  final AppDatabase _db;
  final IdGenerator _ids;

  static const _zone = CivilTimeZone.africaDouala;

  static int _ms(DateTime t) => t.toUtc().millisecondsSinceEpoch;
  static DateTime _at(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

  @override
  Future<List<CycleSetting>> settings(String ownerId) async => [
    for (final r
        in await _db
            .customSelect(
              'SELECT start_day, effective_from FROM cycle_settings '
              'WHERE owner_id = ? ORDER BY effective_from',
              variables: [Variable(ownerId)],
            )
            .get())
      CycleSetting(
        startDay: r.read<int>('start_day'),
        effectiveFrom: CivilDay.parse(r.read<String>('effective_from')),
      ),
  ];

  @override
  Future<void> insertSetting({
    required String ownerId,
    required int startDay,
    required CivilDay effectiveFrom,
    required DateTime at,
  }) => _db.customStatement(
    'INSERT INTO cycle_settings (id, owner_id, start_day, effective_from, '
    'created_at) VALUES (?, ?, ?, ?, ?)',
    [_ids.newId(), ownerId, startDay, effectiveFrom.toString(), _ms(at)],
  );

  @override
  Future<Map<String, CarryRule>> carryRules(String ownerId) async => {
    for (final r
        in await _db
            .customSelect(
              'SELECT envelope_id, rule FROM envelope_carry_rules WHERE owner_id = ?',
              variables: [Variable(ownerId)],
            )
            .get())
      r.read<String>('envelope_id'): CarryRule.fromCode(r.read<String>('rule')),
  };

  @override
  Future<List<ClosureRecord>> closures(String ownerId) async {
    final out = <ClosureRecord>[];
    for (final c
        in await _db
            .customSelect(
              'SELECT id, cycle_start, cycle_end, closed_at FROM cycle_closures '
              'WHERE owner_id = ? ORDER BY cycle_start',
              variables: [Variable(ownerId)],
            )
            .get()) {
      final id = c.read<String>('id');
      final lines = [
        for (final l
            in await _db
                .customSelect(
                  'SELECT envelope_id, opening, inflows, outflows, to_savings, '
                  'retained, overrun_cause FROM cycle_closure_lines '
                  'WHERE closure_id = ? ORDER BY line_no',
                  variables: [Variable(id)],
                )
                .get())
          ClosureLine(
            envelopeId: l.read<String?>('envelope_id'),
            opening: BigInt.parse(l.read<String>('opening')),
            inflows: BigInt.parse(l.read<String>('inflows')),
            outflows: BigInt.parse(l.read<String>('outflows')),
            toSavings: BigInt.parse(l.read<String>('to_savings')),
            retained: BigInt.parse(l.read<String>('retained')),
            overrunCause: switch (l.read<String?>('overrun_cause')) {
              final String c => OverrunCause.fromCode(c),
              null => null,
            },
          ),
      ];
      out.add(
        ClosureRecord(
          id: id,
          cycle: Cycle(
            CivilDay.parse(c.read<String>('cycle_start')),
            CivilDay.parse(c.read<String>('cycle_end')),
          ),
          closedAt: _at(c.read<int>('closed_at')),
          lines: lines,
        ),
      );
    }
    return out;
  }

  @override
  Future<List<LineFact>> lineFacts(String ownerId) =>
      _db.cachedRead('lineFacts:$ownerId', () => _loadLineFacts(ownerId));

  Future<List<LineFact>> _loadLineFacts(String ownerId) async {
    final rows = await _db
        .customSelect(
          'SELECT m.id, m.kind, m.created_at, cd.occurred_on, '
          'k.cycle_start AS sweep_of, l.wallet_id, l.envelope_id, '
          'l.amount_minor '
          'FROM budget_lines l '
          'JOIN budget_movements m ON m.id = l.movement_id '
          'LEFT JOIN transaction_civil_dates cd '
          '  ON cd.transaction_id = m.transaction_id '
          'LEFT JOIN closure_movements cm ON cm.movement_id = m.id '
          'LEFT JOIN cycle_closures k ON k.id = cm.closure_id '
          'WHERE l.owner_id = ? ORDER BY m.created_at, m.id, l.line_no',
          variables: [Variable(ownerId)],
        )
        .get();
    return [
      for (final r in rows)
        LineFact(
          movementId: r.read<String>('id'),
          kind: r.read<String>('kind'),
          walletId: r.read<String>('wallet_id'),
          envelopeId: r.read<String?>('envelope_id'),
          minor: r.read<int>('amount_minor'),
          date: CivilDay.parse(
            r.read<String?>('occurred_on') ??
                _zone.dateOf(_at(r.read<int>('created_at'))),
          ),
          recordedAt: _at(r.read<int>('created_at')),
          sweepOf: switch (r.read<String?>('sweep_of')) {
            final String s => CivilDay.parse(s),
            null => null,
          },
        ),
    ];
  }

  @override
  Future<String> insertClosure({
    required String ownerId,
    required Cycle cycle,
    required DateTime closedAt,
    required List<ClosureLine> lines,
  }) async {
    final id = _ids.newId();
    await _db.customStatement(
      'INSERT INTO cycle_closures (id, owner_id, cycle_start, cycle_end, '
      'closed_at) VALUES (?, ?, ?, ?, ?)',
      [
        id,
        ownerId,
        cycle.start.toString(),
        cycle.end.toString(),
        _ms(closedAt),
      ],
    );
    var n = 0;
    for (final l in lines) {
      await _db.customStatement(
        'INSERT INTO cycle_closure_lines (closure_id, line_no, owner_id, '
        'envelope_id, opening, inflows, outflows, closing, to_savings, '
        'retained, overrun_cause) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          id,
          ++n,
          ownerId,
          l.envelopeId,
          '${l.opening}',
          '${l.inflows}',
          '${l.outflows}',
          '${l.closing}',
          '${l.toSavings}',
          '${l.retained}',
          l.overrunCause?.code,
        ],
      );
    }
    return id;
  }

  @override
  Future<void> linkClosureMovement({
    required String ownerId,
    required String closureId,
    required String movementId,
  }) => _db.customStatement(
    'INSERT INTO closure_movements (closure_id, movement_id, owner_id) '
    'VALUES (?, ?, ?)',
    [closureId, movementId, ownerId],
  );

  @override
  Future<List<DerogationRecord>> derogations(String ownerId) async => [
    for (final r
        in await _db
            .customSelect(
              'SELECT d.movement_id, d.amount_minor, d.reason, d.created_at, '
              'cd.occurred_on, coalesce(x.essential, 0) AS essential, '
              'EXISTS (SELECT 1 FROM budget_movements r '
              'WHERE r.reversal_of = m.id) AS cancelled '
              'FROM derogations d '
              'JOIN budget_movements m ON m.id = d.movement_id '
              'LEFT JOIN transaction_civil_dates cd '
              '  ON cd.transaction_id = m.transaction_id '
              'LEFT JOIN transaction_details t '
              '  ON t.transaction_id = m.transaction_id '
              'LEFT JOIN category_essentials x '
              '  ON x.category_id = t.category_id '
              'WHERE d.owner_id = ? ORDER BY d.created_at DESC, d.id',
              variables: [Variable(ownerId)],
            )
            .get())
      DerogationRecord(
        movementId: r.read<String>('movement_id'),
        amountMinor: r.read<int>('amount_minor'),
        reason: r.read<String>('reason'),
        createdAt: _at(r.read<int>('created_at')),
        date: CivilDay.parse(
          r.read<String?>('occurred_on') ??
              _zone.dateOf(_at(r.read<int>('created_at'))),
        ),
        essential: r.read<int>('essential') == 1,
        cancelled: r.read<int>('cancelled') == 1,
      ),
  ];
}
