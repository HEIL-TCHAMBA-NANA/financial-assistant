import 'package:drift/drift.dart';

import 'package:financial_assistant/core/database/app_database.dart'
    show AppDatabase;
import 'package:financial_assistant/features/accounting/domain/transaction_kind.dart';
import 'package:financial_assistant/features/audit/domain/audit_event.dart';

/// Lecture seule des registres (ADR-101) : rien n'est enregistré ici.
final class SqliteAuditStore implements AuditRepository {
  SqliteAuditStore(this._db);

  final AppDatabase _db;

  static const _wallets =
      'FROM postings p JOIN journal_entries e ON e.id = p.entry_id '
      "JOIN accounts a ON a.id = p.account_id AND a.function = 'WALLET' ";

  /// Montant déplacé par l'opération [id] : la plus grande des entrées et
  /// des sorties (un transfert entre portefeuilles n'a pas un net nul).
  static String _moved(String id) =>
      '(SELECT max('
      "coalesce(sum(CASE p.side WHEN 'DEBIT' THEN p.amount_minor END), 0), "
      "coalesce(sum(CASE p.side WHEN 'CREDIT' THEN p.amount_minor END), 0)) "
      '${_wallets}WHERE e.transaction_id = $id)';

  static final _queries = {
    AuditKind.correction:
        "SELECT 'CORRECTION' AS kind, t.recorded_at AS at, t.id AS tx, "
        'NULL AS wallet, t.kind AS operation, NULL AS old_text, '
        'NULL AS new_text, ${_moved('d.corrects')} AS old_minor, '
        '${_moved('t.id')} AS minor, t.id AS id '
        'FROM transaction_details d '
        'JOIN transactions t ON t.id = d.transaction_id '
        'WHERE t.owner_id = ?1 AND d.corrects IS NOT NULL',
    // Une correction contre-passe aussi l'original : elle n'est pas listée
    // une seconde fois comme annulation.
    AuditKind.cancellation:
        "SELECT 'CANCELLATION', t.recorded_at, o.id, NULL, o.kind, NULL, "
        'NULL, NULL, ${_moved('o.id')}, t.id '
        'FROM transactions t JOIN transactions o ON o.id = t.reversal_of '
        "WHERE t.owner_id = ?1 AND t.status = 'POSTED' "
        'AND NOT EXISTS (SELECT 1 FROM transaction_details x '
        'WHERE x.corrects = o.id)',
    AuditKind.category:
        "SELECT 'CATEGORY', c.changed_at, c.transaction_id, NULL, NULL, "
        'x.label, y.label, NULL, NULL, CAST(c.id AS TEXT) '
        'FROM transaction_metadata_changes c '
        'LEFT JOIN categories x ON x.id = c.old_value '
        'LEFT JOIN categories y ON y.id = c.new_value '
        "WHERE c.owner_id = ?1 AND c.field = 'CATEGORY'",
    AuditKind.note:
        "SELECT 'NOTE', c.changed_at, c.transaction_id, NULL, NULL, "
        'c.old_value, c.new_value, NULL, NULL, CAST(c.id AS TEXT) '
        'FROM transaction_metadata_changes c '
        "WHERE c.owner_id = ?1 AND c.field = 'NOTE'",
    AuditKind.adjustment:
        "SELECT 'ADJUSTMENT', t.recorded_at, t.id, NULL, t.kind, NULL, "
        'NULL, NULL, '
        "(SELECT sum(CASE p.side WHEN 'DEBIT' THEN p.amount_minor "
        'ELSE -p.amount_minor END) ${_wallets}WHERE e.transaction_id = t.id), '
        't.id FROM transactions t WHERE t.owner_id = ?1 '
        "AND t.kind = 'RECONCILIATION_ADJUSTMENT' "
        "AND t.status IN ('POSTED', 'REVERSED')",
    AuditKind.derogation:
        "SELECT 'DEROGATION', d.created_at, m.transaction_id, NULL, NULL, "
        'NULL, d.reason, NULL, d.amount_minor, d.id '
        'FROM derogations d JOIN budget_movements m ON m.id = d.movement_id '
        'WHERE d.owner_id = ?1',
    AuditKind.walletLabel:
        "SELECT 'WALLET_LABEL', c.changed_at, NULL, c.wallet_id, NULL, "
        'c.old_label, c.new_label, NULL, NULL, c.id '
        'FROM wallet_label_changes c WHERE c.owner_id = ?1',
    AuditKind.walletStatus:
        "SELECT 'WALLET_STATUS', s.occurred_at, NULL, s.wallet_id, NULL, "
        'w.label, s.event, NULL, NULL, s.id '
        'FROM wallet_status_events s JOIN wallets w ON w.id = s.wallet_id '
        'WHERE s.owner_id = ?1',
  };

  @override
  Future<List<AuditEvent>> events(
    String ownerId, {
    required int limit,
    AuditKind? kind,
  }) async {
    // La première requête nomme les colonnes ; un filtre la garde vide.
    final union = [
      '${_queries[AuditKind.correction]}'
          '${kind == null || kind == AuditKind.correction ? '' : ' AND 0'}',
      for (final MapEntry(:key, :value) in _queries.entries)
        if (key != AuditKind.correction && (kind == null || kind == key)) value,
    ].join(' UNION ALL ');
    final rows = await _db
        .customSelect(
          'SELECT * FROM ($union) ORDER BY at DESC, kind, id DESC LIMIT ?2',
          variables: [Variable(ownerId), Variable(limit)],
        )
        .get();
    return [
      for (final r in rows)
        AuditEvent(
          kind: AuditKind.fromCode(r.read<String>('kind')),
          at: DateTime.fromMillisecondsSinceEpoch(
            r.read<int>('at'),
            isUtc: true,
          ),
          transactionId: r.read<String?>('tx'),
          walletId: r.read<String?>('wallet'),
          operation: switch (r.read<String?>('operation')) {
            final String code => TransactionKind.fromCode(code),
            null => null,
          },
          oldText: r.read<String?>('old_text'),
          newText: r.read<String?>('new_text'),
          oldMinor: r.read<int?>('old_minor'),
          minor: r.read<int?>('minor'),
        ),
    ];
  }
}
