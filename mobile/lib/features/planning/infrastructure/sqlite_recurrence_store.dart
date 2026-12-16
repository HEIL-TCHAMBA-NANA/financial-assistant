import 'package:drift/drift.dart';

import 'package:financial_assistant/core/database/app_database.dart'
    show AppDatabase;
import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/planning/application/recurrence_repository.dart';
import 'package:financial_assistant/features/planning/domain/recurrence.dart';

/// Récurrences SQLite (schéma v13, ADR-094).
final class SqliteRecurrenceStore implements RecurrenceRepository {
  SqliteRecurrenceStore(this._db, {this._ids = const SecureUuidGenerator()});

  final AppDatabase _db;
  final IdGenerator _ids;

  static int _ms(DateTime t) => t.toUtc().millisecondsSinceEpoch;

  /// Mouvement du portefeuille d'une opération `t`, frais compris.
  static const _walletAmount =
      '(SELECT sum(p.amount_minor) FROM journal_entries e '
      'JOIN postings p ON p.entry_id = e.id '
      'JOIN accounts a ON a.id = p.account_id '
      "WHERE e.transaction_id = t.id AND a.function = 'WALLET')";

  static LinkedOperation _operation(QueryRow r) => LinkedOperation(
    transactionId: r.read<String>('tx_id'),
    amountMinor: r.read<int>('amount'),
    date: CivilDay.parse(r.read<String>('occurred_on')),
  );

  @override
  Future<List<Recurrence>> recurrences(String ownerId) async => [
    for (final r
        in await _db
            .customSelect(
              'SELECT * FROM recurrences WHERE owner_id = ? '
              'ORDER BY created_at, id',
              variables: [Variable(ownerId)],
            )
            .get())
      Recurrence(
        id: r.read<String>('id'),
        kind: RecurrenceKind.fromCode(r.read<String>('kind')),
        label: r.read<String>('label'),
        amountMinor: r.read<int>('amount_minor'),
        rule: RecurrenceRule(
          unit: RecurrenceUnit.fromCode(r.read<String>('unit')),
          every: r.read<int>('every'),
          firstOn: CivilDay.parse(r.read<String>('first_on')),
          endsOn: switch (r.read<String?>('ends_on')) {
            final String s => CivilDay.parse(s),
            null => null,
          },
        ),
        categoryId: r.read<String?>('category_id'),
        envelopeId: r.read<String?>('envelope_id'),
        walletId: r.read<String?>('wallet_id'),
        sourceId: r.read<String?>('source_id'),
      ),
  ];

  @override
  Future<String> insert({
    required String ownerId,
    required Recurrence draft,
    required DateTime at,
  }) async {
    final id = _ids.newId();
    await _db.customStatement(
      'INSERT INTO recurrences (id, owner_id, kind, label, amount_minor, '
      'unit, every, first_on, ends_on, category_id, envelope_id, wallet_id, '
      'source_id, created_at, updated_at) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [
        id,
        ownerId,
        draft.kind.code,
        draft.label,
        draft.amountMinor,
        draft.rule.unit.code,
        draft.rule.every,
        '${draft.rule.firstOn}',
        draft.rule.endsOn?.toString(),
        draft.categoryId,
        draft.envelopeId,
        draft.walletId,
        draft.sourceId,
        _ms(at),
        _ms(at),
      ],
    );
    return id;
  }

  @override
  Future<void> update(Recurrence r, DateTime at) => _db.customStatement(
    'UPDATE recurrences SET label = ?, amount_minor = ?, ends_on = ?, '
    'category_id = ?, envelope_id = ?, wallet_id = ?, source_id = ?, '
    'updated_at = ? WHERE id = ?',
    [
      r.label,
      r.amountMinor,
      r.rule.endsOn?.toString(),
      r.categoryId,
      r.envelopeId,
      r.walletId,
      r.sourceId,
      _ms(at),
      r.id,
    ],
  );

  @override
  Future<List<OccurrenceMark>> marks(String ownerId) async => [
    for (final r
        in await _db
            .customSelect(
              // Suit la chaîne des corrections depuis l'opération reliée.
              'WITH RECURSIVE versions (linked_id, tx_id) AS ('
              'SELECT transaction_id, transaction_id '
              'FROM recurrence_occurrences '
              'WHERE owner_id = ?1 AND transaction_id IS NOT NULL '
              'UNION SELECT v.linked_id, d.transaction_id FROM versions v '
              'JOIN transaction_details d ON d.corrects = v.tx_id) '
              'SELECT o.recurrence_id, o.due_on, o.expected_minor, '
              'o.skipped_at, t.id AS tx_id, cd.occurred_on, '
              '$_walletAmount AS amount '
              'FROM recurrence_occurrences o '
              'LEFT JOIN (SELECT v.linked_id, x.id FROM versions v '
              "JOIN transactions x ON x.id = v.tx_id AND x.status = 'POSTED') "
              't ON t.linked_id = o.transaction_id '
              'LEFT JOIN transaction_civil_dates cd '
              'ON cd.transaction_id = t.id '
              'WHERE o.owner_id = ?1 ORDER BY o.due_on',
              variables: [Variable(ownerId)],
            )
            .get())
      OccurrenceMark(
        recurrenceId: r.read<String>('recurrence_id'),
        dueOn: CivilDay.parse(r.read<String>('due_on')),
        expectedMinor: r.read<int>('expected_minor'),
        skipped: r.read<int?>('skipped_at') != null,
        operation: r.read<String?>('tx_id') == null ? null : _operation(r),
      ),
  ];

  @override
  Future<void> setMark({
    required String ownerId,
    required String recurrenceId,
    required CivilDay dueOn,
    required int expectedMinor,
    required DateTime at,
    String? transactionId,
    bool skipped = false,
  }) => _db.customStatement(
    'INSERT INTO recurrence_occurrences (recurrence_id, owner_id, due_on, '
    'expected_minor, transaction_id, skipped_at, updated_at) '
    'VALUES (?, ?, ?, ?, ?, ?, ?) '
    'ON CONFLICT (recurrence_id, due_on) DO UPDATE SET '
    'expected_minor = excluded.expected_minor, '
    'transaction_id = excluded.transaction_id, '
    'skipped_at = excluded.skipped_at, updated_at = excluded.updated_at',
    [
      recurrenceId,
      ownerId,
      '$dueOn',
      expectedMinor,
      transactionId,
      skipped ? _ms(at) : null,
      _ms(at),
    ],
  );

  @override
  Future<List<LinkedOperation>> operations(
    String ownerId,
    RecurrenceKind kind,
  ) async => [
    for (final r
        in await _db
            .customSelect(
              'SELECT t.id AS tx_id, cd.occurred_on, $_walletAmount AS amount '
              'FROM transactions t '
              'JOIN transaction_civil_dates cd ON cd.transaction_id = t.id '
              "WHERE t.owner_id = ? AND t.kind = ? AND t.status = 'POSTED' "
              'AND NOT EXISTS (SELECT 1 FROM expected_incomes x '
              'WHERE x.received_transaction_id = t.id) '
              'ORDER BY cd.occurred_on DESC, t.recorded_at DESC, t.id',
              variables: [Variable(ownerId), Variable(kind.code)],
            )
            .get())
      _operation(r),
  ];
}
