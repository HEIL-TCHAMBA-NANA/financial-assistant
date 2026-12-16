import 'package:drift/drift.dart';

import 'package:financial_assistant/core/database/app_database.dart'
    show AppDatabase;
import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/time/civil_time_zone.dart';
import 'package:financial_assistant/features/budget/application/income_repository.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/income.dart';

/// Sources et revenus attendus SQLite (schéma v11, ADR-091).
final class SqliteIncomeStore implements IncomeRepository {
  SqliteIncomeStore(this._db, {this._ids = const SecureUuidGenerator()});

  final AppDatabase _db;
  final IdGenerator _ids;

  static const _zone = CivilTimeZone.africaDouala;

  static int _ms(DateTime t) => t.toUtc().millisecondsSinceEpoch;
  static DateTime _at(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
  static CivilDay _day(String? on, int ms) =>
      CivilDay.parse(on ?? _zone.dateOf(_at(ms)));

  @override
  Future<List<IncomeSource>> sources(String ownerId) async => [
    for (final r
        in await _db
            .customSelect(
              'SELECT id, label, nature, season_from, season_to, archived_at '
              'FROM income_sources WHERE owner_id = ? '
              'ORDER BY archived_at IS NOT NULL, label_search, id',
              variables: [Variable(ownerId)],
            )
            .get())
      IncomeSource(
        id: r.read<String>('id'),
        label: r.read<String>('label'),
        nature: IncomeNature.fromCode(r.read<String>('nature')),
        season: r.read<int?>('season_from') == null
            ? null
            : Season(r.read<int>('season_from'), r.read<int>('season_to')),
        archived: r.read<int?>('archived_at') != null,
      ),
  ];

  @override
  Future<bool> activeSourceLabelExists(
    String ownerId,
    String labelSearch, {
    String? exceptId,
  }) async =>
      await _db
          .customSelect(
            'SELECT 1 FROM income_sources WHERE owner_id = ? '
            'AND label_search = ? AND archived_at IS NULL AND id IS NOT ?',
            variables: [
              Variable(ownerId),
              Variable(labelSearch),
              Variable(exceptId),
            ],
          )
          .getSingleOrNull() !=
      null;

  @override
  Future<String> insertSource({
    required String ownerId,
    required String label,
    required String labelSearch,
    required IncomeNature nature,
    required Season? season,
    required DateTime at,
  }) async {
    final id = _ids.newId();
    await _db.customStatement(
      'INSERT INTO income_sources (id, owner_id, label, label_search, '
      'nature, season_from, season_to, created_at, updated_at) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [
        id,
        ownerId,
        label,
        labelSearch,
        nature.code,
        season?.from,
        season?.to,
        _ms(at),
        _ms(at),
      ],
    );
    return id;
  }

  @override
  Future<void> updateSource({
    required String sourceId,
    required String label,
    required String labelSearch,
    required IncomeNature nature,
    required Season? season,
    required DateTime at,
  }) => _db.customStatement(
    'UPDATE income_sources SET label = ?, label_search = ?, nature = ?, '
    'season_from = ?, season_to = ?, updated_at = ? WHERE id = ?',
    [
      label,
      labelSearch,
      nature.code,
      season?.from,
      season?.to,
      _ms(at),
      sourceId,
    ],
  );

  @override
  Future<void> setSourceArchived(String sourceId, DateTime? archivedAt) =>
      _db.customStatement(
        'UPDATE income_sources SET archived_at = ? WHERE id = ?',
        [archivedAt == null ? null : _ms(archivedAt), sourceId],
      );

  @override
  Future<List<ExpectedIncome>> expected(String ownerId) async => [
    for (final r
        in await _db
            .customSelect(
              'SELECT id, source_id, amount_minor, expected_on, '
              'cancelled_at, received_transaction_id FROM expected_incomes '
              'WHERE owner_id = ? ORDER BY expected_on, created_at, id',
              variables: [Variable(ownerId)],
            )
            .get())
      ExpectedIncome(
        id: r.read<String>('id'),
        sourceId: r.read<String>('source_id'),
        amountMinor: r.read<int>('amount_minor'),
        expectedOn: CivilDay.parse(r.read<String>('expected_on')),
        cancelled: r.read<int?>('cancelled_at') != null,
        receivedTransactionId: r.read<String?>('received_transaction_id'),
      ),
  ];

