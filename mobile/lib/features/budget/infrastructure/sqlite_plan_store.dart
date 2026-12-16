import 'package:drift/drift.dart';

import 'package:financial_assistant/core/database/app_database.dart'
    show AppDatabase;
import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/time/civil_time_zone.dart';
import 'package:financial_assistant/features/budget/application/plan_repository.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/cycle_ledger.dart';
import 'package:financial_assistant/features/budget/domain/plan.dart';

/// Planification SQLite (schéma v9, ADR-089).
final class SqlitePlanStore implements PlanRepository {
  SqlitePlanStore(this._db, {this._ids = const SecureUuidGenerator()});

  final AppDatabase _db;
  final IdGenerator _ids;

  static const _zone = CivilTimeZone.africaDouala;

  static int _ms(DateTime t) => t.toUtc().millisecondsSinceEpoch;
  static DateTime _at(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

  Future<CyclePlan?> _plan(String where, List<Variable> variables) async {
    final p = await _db
        .customSelect(
          'SELECT id, cycle_start, version FROM cycle_plans WHERE $where '
          'ORDER BY cycle_start DESC, version DESC LIMIT 1',
          variables: variables,
        )
        .getSingleOrNull();
    if (p == null) return null;
    final lines = await _db
        .customSelect(
          'SELECT envelope_id, category_id, planned_minor, cap_minor '
          'FROM cycle_plan_lines WHERE plan_id = ? ORDER BY line_no',
          variables: [Variable(p.read<String>('id'))],
        )
        .get();
    return CyclePlan(
      cycleStart: CivilDay.parse(p.read<String>('cycle_start')),
      version: p.read<int>('version'),
      lines: [
        for (final l in lines)
          PlanLine(
            envelopeId: l.read<String>('envelope_id'),
            categoryId: l.read<String?>('category_id'),
            plannedMinor: l.read<int>('planned_minor'),
            capMinor: l.read<int?>('cap_minor'),
          ),
      ],
    );
  }

  @override
  Future<CyclePlan?> plan(String ownerId, CivilDay cycleStart) => _plan(
    'owner_id = ? AND cycle_start = ?',
    [Variable(ownerId), Variable('$cycleStart')],
  );

  @override
  Future<Map<CivilDay, int>> planVersions(String ownerId) async => {
    for (final r
        in await _db
            .customSelect(
              'SELECT cycle_start, max(version) AS version FROM cycle_plans '
              'WHERE owner_id = ? GROUP BY cycle_start',
              variables: [Variable(ownerId)],
            )
            .get())
      CivilDay.parse(r.read<String>('cycle_start')): r.read<int>('version'),
  };

  @override
  Future<CyclePlan?> planBefore(String ownerId, CivilDay cycleStart) => _plan(
    'owner_id = ? AND cycle_start < ?',
    [Variable(ownerId), Variable('$cycleStart')],
  );

  @override
  Future<String> insertPlan({
    required String ownerId,
    required CivilDay cycleStart,
    required int version,
    required List<PlanLine> lines,
    required DateTime at,
  }) async {
    final id = _ids.newId();
    await _db.customStatement(
      'INSERT INTO cycle_plans (id, owner_id, cycle_start, version, '
      'created_at) VALUES (?, ?, ?, ?, ?)',
      [id, ownerId, '$cycleStart', version, _ms(at)],
    );
    for (final (i, l) in lines.indexed) {
      await _db.customStatement(
        'INSERT INTO cycle_plan_lines (plan_id, line_no, owner_id, '
        'envelope_id, category_id, category_kind, planned_minor, cap_minor) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
        [
          id,
          i + 1,
          ownerId,
          l.envelopeId,
          l.categoryId,
          l.categoryId == null ? null : 'EXPENSE',
          l.plannedMinor,
          l.capMinor,
        ],
      );
    }
    return id;
  }

  @override
  Future<AlertThresholds?> thresholds(String ownerId) async {
    final r = await _db
        .customSelect(
          'SELECT warning_percent, limit_percent FROM alert_thresholds '
          'WHERE owner_id = ? ORDER BY id DESC LIMIT 1',
          variables: [Variable(ownerId)],
        )
        .getSingleOrNull();
    return r == null
        ? null
        : AlertThresholds(
            warning: r.read<int>('warning_percent'),
            limit: r.read<int>('limit_percent'),
          );
  }

  @override
  Future<void> insertThresholds(
    String ownerId,
    AlertThresholds thresholds,
    DateTime at,
  ) => _db.customStatement(
    'INSERT INTO alert_thresholds (owner_id, warning_percent, limit_percent, '
    'created_at) VALUES (?, ?, ?, ?)',
    [ownerId, thresholds.warning, thresholds.limit, _ms(at)],
  );

  @override
  Future<List<PlanCategory>> expenseCategories(String ownerId) async => [
    for (final r
        in await _db
            .customSelect(
              'SELECT c.id, c.label, c.archived_at, '
              'coalesce(x.essential, 0) AS essential FROM categories c '
              'LEFT JOIN category_essentials x ON x.category_id = c.id '
              "WHERE c.owner_id = ? AND c.kind = 'EXPENSE' "
              'ORDER BY c.archived_at IS NOT NULL, c.label_search, c.id',
              variables: [Variable(ownerId)],
            )
            .get())
      PlanCategory(
        id: r.read<String>('id'),
        label: r.read<String>('label'),
        essential: r.read<int>('essential') == 1,
        archived: r.read<int?>('archived_at') != null,
      ),
  ];

  @override
  Future<List<SpendingFact>> spendingFacts(String ownerId) => _db.cachedRead(
    'spendingFacts:$ownerId',
    () => _loadSpendingFacts(ownerId),
  );

  Future<List<SpendingFact>> _loadSpendingFacts(String ownerId) async {
    // `o` : l'opération elle-même, ou celle qu'elle annule.
    final rows = await _db
        .customSelect(
          'SELECT m.id, m.kind, m.created_at, cd.occurred_on, l.wallet_id, '
          'l.envelope_id, d.category_id, '
          // Dette ou prêt : seuls intérêts et frais sont une dépense
          // (ADR-093) ; ces mouvements ont une seule ligne.
          "CASE WHEN o.kind IN ('DEBT_REPAYMENT', 'LENDING') THEN "
          '(SELECT coalesce(sum(CASE p.side '
          "WHEN 'DEBIT' THEN -p.amount_minor ELSE p.amount_minor END), 0) "
          'FROM journal_entries e JOIN postings p ON p.entry_id = e.id '
          'JOIN accounts a ON a.id = p.account_id '
          "WHERE e.transaction_id = t.id AND a.function = 'FEES') "
          'ELSE l.amount_minor END AS amount '
          'FROM budget_lines l '
          'JOIN budget_movements m ON m.id = l.movement_id '
          'JOIN transactions t ON t.id = m.transaction_id '
          'JOIN transactions o ON o.id = coalesce(t.reversal_of, t.id) '
          // Un remboursement de frais suit l'opération d'origine (ADR-101).
          'LEFT JOIN fee_refunds fr ON fr.transaction_id = o.id '
          'LEFT JOIN transaction_details d '
          'ON d.transaction_id = coalesce(fr.refund_of, o.id) '
          'LEFT JOIN transaction_civil_dates cd ON cd.transaction_id = t.id '
          'WHERE l.owner_id = ? AND l.envelope_id IS NOT NULL '
          "AND o.kind IN ('EXPENSE', 'EXPENSE_REFUND', 'FEE', 'TRANSFER', "
          "'FEE_REFUND', "
          "'DEBT_REPAYMENT', 'LENDING') AND amount <> 0 "
          'ORDER BY m.created_at, m.id, l.line_no',
          variables: [Variable(ownerId)],
        )
        .get();
    return [
      for (final r in rows)
        (
          categoryId: r.read<String?>('category_id'),
          line: LineFact(
            movementId: r.read<String>('id'),
            kind: r.read<String>('kind'),
            walletId: r.read<String>('wallet_id'),
            envelopeId: r.read<String?>('envelope_id'),
            minor: r.read<int>('amount'),
            date: CivilDay.parse(
              r.read<String?>('occurred_on') ??
                  _zone.dateOf(_at(r.read<int>('created_at'))),
            ),
            recordedAt: _at(r.read<int>('created_at')),
          ),
        ),
    ];
  }
}
