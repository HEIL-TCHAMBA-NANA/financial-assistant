import 'package:drift/drift.dart';

import 'package:financial_assistant/core/database/app_database.dart'
    show AppDatabase;
import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/wallets/application/wallet_repository.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

/// Dépôt SQLite du module portefeuilles (schéma v3). Aucune requête n'écrit
/// dans les tables du registre : l'état archivé est seulement lu sur
/// `accounts.archived_at`, source unique.
final class SqliteWalletRepository implements WalletRepository {
  SqliteWalletRepository(this._db, {this._ids = const SecureUuidGenerator()});

  final AppDatabase _db;
  final IdGenerator _ids;

  static int _ms(DateTime t) => t.toUtc().millisecondsSinceEpoch;
  static DateTime _at(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

  static const _walletSelect =
      'SELECT w.id, w.owner_id, w.account_id, w.label, w.type, w.currency, '
      'w.balance_policy, a.archived_at FROM wallets w '
      'JOIN accounts a ON a.id = w.account_id ';

  Wallet _wallet(QueryRow r) => Wallet(
    id: r.read<String>('id'),
    ownerId: r.read<String>('owner_id'),
    accountId: r.read<String>('account_id'),
    label: r.read<String>('label'),
    type: WalletType.fromCode(r.read<String>('type')),
    currency: Currency(r.read<String>('currency')),
    policy: BalancePolicy.fromCode(r.read<String>('balance_policy')),
    archived: r.read<int?>('archived_at') != null,
  );

  @override
  Future<void> insertWallet(Wallet wallet, DateTime createdAt) =>
      _db.customInsert(
        'INSERT INTO wallets (id, owner_id, account_id, currency, '
        "account_function, type, balance_policy, label, created_at) "
        "VALUES (?, ?, ?, ?, 'WALLET', ?, ?, ?, ?)",
        variables: [
          Variable(wallet.id),
          Variable(wallet.ownerId),
          Variable(wallet.accountId),
          Variable(wallet.currency.code),
          Variable(wallet.type.code),
          Variable(wallet.policy.code),
          Variable(wallet.label),
          Variable(_ms(createdAt)),
        ],
      );

  @override
  Future<Wallet?> wallet(String ownerId, String walletId) async {
    final r = await _db
        .customSelect(
          '${_walletSelect}WHERE w.id = ? AND w.owner_id = ?',
          variables: [Variable(walletId), Variable(ownerId)],
        )
        .getSingleOrNull();
    return r == null ? null : _wallet(r);
  }

  @override
  Future<List<Wallet>> wallets(String ownerId) async => [
    for (final r
        in await _db
            .customSelect(
              '${_walletSelect}WHERE w.owner_id = ? ORDER BY w.created_at, w.id',
              variables: [Variable(ownerId)],
            )
            .get())
      _wallet(r),
  ];

  @override
  Future<Wallet?> walletByAccount(String ownerId, String accountId) async {
    final r = await _db
        .customSelect(
          '${_walletSelect}WHERE w.account_id = ? AND w.owner_id = ?',
          variables: [Variable(accountId), Variable(ownerId)],
        )
        .getSingleOrNull();
    return r == null ? null : _wallet(r);
  }

  @override
  Future<void> insertStatusEvent(
    String ownerId,
    String walletId,
    WalletStatusAction action,
    DateTime at,
  ) => _db.customInsert(
    'INSERT INTO wallet_status_events (id, owner_id, wallet_id, event, '
    'occurred_at) VALUES (?, ?, ?, ?, ?)',
    variables: [
      Variable(_ids.newId()),
      Variable(ownerId),
      Variable(walletId),
      Variable(
        action == WalletStatusAction.archived ? 'ARCHIVED' : 'REACTIVATED',
      ),
      Variable(_ms(at)),
    ],
  );

  @override
  Future<List<WalletStatusEvent>> statusEvents(String walletId) async => [
    for (final r
        in await _db
            .customSelect(
              'SELECT event, occurred_at FROM wallet_status_events '
              'WHERE wallet_id = ? ORDER BY occurred_at, rowid',
              variables: [Variable(walletId)],
            )
            .get())
      WalletStatusEvent(
        r.read<String>('event') == 'ARCHIVED'
            ? WalletStatusAction.archived
            : WalletStatusAction.reactivated,
        _at(r.read<int>('occurred_at')),
      ),
  ];

  @override
  Future<void> renameWallet(
    String ownerId,
    String walletId,
    String oldLabel,
    String newLabel,
    DateTime at,
  ) async {
    await _db.customInsert(
      'INSERT INTO wallet_label_changes (id, owner_id, wallet_id, old_label, '
      'new_label, changed_at) VALUES (?, ?, ?, ?, ?, ?)',
      variables: [
        Variable(_ids.newId()),
        Variable(ownerId),
        Variable(walletId),
        Variable(oldLabel),
        Variable(newLabel),
        Variable(_ms(at)),
      ],
    );
    await _db.customUpdate(
      'UPDATE wallets SET label = ? WHERE id = ? AND owner_id = ?',
      variables: [Variable(newLabel), Variable(walletId), Variable(ownerId)],
    );
  }

  @override
  Future<List<WalletLabelChange>> labelChanges(String walletId) async => [
    for (final r
        in await _db
            .customSelect(
              'SELECT old_label, new_label, changed_at FROM '
              'wallet_label_changes WHERE wallet_id = ? '
              'ORDER BY changed_at, rowid',
              variables: [Variable(walletId)],
            )
            .get())
      WalletLabelChange(
        r.read<String>('old_label'),
        r.read<String>('new_label'),
        _at(r.read<int>('changed_at')),
      ),
  ];

  AccessInstrument _instrument(QueryRow r) => AccessInstrument(
    id: r.read<String>('id'),
    walletId: r.read<String>('wallet_id'),
    kind: InstrumentKind.fromCode(r.read<String>('kind')),
    label: r.read<String>('label'),
    active: r.read<String>('status') == 'ACTIVE',
    createdAt: _at(r.read<int>('created_at')),
  );

  @override
  Future<void> insertInstrument(String ownerId, AccessInstrument i) =>
      _db.customInsert(
        'INSERT INTO access_instruments (id, owner_id, wallet_id, kind, label, '
        "status, created_at) VALUES (?, ?, ?, ?, ?, 'ACTIVE', ?)",
        variables: [
          Variable(i.id),
          Variable(ownerId),
          Variable(i.walletId),
          Variable(i.kind.code),
          Variable(i.label),
          Variable(_ms(i.createdAt)),
        ],
      );

  @override
  Future<AccessInstrument?> instrument(String ownerId, String id) async {
    final r = await _db
        .customSelect(
          'SELECT * FROM access_instruments WHERE id = ? AND owner_id = ?',
          variables: [Variable(id), Variable(ownerId)],
        )
        .getSingleOrNull();
    return r == null ? null : _instrument(r);
  }

  @override
  Future<List<AccessInstrument>> instruments(String walletId) async => [
    for (final r
        in await _db
            .customSelect(
              'SELECT * FROM access_instruments WHERE wallet_id = ? '
              'ORDER BY created_at, id',
              variables: [Variable(walletId)],
            )
            .get())
      _instrument(r),
  ];

  @override
  Future<void> deactivateInstrument(String instrumentId, DateTime at) =>
      _db.customUpdate(
        "UPDATE access_instruments SET status = 'DEACTIVATED', "
        'deactivated_at = ? WHERE id = ?',
        variables: [Variable(_ms(at)), Variable(instrumentId)],
      );

  Reconciliation _reconciliation(QueryRow r) {
    final reason = r.read<String?>('reason');
    return Reconciliation(
      id: r.read<String>('id'),
      walletId: r.read<String>('wallet_id'),
      observed: Money(r.read<int>('observed_minor'), Currency.xaf),
      expected: Money(r.read<int>('expected_minor'), Currency.xaf),
      ledgerMarker: r.read<int>('ledger_marker'),
      checkedAt: _at(r.read<int>('checked_at')),
      status: ReconciliationStatus.fromCode(r.read<String>('status')),
      reason: reason == null ? null : AdjustmentReason.fromCode(reason),
      note: r.read<String?>('note'),
      adjustmentTransactionId: r.read<String?>('adjustment_transaction_id'),
    );
  }

  @override
  Future<void> insertReconciliation(String ownerId, Reconciliation r) =>
      _db.customInsert(
        'INSERT INTO reconciliations (id, owner_id, wallet_id, observed_minor, '
        'expected_minor, ledger_marker, checked_at, status) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
        variables: [
          Variable(r.id),
          Variable(ownerId),
          Variable(r.walletId),
          Variable(r.observed.minor),
          Variable(r.expected.minor),
          Variable(r.ledgerMarker),
          Variable(_ms(r.checkedAt)),
          Variable(r.status.code),
        ],
      );

  @override
  Future<Reconciliation?> reconciliation(String ownerId, String id) async {
    final r = await _db
        .customSelect(
          'SELECT * FROM reconciliations WHERE id = ? AND owner_id = ?',
          variables: [Variable(id), Variable(ownerId)],
        )
        .getSingleOrNull();
    return r == null ? null : _reconciliation(r);
  }

  @override
  Future<List<Reconciliation>> reconciliations(String walletId) async => [
    for (final r
        in await _db
            .customSelect(
              'SELECT * FROM reconciliations WHERE wallet_id = ? '
              'ORDER BY checked_at, rowid',
              variables: [Variable(walletId)],
            )
            .get())
      _reconciliation(r),
  ];

  @override
  Future<void> markAdjusted({
    required String reconciliationId,
    required String transactionId,
    required AdjustmentReason reason,
    required String? note,
    required DateTime at,
  }) => _db.customUpdate(
    "UPDATE reconciliations SET status = 'ADJUSTED', "
    'adjustment_transaction_id = ?, reason = ?, note = ?, adjusted_at = ? '
    'WHERE id = ?',
    variables: [
      Variable(transactionId),
      Variable(reason.code),
      Variable(note),
      Variable(_ms(at)),
      Variable(reconciliationId),
    ],
  );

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