  @override
  Future<String> insertExpected({
    required String ownerId,
    required String sourceId,
    required int amountMinor,
    required CivilDay expectedOn,
    required DateTime at,
  }) async {
    final id = _ids.newId();
    await _db.customStatement(
      'INSERT INTO expected_incomes (id, owner_id, source_id, amount_minor, '
      'expected_on, created_at) VALUES (?, ?, ?, ?, ?, ?)',
      [id, ownerId, sourceId, amountMinor, '$expectedOn', _ms(at)],
    );
    return id;
  }

  /// Une attente dont le revenu lié a été annulé perd ce lien.
  @override
  Future<void> cancelExpected(String id, DateTime at) => _db.customStatement(
    'UPDATE expected_incomes SET cancelled_at = ?, '
    'received_transaction_id = NULL WHERE id = ?',
    [_ms(at), id],
  );

  @override
  Future<void> setReceived(String id, String? transactionId) =>
      _db.customStatement(
        'UPDATE expected_incomes SET received_transaction_id = ? WHERE id = ?',
        [transactionId, id],
      );

  @override
  Future<List<RealIncome>> realIncomes(String ownerId) =>
      _db.cachedRead('realIncomes:$ownerId', () => _loadRealIncomes(ownerId));

  Future<List<RealIncome>> _loadRealIncomes(String ownerId) async => [
    for (final r
        in await _db
            .customSelect(
              // Enregistrement daté comme dans le bilan de cycle (D-3).
              'SELECT t.id, t.status, '
              'coalesce(m.created_at, t.recorded_at) AS recorded_at, '
              'cd.occurred_on, '
              'd.corrects, coalesce(rm.created_at, r.recorded_at) '
              'AS reversal_at, '
              'rd.occurred_on AS reversal_on, '
              's.transaction_id IS NOT NULL AS source_set, s.source_id, '
              '(SELECT sum(p.amount_minor) FROM journal_entries e '
              'JOIN postings p ON p.entry_id = e.id '
              'JOIN accounts a ON a.id = p.account_id '
              "WHERE e.transaction_id = t.id AND a.function = 'WALLET' "
              "AND p.side = 'DEBIT') AS amount "
              'FROM transactions t '
              'LEFT JOIN transaction_civil_dates cd '
              'ON cd.transaction_id = t.id '
              'LEFT JOIN transaction_details d ON d.transaction_id = t.id '
              'LEFT JOIN transactions r ON r.reversal_of = t.id '
              'LEFT JOIN budget_movements m ON m.transaction_id = t.id '
              'LEFT JOIN budget_movements rm ON rm.transaction_id = r.id '
              'LEFT JOIN transaction_civil_dates rd '
              'ON rd.transaction_id = r.id '
              'LEFT JOIN income_transaction_sources s '
              'ON s.transaction_id = t.id '
              "WHERE t.owner_id = ? AND t.kind = 'INCOME' "
              "AND t.status IN ('POSTED', 'REVERSED') "
              'ORDER BY t.occurred_at DESC, t.recorded_at DESC, t.id',
              variables: [Variable(ownerId)],
            )
            .get())
      RealIncome(
        transactionId: r.read<String>('id'),
        amountMinor: r.read<int>('amount'),
        date: _day(r.read<String?>('occurred_on'), r.read<int>('recorded_at')),
        recordedAt: _at(r.read<int>('recorded_at')),
        active: r.read<String>('status') == 'POSTED',
        corrects: r.read<String?>('corrects'),
        reversedOn: r.read<int?>('reversal_at') == null
            ? null
            : _day(r.read<String?>('reversal_on'), r.read<int>('reversal_at')),
        reversedAt: r.read<int?>('reversal_at') == null
            ? null
            : _at(r.read<int>('reversal_at')),
        sourceId: r.read<String?>('source_id'),
        sourceSet: r.read<int>('source_set') == 1,
      ),
  ];

  @override
  Future<void> setTransactionSource({
    required String ownerId,
    required String transactionId,
    required String? sourceId,
    required DateTime at,
  }) => _db.customStatement(
    'INSERT INTO income_transaction_sources '
    '(transaction_id, owner_id, source_id, updated_at) VALUES (?, ?, ?, ?) '
    'ON CONFLICT (transaction_id) DO UPDATE SET '
    'source_id = excluded.source_id, updated_at = excluded.updated_at',
    [transactionId, ownerId, sourceId, _ms(at)],
  );
}
