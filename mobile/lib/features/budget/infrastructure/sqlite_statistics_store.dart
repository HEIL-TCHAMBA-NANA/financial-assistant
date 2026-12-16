import 'package:drift/drift.dart';

import 'package:financial_assistant/core/database/app_database.dart'
    show AppDatabase;
import 'package:financial_assistant/core/time/civil_time_zone.dart';
import 'package:financial_assistant/features/budget/application/statistics_service.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/statistics.dart';

/// Faits statistiques lus dans les registres (ADR-092).
final class SqliteStatisticsStore implements StatisticsRepository {
  SqliteStatisticsStore(this._db);

  final AppDatabase _db;

  static const _zone = CivilTimeZone.africaDouala;

  static DateTime _at(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

  static CivilDay _day(QueryRow r) => CivilDay.parse(
    r.read<String?>('occurred_on') ??
        _zone.dateOf(_at(r.read<int>('recorded_at'))),
  );

  /// Opérations des portefeuilles, à partir des écritures comptables et non
  /// du registre budgétaire : les opérations antérieures à celui-ci
  /// comptent aussi. Enregistrement daté comme dans le bilan de cycle, pour
  /// le même rattachement des opérations tardives. `o` : l'opération elle-même, ou celle qu'elle annule.
  @override
  Future<List<CashFact>> cashFacts(String ownerId) =>
      _db.cachedRead('cashFacts:$ownerId', () => _loadCashFacts(ownerId));

  Future<List<CashFact>> _loadCashFacts(String ownerId) async {
    final rows = await _db
        .customSelect(
          'SELECT coalesce(fo.kind, o.kind) AS kind, '
          'coalesce(m.created_at, t.recorded_at) '
          'AS recorded_at, cd.occurred_on, d.category_id, '
          "sum(CASE p.side WHEN 'DEBIT' THEN p.amount_minor "
          'ELSE -p.amount_minor END) AS net, '
          '(SELECT coalesce(sum(CASE f.side '
          "WHEN 'DEBIT' THEN f.amount_minor ELSE -f.amount_minor END), 0) "
          'FROM postings f JOIN accounts fa ON fa.id = f.account_id '
          "WHERE f.entry_id = e.id AND fa.function = 'FEES') AS charges "
          'FROM transactions t '
          'JOIN transactions o ON o.id = coalesce(t.reversal_of, t.id) '
          'JOIN journal_entries e ON e.transaction_id = t.id '
          'JOIN postings p ON p.entry_id = e.id '
          'JOIN accounts a ON a.id = p.account_id '
          'LEFT JOIN budget_movements m ON m.transaction_id = t.id '
          // Un remboursement de frais suit l'opération d'origine (ADR-101).
          'LEFT JOIN fee_refunds fr ON fr.transaction_id = o.id '
          'LEFT JOIN transactions fo ON fo.id = fr.refund_of '
          'LEFT JOIN transaction_details d '
          'ON d.transaction_id = coalesce(fr.refund_of, o.id) '
          'LEFT JOIN transaction_civil_dates cd '
          'ON cd.transaction_id = t.id '
          "WHERE t.owner_id = ? AND a.function = 'WALLET' "
          "AND t.status IN ('POSTED', 'REVERSED') "
          'GROUP BY t.id HAVING net <> 0 '
          'ORDER BY t.recorded_at, t.id',
          variables: [Variable(ownerId)],
        )
        .get();
    CashFact fact(QueryRow r, CashKind kind, int minor) => CashFact(
      kind: kind,
      minor: minor,
      date: _day(r),
      recordedAt: _at(r.read<int>('recorded_at')),
      categoryId: r.read<String?>('category_id'),
    );
    final out = <CashFact>[];
    for (final r in rows) {
      final net = r.read<int>('net');
      final kind = switch (r.read<String>('kind')) {
        'INCOME' => CashKind.income,
        'EXPENSE' || 'EXPENSE_REFUND' => CashKind.expense,
        'FEE' || 'TRANSFER' => CashKind.fee,
        'OPENING_BALANCE' => CashKind.opening,
        'RECONCILIATION_ADJUSTMENT' => CashKind.adjustment,
        'BORROWING' ||
        'DEBT_REPAYMENT' ||
        'LENDING' ||
        'LOAN_COLLECTION' => CashKind.obligation,
        // Un type inconnu ne doit pas disparaître d'un total en silence.
        final k => throw StateError('STATISTICS_UNKNOWN_KIND $k'),
      };
      if (kind != CashKind.obligation) {
        out.add(fact(r, kind, net));
        continue;
      }
      // Principal à part ; intérêts et frais sont des dépenses (ADR-093).
      final charges = r.read<int>('charges');
      out.add(fact(r, kind, net + charges));
      if (charges != 0) out.add(fact(r, CashKind.fee, -charges));
    }
    return out;
  }

  @override
  Future<List<SavingsFact>> savingsFacts(String ownerId) =>
      _db.cachedRead('savingsFacts:$ownerId', () => _loadSavingsFacts(ownerId));

  Future<List<SavingsFact>> _loadSavingsFacts(String ownerId) async => [
    for (final r
        in await _db
            .customSelect(
              'SELECT m.created_at AS recorded_at, cd.occurred_on, '
              'k.cycle_start AS sweep_of, '
              "CASE WHEN o.kind = 'INCOME' OR x.movement_id IS NOT NULL "
              "THEN 'INCOME' WHEN k.id IS NOT NULL THEN 'CARRY' "
              "ELSE 'SPENDING' END AS origin, "
              'sum(l.amount_minor) AS net '
              'FROM budget_lines l '
              'JOIN budget_movements m ON m.id = l.movement_id '
              'JOIN envelopes v ON v.id = l.envelope_id '
              'LEFT JOIN transactions t ON t.id = m.transaction_id '
              'LEFT JOIN transactions o '
              'ON o.id = coalesce(t.reversal_of, t.id) '
              'LEFT JOIN transaction_civil_dates cd '
              'ON cd.transaction_id = m.transaction_id '
              'LEFT JOIN allocation_alternatives x ON x.movement_id = m.id '
              'LEFT JOIN closure_movements cm ON cm.movement_id = m.id '
              'LEFT JOIN cycle_closures k ON k.id = cm.closure_id '
              'WHERE l.owner_id = ? '
              "AND v.code IN ('SAVINGS', 'SAVINGS_SUB') "
              // De l'argent emprunté n'est pas de l'épargne (ADR-093).
              "AND o.kind IS NOT 'BORROWING' "
              // Les autres réaffectations sont internes (algorithme 4).
              'AND (m.transaction_id IS NOT NULL '
              'OR x.movement_id IS NOT NULL OR k.id IS NOT NULL) '
              'GROUP BY m.id HAVING net <> 0 ORDER BY m.created_at, m.id',
              variables: [Variable(ownerId)],
            )
            .get())
      SavingsFact(
        origin: switch (r.read<String>('origin')) {
          'INCOME' => SavingsOrigin.income,
          'CARRY' => SavingsOrigin.carry,
          _ => SavingsOrigin.spending,
        },
        minor: r.read<int>('net'),
        date: _day(r),
        recordedAt: _at(r.read<int>('recorded_at')),
        sweepOf: switch (r.read<String?>('sweep_of')) {
          final String s => CivilDay.parse(s),
          null => null,
        },
      ),
  ];

  @override
  Future<List<PolicyFact>> policyFacts(String ownerId) =>
      _db.cachedRead('policyFacts:$ownerId', () => _loadPolicyFacts(ownerId));

  Future<List<PolicyFact>> _loadPolicyFacts(String ownerId) async => [
    for (final r
        in await _db
            .customSelect(
              'SELECT m.created_at AS recorded_at, cd.occurred_on, p.version '
              'FROM budget_movements m '
              'JOIN allocation_policies p ON p.id = m.policy_id '
              'LEFT JOIN transaction_civil_dates cd '
              'ON cd.transaction_id = m.transaction_id '
              'WHERE m.owner_id = ?',
              variables: [Variable(ownerId)],
            )
            .get())
      (
        date: _day(r),
        recordedAt: _at(r.read<int>('recorded_at')),
        version: r.read<int>('version'),
      ),
  ];
}
