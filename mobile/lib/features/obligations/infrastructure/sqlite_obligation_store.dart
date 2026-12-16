import 'package:drift/drift.dart';

import 'package:financial_assistant/core/database/app_database.dart'
    show AppDatabase;
import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/accounting/domain/transaction_kind.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/obligations/application/obligation_repository.dart';
import 'package:financial_assistant/features/obligations/domain/obligation.dart';

/// Dettes et créances SQLite (schéma v12, ADR-093).
final class SqliteObligationStore implements ObligationRepository {
  SqliteObligationStore(this._db, {this._ids = const SecureUuidGenerator()});

  final AppDatabase _db;
  final IdGenerator _ids;

  static int _ms(DateTime t) => t.toUtc().millisecondsSinceEpoch;

  static Counterparty _counterparty(QueryRow r) =>
      Counterparty(id: r.read<String>('id'), label: r.read<String>('label'));

  @override
  Future<List<Counterparty>> counterparties(String ownerId) async => [
    for (final r
        in await _db
            .customSelect(
              'SELECT id, label FROM counterparties WHERE owner_id = ? '
              'ORDER BY label_search',
              variables: [Variable(ownerId)],
            )
            .get())
      _counterparty(r),
  ];

  @override
  Future<Counterparty?> counterpartyByKey(
    String ownerId,
    String labelSearch,
  ) async {
    final r = await _db
        .customSelect(
          'SELECT id, label FROM counterparties '
          'WHERE owner_id = ? AND label_search = ?',
          variables: [Variable(ownerId), Variable(labelSearch)],
        )
        .getSingleOrNull();
    return r == null ? null : _counterparty(r);
  }

  @override
  Future<String> insertCounterparty({
    required String ownerId,
    required String label,
    required String labelSearch,
    required DateTime at,
  }) async {
    final id = _ids.newId();
    await _db.customStatement(
      'INSERT INTO counterparties (id, owner_id, label, label_search, '
      'created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?)',
      [id, ownerId, label, labelSearch, _ms(at), _ms(at)],
    );
    return id;
  }

  @override
  Future<void> renameCounterparty({
    required String id,
    required String label,
    required String labelSearch,
    required DateTime at,
  }) => _db.customStatement(
    'UPDATE counterparties SET label = ?, label_search = ?, updated_at = ? '
    'WHERE id = ?',
    [label, labelSearch, _ms(at), id],
  );

  @override
  Future<List<Obligation>> obligations(String ownerId, {String? id}) async {
    final vars = [Variable<String>(ownerId), if (id != null) Variable(id)];
    final only = id == null ? '' : 'AND o.id = ? ';
    final operations = <String, List<ObligationOperation>>{};
    for (final r
        in await _db
            .customSelect(
              'SELECT x.obligation_id, x.role, t.id, t.kind, t.status, '
              'cd.occurred_on, '
              'sum(CASE WHEN p.account_id = o.account_id '
              'THEN p.amount_minor ELSE 0 END) AS principal, '
              "sum(CASE WHEN a.function = 'FEES' "
              'THEN p.amount_minor ELSE 0 END) AS charges '
              'FROM obligation_operations x '
              'JOIN obligations o ON o.id = x.obligation_id '
              'JOIN transactions t ON t.id = x.transaction_id '
              'JOIN transaction_civil_dates cd ON cd.transaction_id = t.id '
              'JOIN journal_entries e ON e.transaction_id = t.id '
              'JOIN postings p ON p.entry_id = e.id '
              'JOIN accounts a ON a.id = p.account_id '
              'WHERE x.owner_id = ? ${only}GROUP BY t.id '
              // L'origine d'abord : une dette déjà existante est datée de sa
              // saisie, donc parfois après un remboursement.
              "ORDER BY x.role <> 'ORIGIN', cd.occurred_on, t.recorded_at, t.id",
              variables: vars,
            )
            .get()) {
      (operations[r.read<String>('obligation_id')] ??= []).add(
        ObligationOperation(
          transactionId: r.read<String>('id'),
          kind: TransactionKind.fromCode(r.read<String>('kind')),
          role: ObligationRole.fromCode(r.read<String>('role')),
          principal: Money(r.read<int>('principal'), Currency.xaf),
          charges: Money(r.read<int>('charges'), Currency.xaf),
          date: CivilDay.parse(r.read<String>('occurred_on')),
          cancelled: r.read<String>('status') == 'REVERSED',
        ),
      );
    }
    return [
      for (final r
          in await _db
              .customSelect(
                'SELECT o.id, o.kind, o.account_id, o.note, o.due_on, '
                'c.id AS counterparty_id, c.label, '
                '(SELECT coalesce(sum(CASE '
                "WHEN (p.side = 'DEBIT') = (o.kind = 'RECEIVABLE') "
                'THEN p.amount_minor ELSE -p.amount_minor END), 0) '
                'FROM postings p JOIN journal_entries e ON e.id = p.entry_id '
                'JOIN transactions t ON t.id = e.transaction_id '
                'WHERE p.account_id = o.account_id '
                "AND t.status IN ('POSTED', 'REVERSED')) AS remaining "
                'FROM obligations o '
                'JOIN counterparties c ON c.id = o.counterparty_id '
                'WHERE o.owner_id = ? $only'
                'ORDER BY o.created_at DESC, o.id',
                variables: vars,
              )
              .get())
        Obligation(
          id: r.read<String>('id'),
          kind: ObligationKind.fromCode(r.read<String>('kind')),
          counterparty: Counterparty(
            id: r.read<String>('counterparty_id'),
            label: r.read<String>('label'),
          ),
          accountId: r.read<String>('account_id'),
          note: r.read<String?>('note'),
          dueOn: switch (r.read<String?>('due_on')) {
            final String s => CivilDay.parse(s),
            null => null,
          },
          operations: operations[r.read<String>('id')]!,
          remaining: Money(r.read<int>('remaining'), Currency.xaf),
        ),
    ];
  }

  @override
  Future<String> insertObligation({
    required String ownerId,
    required ObligationKind kind,
    required String counterpartyId,
    required String accountId,
    required String? note,
    required CivilDay? dueOn,
    required DateTime at,
  }) async {
    final id = _ids.newId();
    await _db.customStatement(
      'INSERT INTO obligations (id, owner_id, kind, counterparty_id, '
      'account_id, currency, note, due_on, created_at) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [
        id,
        ownerId,
        kind.code,
        counterpartyId,
        accountId,
        Currency.xaf.code,
        note,
        dueOn?.toString(),
        _ms(at),
      ],
    );
    return id;
  }

  @override
  Future<void> setDueOn(String id, CivilDay? dueOn) => _db.customStatement(
    'UPDATE obligations SET due_on = ? WHERE id = ?',
    [dueOn?.toString(), id],
  );

  @override
  Future<void> insertOperation({
    required String ownerId,
    required String obligationId,
    required String transactionId,
    required ObligationRole role,
  }) => _db.customStatement(
    'INSERT INTO obligation_operations '
    '(transaction_id, owner_id, obligation_id, role) VALUES (?, ?, ?, ?)',
    [transactionId, ownerId, obligationId, role.code],
  );
}
