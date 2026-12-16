import 'package:drift/drift.dart';

import 'package:financial_assistant/core/database/app_database.dart'
    show AppDatabase;
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/accounting/domain/transaction_kind.dart';
import 'package:financial_assistant/features/transactions/application/operations_repository.dart';
import 'package:financial_assistant/features/transactions/domain/category.dart';
import 'package:financial_assistant/features/transactions/domain/operation.dart';
import 'package:financial_assistant/features/transactions/domain/search_text.dart';

/// Dépôt SQLite du module des opérations (schéma v4). Lit le registre en
/// lecture seule pour l'historique ; n'écrit que ses propres tables.
final class SqliteOperationsRepository implements OperationsRepository {
  SqliteOperationsRepository(this._db);

  final AppDatabase _db;

  static int _ms(DateTime t) => t.toUtc().millisecondsSinceEpoch;
  static DateTime _at(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

  /// Paquets de sommes exactes (ADR-069).
  static const _bucket = 9000;

  // --- Catégories -------------------------------------------------------------

  Category _category(QueryRow r) => Category(
    id: r.read<String>('id'),
    kind: CategoryKind.fromCode(r.read<String>('kind')),
    label: r.read<String>('label'),
    isDefault: r.read<int>('is_default') == 1,
    archived: r.read<int?>('archived_at') != null,
    essential: r.read<int>('essential') == 1,
  );

  static const _categoryColumns =
      'SELECT c.*, coalesce((SELECT x.essential FROM category_essentials x '
      'WHERE x.category_id = c.id), 0) AS essential FROM categories c ';

  @override
  Future<List<Category>> categories(String ownerId) async => [
    for (final r
        in await _db
            .customSelect(
              '${_categoryColumns}WHERE owner_id = ? '
              'ORDER BY kind, archived_at IS NOT NULL, label_search, id',
              variables: [Variable(ownerId)],
            )
            .get())
      _category(r),
  ];

  @override
  Future<Category?> category(String ownerId, String id) async {
    final r = await _db
        .customSelect(
          '${_categoryColumns}WHERE id = ? AND owner_id = ?',
          variables: [Variable(id), Variable(ownerId)],
        )
        .getSingleOrNull();
    return r == null ? null : _category(r);
  }

  @override
  Future<void> insertCategory(String ownerId, Category c, String labelSearch) =>
      _db.customInsert(
        'INSERT INTO categories (id, owner_id, kind, label, label_search, '
        'is_default, created_at) VALUES (?, ?, ?, ?, ?, ?, ?)',
        variables: [
          Variable(c.id),
          Variable(ownerId),
          Variable(c.kind.code),
          Variable(c.label),
          Variable(labelSearch),
          Variable(c.isDefault ? 1 : 0),
          Variable(_ms(DateTime.now())),
        ],
      );

  @override
  Future<void> renameCategory(String id, String label, String labelSearch) =>
      _db.customUpdate(
        'UPDATE categories SET label = ?, label_search = ? WHERE id = ?',
        variables: [Variable(label), Variable(labelSearch), Variable(id)],
      );

  @override
  Future<void> setCategoryEssential(
    String ownerId,
    String id,
    bool essential,
    DateTime at,
  ) => _db.customInsert(
    'INSERT INTO category_essentials (category_id, owner_id, category_kind, '
    "essential, updated_at) VALUES (?, ?, 'EXPENSE', ?, ?) "
    'ON CONFLICT (category_id) DO UPDATE SET '
    'essential = excluded.essential, updated_at = excluded.updated_at',
    variables: [
      Variable(id),
      Variable(ownerId),
      Variable(essential ? 1 : 0),
      Variable(_ms(at)),
    ],
  );

  @override
  Future<void> archiveCategory(String id, DateTime at) => _db.customUpdate(
    'UPDATE categories SET archived_at = ? WHERE id = ?',
    variables: [Variable(_ms(at)), Variable(id)],
  );

  @override
  Future<bool> activeLabelExists(
    String ownerId,
    CategoryKind kind,
    String labelSearch, {
    String? exceptId,
  }) async =>
      (await _db
              .customSelect(
                'SELECT 1 FROM categories WHERE owner_id = ? AND kind = ? '
                'AND label_search = ? AND archived_at IS NULL AND id IS NOT ?',
                variables: [
                  Variable(ownerId),
                  Variable(kind.code),
                  Variable(labelSearch),
                  Variable(exceptId),
                ],
              )
              .get())
          .isNotEmpty;

  // --- Détails ------------------------------------------------------------------

  @override
  Future<void> insertDetails({
    required String transactionId,
    required String ownerId,
    String? categoryId,
    CategoryKind? categoryKind,
    String? note,
    String? noteSearch,
    String? refundOf,
    String? corrects,
  }) => _db.customInsert(
    'INSERT INTO transaction_details (transaction_id, owner_id, category_id, '
    'category_kind, note, note_search, refund_of, corrects) '
    'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
    variables: [
      Variable(transactionId),
      Variable(ownerId),
      Variable(categoryId),
      Variable(categoryKind?.code),
      Variable(note),
      Variable(noteSearch),
      Variable(refundOf),
      Variable(corrects),
    ],
  );

  @override
  Future<void> updateMetadata({
    required String transactionId,
    required String? categoryId,
    required CategoryKind? categoryKind,
    required String? note,
    required String? noteSearch,
  }) => _db.customUpdate(
    'UPDATE transaction_details SET category_id = ?, category_kind = ?, '
    'note = ?, note_search = ? WHERE transaction_id = ?',
    variables: [
      Variable(categoryId),
      Variable(categoryKind?.code),
      Variable(note),
      Variable(noteSearch),
      Variable(transactionId),
    ],
  );

  @override
  Future<List<MetadataChange>> metadataChanges(String transactionId) async => [
    for (final r
        in await _db
            .customSelect(
              'SELECT field, old_value, new_value, changed_at '
              'FROM transaction_metadata_changes WHERE transaction_id = ? '
              'ORDER BY id',
              variables: [Variable(transactionId)],
            )
            .get())
      MetadataChange(
        r.read<String>('field'),
        r.read<String?>('old_value'),
        r.read<String?>('new_value'),
        _at(r.read<int>('changed_at')),
      ),
  ];

  // --- Historique (US-037, US-038) ------------------------------------------------

  static const _select =
      'SELECT t.id, t.kind, t.status, t.occurred_at, t.recorded_at, '
      't.posted_at, t.reversal_of, cd.occurred_on, d.category_id, '
      'c.label AS category_label, d.note, '
      'coalesce(d.refund_of, fr.refund_of) AS refund_of, d.corrects, '
      "(SELECT r.id FROM transactions r WHERE r.reversal_of = t.id "
      "AND r.status = 'POSTED') AS reversed_by, "
      '(SELECT x.transaction_id FROM transaction_details x '
      'WHERE x.corrects = t.id) AS corrected_by '
      'FROM transactions t '
      'LEFT JOIN transaction_civil_dates cd ON cd.transaction_id = t.id '
      'LEFT JOIN transaction_details d ON d.transaction_id = t.id '
      'LEFT JOIN fee_refunds fr ON fr.transaction_id = t.id '
      'LEFT JOIN categories c ON c.id = d.category_id ';

  @override
  Future<HistoryPage> history(
    String ownerId,
    HistoryFilter filter,
    HistoryCursor? after,
    int limit,
  ) async {
    final where = <String>[
      't.owner_id = ?',
      "t.status IN ('POSTED', 'REVERSED')",
    ];
    final vars = <Variable<Object>>[Variable(ownerId)];
    if (filter.from != null) {
      where.add('cd.occurred_on >= ?');
      vars.add(Variable(filter.from));
    }
    if (filter.to != null) {
      where.add('cd.occurred_on <= ?');
      vars.add(Variable(filter.to));
    }
    if (filter.kinds case final kinds? when kinds.isNotEmpty) {
      where.add('t.kind IN (${List.filled(kinds.length, '?').join(', ')})');
      vars.addAll([for (final k in kinds) Variable(k.code)]);
    }
    if (filter.uncategorizedOnly) {
      where.add('d.category_id IS NULL');
    } else if (filter.categoryId != null) {
      where.add('d.category_id = ?');
      vars.add(Variable(filter.categoryId));
    }
    String? walletAccount;
    if (filter.walletId != null) {
      final w = await _db
          .customSelect(
            'SELECT account_id FROM wallets WHERE id = ? AND owner_id = ?',
            variables: [Variable(filter.walletId), Variable(ownerId)],
          )
          .getSingleOrNull();
      if (w == null) return const HistoryPage([], null);
      walletAccount = w.read<String>('account_id');
      where.add(
        'EXISTS (SELECT 1 FROM postings p JOIN journal_entries e '
        'ON e.id = p.entry_id WHERE e.transaction_id = t.id '
        'AND p.account_id = ?)',
      );
      vars.add(Variable(walletAccount));
    }
    // Recherche : chaque mot doit apparaître dans la note ou la catégorie
    // (représentations normalisées, jamais le texte original).
    final words = filter.text == null
        ? const <String>[]
        : searchKey(filter.text!).split(' ').where((w) => w.isNotEmpty);
    for (final word in words) {
      final escaped = word
          .replaceAll(r'\', r'\\')
          .replaceAll('%', r'\%')
          .replaceAll('_', r'\_');
      where.add(
        r"(d.note_search LIKE ? ESCAPE '\' OR c.label_search LIKE ? ESCAPE '\')",
      );
      vars.addAll([Variable('%$escaped%'), Variable('%$escaped%')]);
    }
    if (after != null) {
      where.add('(t.occurred_at, t.recorded_at, t.id) < (?, ?, ?)');
      vars.addAll([
        Variable(after.occurredAtMs),
        Variable(after.recordedAtMs),
        Variable(after.transactionId),
      ]);
    }
    final rows = await _db
        .customSelect(
          '$_select WHERE ${where.join(' AND ')} '
          'ORDER BY t.occurred_at DESC, t.recorded_at DESC, t.id DESC '
          'LIMIT ?',
          variables: [...vars, Variable(limit + 1)],
        )
        .get();
    final hasMore = rows.length > limit;
    final page = rows.take(limit).toList();
    final items = await _items(page, walletAccount);
    final last = page.isEmpty ? null : page.last;
    return HistoryPage(
      items,
      hasMore && last != null
          ? HistoryCursor(
              last.read<int>('occurred_at'),
              last.read<int>('recorded_at'),
              last.read<String>('id'),
            )
          : null,
    );
  }

  @override
  Future<HistoryItem?> item(String ownerId, String transactionId) async {
    final r = await _db
        .customSelect(
          '$_select WHERE t.id = ? AND t.owner_id = ? '
          "AND t.status IN ('POSTED', 'REVERSED')",
          variables: [Variable(transactionId), Variable(ownerId)],
        )
        .getSingleOrNull();
    return r == null ? null : (await _items([r], null)).single;
  }

  @override
  Future<List<HistoryItem>> refundsOf(String ownerId, String expenseId) =>
      _refunds('d', ownerId, expenseId);

  @override
  Future<List<HistoryItem>> feeRefundsOf(
    String ownerId,
    String transactionId,
  ) => _refunds('fr', ownerId, transactionId);

  /// [link] : alias de [_select] qui porte le lien (`d` ou `fr`).
  Future<List<HistoryItem>> _refunds(
    String link,
    String ownerId,
    String original,
  ) async {
    final rows = await _db
        .customSelect(
          "$_select WHERE t.owner_id = ? AND $link.refund_of = ? "
          "AND t.status IN ('POSTED', 'REVERSED') "
          'ORDER BY t.occurred_at, t.recorded_at, t.id',
          variables: [Variable(ownerId), Variable(original)],
        )
        .get();
    return _items(rows, null);
  }

  @override
  Future<({int refundable, int refunded})> refundTotals(String expenseId) =>
      _totals('transaction_details', 'GENERAL_EXPENSE', expenseId);

  @override
  Future<({int refundable, int refunded})> feeRefundTotals(
    String transactionId,
  ) => _totals('fee_refunds', 'FEES', transactionId);

  /// Charge d'origine sur le compte [function] et remboursements POSTED
  /// liés par la table [links].
  Future<({int refundable, int refunded})> _totals(
    String links,
    String function,
    String original,
  ) async {
    final row = await _db
        .customSelect(
          'SELECT '
          '(SELECT coalesce(sum(p.amount_minor), 0) FROM postings p '
          ' JOIN journal_entries e ON e.id = p.entry_id '
          ' JOIN accounts a ON a.id = p.account_id '
          " WHERE e.transaction_id = ? AND a.function = '$function' "
          " AND p.side = 'DEBIT') AS refundable, "
          '(SELECT coalesce(sum(p.amount_minor), 0) FROM postings p '
          ' JOIN journal_entries e ON e.id = p.entry_id '
          ' JOIN transactions t ON t.id = e.transaction_id '
          ' JOIN $links d ON d.transaction_id = t.id '
          ' JOIN accounts a ON a.id = p.account_id '
          " WHERE d.refund_of = ? AND t.status = 'POSTED' "
          " AND a.function = '$function' AND p.side = 'CREDIT') "
          'AS refunded',
          variables: [Variable(original), Variable(original)],
        )
        .getSingle();
    return (
      refundable: row.read<int>('refundable'),
      refunded: row.read<int>('refunded'),
    );
  }

  @override
  Future<void> insertFeeRefund({
    required String transactionId,
    required String ownerId,
    required String refundOf,
  }) => _db.customInsert(
    'INSERT INTO fee_refunds (transaction_id, owner_id, refund_of) '
    'VALUES (?, ?, ?)',
    variables: [Variable(transactionId), Variable(ownerId), Variable(refundOf)],
  );

  /// Mouvements des portefeuilles et, si [walletAccount] est fourni, solde
  /// exact de ce portefeuille après chaque opération (ordre de l'historique).
  Future<List<HistoryItem>> _items(
    List<QueryRow> rows,
    String? walletAccount,
  ) async {
    if (rows.isEmpty) return const [];
    final ids = [for (final r in rows) r.read<String>('id')];
    final moves = await _db
        .customSelect(
          'SELECT e.transaction_id, w.id AS wallet_id, w.label, '
          'sum(CASE p.side WHEN \'DEBIT\' THEN p.amount_minor '
          'ELSE -p.amount_minor END) AS net '
          'FROM postings p JOIN journal_entries e ON e.id = p.entry_id '
          'JOIN wallets w ON w.account_id = p.account_id '
          'WHERE e.transaction_id IN (${List.filled(ids.length, '?').join(', ')}) '
          'GROUP BY e.transaction_id, w.id ORDER BY w.label, w.id',
          variables: [for (final id in ids) Variable(id)],
        )
        .get();
    final byTx = <String, List<WalletMovement>>{};
    for (final m in moves) {
      byTx
          .putIfAbsent(m.read<String>('transaction_id'), () => [])
          .add(
            WalletMovement(
              m.read<String>('wallet_id'),
              m.read<String>('label'),
              Money(m.read<int>('net'), Currency.xaf),
            ),
          );
    }
    final balances = walletAccount == null
        ? const <String, MoneyAggregate>{}
        : await _balancesAfter(walletAccount, rows);
    final out = <HistoryItem>[];
    for (final r in rows) {
      final id = r.read<String>('id');
      out.add(
        HistoryItem(
          transactionId: id,
          kind: TransactionKind.fromCode(r.read<String>('kind')),
          status: r.read<String>('status'),
          occurredAt: _at(r.read<int>('occurred_at')),
          recordedAt: _at(r.read<int>('recorded_at')),
          postedAt: _at(r.read<int>('posted_at')),
          occurredOn: r.read<String?>('occurred_on'),
          movements: byTx[id] ?? const [],
          categoryId: r.read<String?>('category_id'),
          categoryLabel: r.read<String?>('category_label'),
          note: r.read<String?>('note'),
          refundOf: r.read<String?>('refund_of'),
          corrects: r.read<String?>('corrects'),
          reversalOf: r.read<String?>('reversal_of'),
          reversedBy: r.read<String?>('reversed_by'),
          correctedBy: r.read<String?>('corrected_by'),
          walletBalanceAfter: balances[id],
        ),
      );
    }
    return out;
  }

  /// Solde après chaque ligne de [rows] (ordre décroissant de
  /// l'historique) : solde exact à la plus ancienne, puis cumul des
  /// opérations du compte jusqu'à la plus récente. Les opérations écartées
  /// par un filtre comptent aussi.
  Future<Map<String, MoneyAggregate>> _balancesAfter(
    String account,
    List<QueryRow> rows,
  ) async {
    List<Object> position(QueryRow r) => [
      r.read<int>('occurred_at'),
      r.read<int>('recorded_at'),
      r.read<String>('id'),
    ];
    final oldest = position(rows.last);
    var balance = await _balanceUpTo(
      account,
      oldest[0] as int,
      oldest[1] as int,
      oldest[2] as String,
    );
    final out = {rows.last.read<String>('id'): balance};
    final between = await _db
        .customSelect(
          "SELECT t.id, sum(CASE p.side WHEN 'DEBIT' THEN p.amount_minor "
          'ELSE -p.amount_minor END) AS net FROM transactions t '
          'JOIN journal_entries e ON e.transaction_id = t.id '
          'JOIN postings p ON p.entry_id = e.id AND p.account_id = ? '
          "WHERE t.status IN ('POSTED', 'REVERSED') "
          'AND t.owner_id = (SELECT owner_id FROM accounts WHERE id = ?) '
          'AND (t.occurred_at, t.recorded_at, t.id) > (?, ?, ?) '
          'AND (t.occurred_at, t.recorded_at, t.id) <= (?, ?, ?) '
          'GROUP BY t.id ORDER BY t.occurred_at, t.recorded_at, t.id',
          variables: [
            Variable(account),
            Variable(account),
            for (final v in [...oldest, ...position(rows.first)]) Variable(v),
          ],
        )
        .get();
    for (final r in between) {
      balance += MoneyAggregate(BigInt.from(r.read<int>('net')), Currency.xaf);
      out[r.read<String>('id')] = balance;
    }
    return out;
  }

  /// Solde exact d'un compte portefeuille (débits − crédits) en comptant
  /// les opérations jusqu'à la position donnée incluse, dans l'ordre de
  /// l'historique ; sommes par paquets puis BigInt (ADR-069).
  Future<MoneyAggregate> _balanceUpTo(
    String account,
    int occurredAt,
    int recordedAt,
    String transactionId,
  ) async {
    final rows = await _db
        .customSelect(
          "SELECT sum(CASE p.side WHEN 'DEBIT' THEN p.amount_minor "
          'ELSE -p.amount_minor END) AS partial FROM postings p '
          'JOIN journal_entries e ON e.id = p.entry_id '
          'JOIN transactions t ON t.id = e.transaction_id '
          'WHERE p.account_id = ? '
          "AND t.status IN ('POSTED', 'REVERSED') "
          'AND (t.occurred_at, t.recorded_at, t.id) <= (?, ?, ?) '
          'GROUP BY p.rowid / $_bucket',
          variables: [
            Variable(account),
            Variable(occurredAt),
            Variable(recordedAt),
            Variable(transactionId),
          ],
        )
        .get();
    var total = BigInt.zero;
    for (final r in rows) {
      total += BigInt.from(r.read<int>('partial'));
    }
    return MoneyAggregate(total, Currency.xaf);
  }

  // --- Reçus (ADR-075) ------------------------------------------------------------

  @override
  Future<({String command, String hash, String resultId})?> receipt(
    String ownerId,
    String key,
  ) async {
    final r = await _db
        .customSelect(
          'SELECT command, payload_hash, result_id FROM command_receipts '
          'WHERE owner_id = ? AND idempotency_key = ?',
          variables: [Variable(ownerId), Variable(key)],
        )
        .getSingleOrNull();
    return r == null
        ? null
        : (
            command: r.read<String>('command'),
            hash: r.read<String>('payload_hash'),
            resultId: r.read<String>('result_id'),
          );
  }

  @override
  Future<bool> claimReceipt({
    required String ownerId,
    required String key,
    required String command,
    required String hash,
    required String resultId,
    required DateTime at,
  }) async =>
      await _db.customUpdate(
        'INSERT INTO command_receipts (owner_id, idempotency_key, command, '
        'payload_hash, result_id, recorded_at) VALUES (?, ?, ?, ?, ?, ?) '
        'ON CONFLICT (owner_id, idempotency_key) DO NOTHING',
        variables: [
          Variable(ownerId),
          Variable(key),
          Variable(command),
          Variable(hash),
          Variable(resultId),
          Variable(_ms(at)),
        ],
        updateKind: UpdateKind.insert,
      ) ==
      1;
}
