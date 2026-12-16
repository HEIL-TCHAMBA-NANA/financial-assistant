import 'package:drift/drift.dart';
import 'package:drift/native.dart' show SqliteException;

import 'package:financial_assistant/core/database/app_database.dart'
    show AppDatabase;
import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/core/time/civil_time_zone.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_ledger.dart';
import 'package:financial_assistant/features/accounting/domain/account.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_error.dart';
import 'package:financial_assistant/features/accounting/domain/canonical_payload.dart';
import 'package:financial_assistant/features/accounting/domain/commands.dart';
import 'package:financial_assistant/features/accounting/domain/transaction_kind.dart';

/// Étapes d'une commande où un test peut injecter une interruption.
enum LedgerStep {
  transactionInserted,
  entryInserted,
  postingInserted,
  beforePost,
  posted,
  originalMarkedReversed,
}

/// Grand livre SQLite (US-009 à US-014, docs/ACCOUNTING_SCHEMA.md).
///
/// Chaque commande s'exécute dans une seule transaction SQLite : toute
/// erreur, y compris une interruption injectée, annule l'ensemble.
/// Les validations métier précèdent les écritures; les contraintes et
/// triggers SQL sont une seconde ligne de défense.
final class SqliteAccountingLedger implements AccountingLedger {
  SqliteAccountingLedger(
    this._db, {
    this._ids = const SecureUuidGenerator(),
    this._clock = _utcNow,
    // Réservé aux tests : interruption injectée à une étape donnée.
    this._onStep,
    // Réservé aux tests : paquets plus petits pour éprouver les frontières.
    this._bucketRows = sumBucketRows,
    this._zone = CivilTimeZone.africaDouala,
  }) {
    // Vérifié aussi en release : au-delà, une somme partielle pourrait
    // déborder (ADR-069).
    if (_bucketRows < 1 || _bucketRows > sumBucketRows) {
      throw ArgumentError.value(_bucketRows, 'bucketRows');
    }
  }

  final AppDatabase _db;
  final IdGenerator _ids;
  final DateTime Function() _clock;
  final void Function(LedgerStep step)? _onStep;
  final int _bucketRows;
  final CivilTimeZone _zone;

  /// Tolérance d'horloge pour le refus des dates futures.
  static const futureTolerance = Duration(seconds: 60);

  /// Une opération réellement effectuée ne peut pas être datée du futur.
  void _checkNotFuture(DateTime occurredAt) {
    if (occurredAt.toUtc().isAfter(_clock().toUtc().add(futureTolerance))) {
      throw const AccountingException(AccountingErrorCode.futureDate);
    }
  }

  static DateTime _utcNow() => DateTime.now().toUtc();

  int _nowMs() => _clock().toUtc().millisecondsSinceEpoch;

  void _step(LedgerStep step) => _onStep?.call(step);

  // --- Propriétaires et comptes (US-009) ---------------------------------

  @override
  Future<String> createOwner() async {
    final id = _ids.newId();
    await _db.customInsert(
      'INSERT INTO users (id, created_at) VALUES (?, ?)',
      variables: [Variable(id), Variable(_nowMs())],
    );
    return id;
  }

  @override
  Future<Account> openAccount({
    required String ownerId,
    required AccountFunction function,
    required Currency currency,
  }) => _guard(
    () => _db.transaction(() async {
      await _requireOwner(ownerId);
      if (function.singleton) {
        final existing = await _findGeneric(ownerId, function, currency);
        if (existing != null) return existing;
      }
      return _insertAccount(ownerId, function, currency);
    }),
  );

  @override
  Future<Map<AccountFunction, Account>> ensureGenericAccounts(
    String ownerId,
    Currency currency,
  ) => _guard(
    () => _db.transaction(() async {
      await _requireOwner(ownerId);
      return {
        for (final f in AccountFunction.values.where((f) => f.singleton))
          f:
              await _findGeneric(ownerId, f, currency) ??
              await _insertAccount(ownerId, f, currency),
      };
    }),
  );

  @override
  Future<void> archiveAccount(String ownerId, String accountId) => _guard(
    () => _db.transaction(() async {
      final account = await _loadAccount(ownerId, accountId);
      if (account.archived) return;
      await _db.customUpdate(
        'UPDATE accounts SET archived_at = ? WHERE id = ?',
        variables: [Variable(_nowMs()), Variable(accountId)],
      );
    }),
  );

  @override
  Future<void> reactivateAccount(String ownerId, String accountId) => _guard(
    () => _db.transaction(() async {
      final account = await _loadAccount(ownerId, accountId);
      if (!account.archived) return;
      await _db.customUpdate(
        'UPDATE accounts SET archived_at = NULL WHERE id = ?',
        variables: [Variable(accountId)],
      );
    }),
  );

  @override
  Future<CommandResult?> findByIdempotencyKey(String ownerId, String key) =>
      _guard(() async {
        final row = await _db
            .customSelect(
              'SELECT t.id, e.id AS entry_id FROM transactions t '
              'JOIN journal_entries e ON e.transaction_id = t.id '
              'WHERE t.owner_id = ? AND t.idempotency_key = ?',
              variables: [Variable(ownerId), Variable(key)],
            )
            .getSingleOrNull();
        return row == null
            ? null
            : CommandResult(
                transactionId: row.read<String>('id'),
                entryId: row.read<String>('entry_id'),
                replayed: true,
              );
      });

  @override
  Future<String?> findSoleOwner() async {
    final rows = await _db
        .customSelect('SELECT id FROM users ORDER BY created_at, id LIMIT 2')
        .get();
    if (rows.length > 1) {
      // V0.1 : un seul propriétaire local ; plusieurs = état inattendu.
      throw const AccountingException(AccountingErrorCode.integrityViolation);
    }
    return rows.isEmpty ? null : rows.single.read<String>('id');
  }

  @override
  Future<List<Account>> accountsWithFunction(
    String ownerId,
    AccountFunction function,
  ) => _guard(() async {
    final rows = await _db
        .customSelect(
          'SELECT id, currency, archived_at FROM accounts '
          'WHERE owner_id = ? AND function = ? ORDER BY created_at, id',
          variables: [Variable(ownerId), Variable(function.code)],
        )
        .get();
    return [
      for (final r in rows)
        Account(
          id: r.read<String>('id'),
          ownerId: ownerId,
          function: function,
          currency: Currency(r.read<String>('currency')),
          archived: r.read<int?>('archived_at') != null,
        ),
    ];
  });

  @override
  Future<Account> account(String ownerId, String accountId) =>
      _guard(() => _loadAccount(ownerId, accountId));

  @override
  Future<int> activityMarker(String ownerId, String accountId) =>
      _guard(() async {
        await _loadAccount(ownerId, accountId);
        final row = await _db
            .customSelect(
              'SELECT count(*) AS n FROM postings p '
              'JOIN journal_entries e ON e.id = p.entry_id '
              'JOIN transactions t ON t.id = e.transaction_id '
              "WHERE p.account_id = ? AND t.status IN ('POSTED', 'REVERSED')",
              variables: [Variable(accountId)],
            )
            .getSingle();
        return row.read<int>('n');
      });

  @override
  Future<List<LedgerHistoryItem>> history(
    String ownerId,
    String accountId,
  ) => _guard(() async {
    final account = await _loadAccount(ownerId, accountId);
    final normal = account.family.debitNormal
        ? PostingSide.debit.code
        : PostingSide.credit.code;
    // Effet net par transaction (une écriture compte au plus 100
    // lignes bornées : la somme par transaction ne déborde pas).
    final rows = await _db
        .customSelect(
          'SELECT t.id, t.kind, t.status, t.occurred_at, t.recorded_at, '
          't.posted_at, cd.occurred_on, '
          't.reversal_of, r.id AS reversed_by, '
          'sum(CASE p.side WHEN ? THEN p.amount_minor '
          'ELSE -p.amount_minor END) AS net, '
          '(SELECT group_concat(DISTINCT o.account_id) FROM postings o '
          ' WHERE o.entry_id = e.id AND o.account_id <> ?) AS others '
          'FROM postings p '
          'JOIN journal_entries e ON e.id = p.entry_id '
          'JOIN transactions t ON t.id = e.transaction_id '
          'LEFT JOIN transactions r ON r.reversal_of = t.id '
          "AND r.status = 'POSTED' "
          'LEFT JOIN transaction_civil_dates cd ON cd.transaction_id = t.id '
          'WHERE p.account_id = ? '
          "AND t.status IN ('POSTED', 'REVERSED') "
          'GROUP BY t.id '
          'ORDER BY t.occurred_at, t.recorded_at, t.id',
          variables: [
            Variable(normal),
            Variable(accountId),
            Variable(accountId),
          ],
        )
        .get();
    var running = MoneyAggregate.zero(account.currency);
    return [
      for (final r in rows)
        () {
          final amount = MoneyAggregate(
            BigInt.from(r.read<int>('net')),
            account.currency,
          );
          running = running + amount;
          final others = r.read<String?>('others');
          return LedgerHistoryItem(
            transactionId: r.read<String>('id'),
            kind: TransactionKind.fromCode(r.read<String>('kind')),
            status: r.read<String>('status'),
            occurredAt: DateTime.fromMillisecondsSinceEpoch(
              r.read<int>('occurred_at'),
              isUtc: true,
            ),
            recordedAt: DateTime.fromMillisecondsSinceEpoch(
              r.read<int>('recorded_at'),
              isUtc: true,
            ),
            postedAt: DateTime.fromMillisecondsSinceEpoch(
              r.read<int>('posted_at'),
              isUtc: true,
            ),
            occurredOn: r.read<String?>('occurred_on'),
            amount: amount,
            balanceAfter: running,
            counterpartAccountIds: others == null || others.isEmpty
                ? const []
                : (others.split(',')..sort()),
            reversalOf: r.read<String?>('reversal_of'),
            reversedBy: r.read<String?>('reversed_by'),
          );
        }(),
    ];
  });

  Future<Account> _insertAccount(
    String ownerId,
    AccountFunction function,
    Currency currency,
  ) async {
    final id = _ids.newId();
    await _db.customInsert(
      'INSERT INTO accounts (id, owner_id, family, function, currency, '
      'created_at) VALUES (?, ?, ?, ?, ?, ?)',
      variables: [
        Variable(id),
        Variable(ownerId),
        Variable(function.family.code),
        Variable(function.code),
        Variable(currency.code),
        Variable(_nowMs()),
      ],
    );
    return Account(
      id: id,
      ownerId: ownerId,
      function: function,
      currency: currency,
    );
  }

  Future<Account?> _findGeneric(
    String ownerId,
    AccountFunction function,
    Currency currency,
  ) async {
    final row = await _db
        .customSelect(
          'SELECT id, archived_at FROM accounts '
          'WHERE owner_id = ? AND function = ? AND currency = ?',
          variables: [
            Variable(ownerId),
            Variable(function.code),
            Variable(currency.code),
          ],
        )
        .getSingleOrNull();
    if (row == null) return null;
    return Account(
      id: row.read<String>('id'),
      ownerId: ownerId,
      function: function,
      currency: currency,
      archived: row.read<int?>('archived_at') != null,
    );
  }

  Future<void> _requireOwner(String ownerId) async {
    final row = await _db
        .customSelect(
          'SELECT 1 FROM users WHERE id = ?',
          variables: [Variable(ownerId)],
        )
        .getSingleOrNull();
    if (row == null) {
      throw const AccountingException(AccountingErrorCode.ownerNotFound);
    }
  }

  /// Charge un compte et vérifie qu'il appartient à [ownerId].
  Future<Account> _loadAccount(String ownerId, String accountId) async {
    final row = await _db
        .customSelect(
          'SELECT owner_id, function, currency, archived_at '
          'FROM accounts WHERE id = ?',
          variables: [Variable(accountId)],
        )
        .getSingleOrNull();
    if (row == null) {
      throw const AccountingException(AccountingErrorCode.accountNotFound);
    }
    if (row.read<String>('owner_id') != ownerId) {
      throw const AccountingException(AccountingErrorCode.ownerMismatch);
    }
    return Account(
      id: accountId,
      ownerId: ownerId,
      function: AccountFunction.fromCode(row.read<String>('function')),
      currency: Currency(row.read<String>('currency')),
      archived: row.read<int?>('archived_at') != null,
    );
  }

  // --- Écritures (US-010, US-013, US-014) --------------------------------

  @override
  Future<CommandResult> post(PostEntryCommand command) async {
    command.validate();
    _checkNotFuture(command.occurredAt);
    final hash = payloadHash(command.canonicalPayload());
    return _guard(
      () => _db.transaction(() async {
        await _requireOwner(command.ownerId);
        final transactionId = _ids.newId();
        final existing = await _claimKey(
          id: transactionId,
          ownerId: command.ownerId,
          kind: command.kind.code,
          key: command.idempotencyKey,
          hash: hash,
          occurredAtMs: command.occurredAtMs,
        );
        if (existing != null) return existing;

        final accounts = <String, Account>{};
        for (final line in command.lines) {
          final account =
              accounts[line.accountId] ??
              await _loadAccount(command.ownerId, line.accountId);
          if (account.archived) {
            throw const AccountingException(
              AccountingErrorCode.accountArchived,
            );
          }
          if (account.currency != command.currency) {
            throw const AccountingException(
              AccountingErrorCode.currencyMismatch,
            );
          }
          accounts[line.accountId] = account;
        }

        final entryId = await _insertEntry(
          transactionId,
          command.ownerId,
          command.currency,
          [
            for (final line in command.lines)
              (line.accountId, line.side, line.amount.minor),
          ],
        );
        await _checkBoundedBalances(transactionId, accounts.values);
        await _markPosted(transactionId);
        return CommandResult(
          transactionId: transactionId,
          entryId: entryId,
          replayed: false,
        );
      }),
    );
  }

  // --- Contre-passation (US-012) -----------------------------------------

  @override
  Future<CommandResult> reverse(ReverseTransactionCommand command) async {
    command.validate();
    _checkNotFuture(command.occurredAt);
    final hash = payloadHash(command.canonicalPayload());
    return _guard(
      () => _db.transaction(() async {
        await _requireOwner(command.ownerId);
        // Rejeu d'abord : le résultat original est renvoyé même si la
        // cible est depuis REVERSED.
        final replay = await _findByKey(
          command.ownerId,
          command.idempotencyKey,
          hash,
        );
        if (replay != null) return replay;

        final target = await _db
            .customSelect(
              'SELECT t.owner_id, t.kind, t.status, e.id AS entry_id, '
              'e.currency FROM transactions t '
              'LEFT JOIN journal_entries e ON e.transaction_id = t.id '
              'WHERE t.id = ?',
              variables: [Variable(command.transactionId)],
            )
            .getSingleOrNull();
        if (target == null ||
            target.read<String>('owner_id') != command.ownerId) {
          throw const AccountingException(
            AccountingErrorCode.transactionNotFound,
          );
        }
        final status = target.read<String>('status');
        if (status == 'REVERSED') {
          throw const AccountingException(AccountingErrorCode.alreadyReversed);
        }
        final entryId = target.read<String?>('entry_id');
        if (status != 'POSTED' ||
            target.read<String>('kind') == 'REVERSAL' ||
            entryId == null) {
          throw const AccountingException(AccountingErrorCode.notReversible);
        }

        final reversalId = _ids.newId();
        final concurrent = await _claimKey(
          id: reversalId,
          ownerId: command.ownerId,
          kind: 'REVERSAL',
          key: command.idempotencyKey,
          hash: hash,
          occurredAtMs: command.occurredAtMs,
          reversalOf: command.transactionId,
        );
        if (concurrent != null) return concurrent;

        final lines = await _db
            .customSelect(
              'SELECT account_id, side, amount_minor FROM postings '
              'WHERE entry_id = ? ORDER BY line_no',
              variables: [Variable(entryId)],
            )
            .get();
        // Un compte archivé doit être réactivé explicitement avant toute
        // contre-passation qui le toucherait (décision du 6 décembre 2026).
        final touched = <Account>[
          for (final id in {
            for (final l in lines) l.read<String>('account_id'),
          })
            await _loadAccount(command.ownerId, id),
        ];
        if (touched.any((a) => a.archived)) {
          throw const AccountingException(AccountingErrorCode.accountArchived);
        }
        final reversalEntryId = await _insertEntry(
          reversalId,
          command.ownerId,
          Currency(target.read<String>('currency')),
          [
            for (final l in lines)
              (
                l.read<String>('account_id'),
                PostingSide.fromCode(l.read<String>('side')).opposite,
                l.read<int>('amount_minor'),
              ),
          ],
        );
        await _checkBoundedBalances(reversalId, touched);
        await _markPosted(reversalId);
        final marked = await _db.customUpdate(
          "UPDATE transactions SET status = 'REVERSED', reversed_at = ? "
          "WHERE id = ? AND status = 'POSTED'",
          variables: [Variable(_nowMs()), Variable(command.transactionId)],
        );
        if (marked != 1) {
          throw const AccountingException(AccountingErrorCode.alreadyReversed);
        }
        _step(LedgerStep.originalMarkedReversed);
        return CommandResult(
          transactionId: reversalId,
          entryId: reversalEntryId,
          replayed: false,
        );
      }),
    );
  }

  // --- Étapes communes ----------------------------------------------------

  /// Réserve la clé d'idempotence en insérant la transaction DRAFT. C'est
  /// la première écriture de la commande : la contrainte unique
  /// (owner_id, idempotency_key) arbitre aussi les demandes concurrentes.
  /// Renvoie le résultat original si la clé existe avec la même empreinte;
  /// lève [AccountingErrorCode.idempotencyConflict] si l'empreinte diffère.
  Future<CommandResult?> _claimKey({
    required String id,
    required String ownerId,
    required String kind,
    required String key,
    required String hash,
    required int occurredAtMs,
    String? reversalOf,
  }) async {
    final inserted = await _db.customUpdate(
      'INSERT INTO transactions (id, owner_id, kind, status, idempotency_key, '
      'payload_hash, occurred_at, recorded_at, reversal_of) '
      "VALUES (?, ?, ?, 'DRAFT', ?, ?, ?, ?, ?) "
      'ON CONFLICT (owner_id, idempotency_key) DO NOTHING',
      variables: [
        Variable(id),
        Variable(ownerId),
        Variable(kind),
        Variable(key),
        Variable(hash),
        Variable(occurredAtMs),
        Variable(_nowMs()),
        Variable(reversalOf),
      ],
      updateKind: UpdateKind.insert,
    );
    if (inserted == 1) {
      // Date civile figée, écrite dans la même transaction (schéma v4).
      await _db.customInsert(
        'INSERT INTO transaction_civil_dates (transaction_id, owner_id, '
        "occurred_on, time_zone, source) VALUES (?, ?, ?, ?, 'ENTRY')",
        variables: [
          Variable(id),
          Variable(ownerId),
          Variable(
            _zone.dateOf(
              DateTime.fromMillisecondsSinceEpoch(occurredAtMs, isUtc: true),
            ),
          ),
          Variable(_zone.id),
        ],
      );
      _step(LedgerStep.transactionInserted);
      return null;
    }
    return (await _findByKey(ownerId, key, hash))!;
  }

  /// Résultat original d'une clé déjà traitée, ou `null` si la clé est
  /// libre; conflit si la même clé porte une autre charge.
  Future<CommandResult?> _findByKey(
    String ownerId,
    String key,
    String hash,
  ) async {
    final original = await _db
        .customSelect(
          'SELECT t.id, t.payload_hash, e.id AS entry_id FROM transactions t '
          'LEFT JOIN journal_entries e ON e.transaction_id = t.id '
          'WHERE t.owner_id = ? AND t.idempotency_key = ?',
          variables: [Variable(ownerId), Variable(key)],
        )
        .getSingleOrNull();
    if (original == null) return null;
    if (original.read<String>('payload_hash') != hash) {
      throw const AccountingException(AccountingErrorCode.idempotencyConflict);
    }
    return CommandResult(
      transactionId: original.read<String>('id'),
      entryId: original.read<String>('entry_id'),
      replayed: true,
    );
  }

  Future<String> _insertEntry(
    String transactionId,
    String ownerId,
    Currency currency,
    List<(String, PostingSide, int)> lines,
  ) async {
    final entryId = _ids.newId();
    await _db.customInsert(
      'INSERT INTO journal_entries (id, transaction_id, owner_id, currency) '
      'VALUES (?, ?, ?, ?)',
      variables: [
        Variable(entryId),
        Variable(transactionId),
        Variable(ownerId),
        Variable(currency.code),
      ],
    );
    _step(LedgerStep.entryInserted);
    for (var i = 0; i < lines.length; i++) {
      final (accountId, side, amount) = lines[i];
      await _db.customInsert(
        'INSERT INTO postings (id, entry_id, owner_id, currency, account_id, '
        'line_no, side, amount_minor) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
        variables: [
          Variable(_ids.newId()),
          Variable(entryId),
          Variable(ownerId),
          Variable(currency.code),
          Variable(accountId),
          Variable(i + 1),
          Variable(side.code),
          Variable(amount),
        ],
      );
      _step(LedgerStep.postingInserted);
    }
    return entryId;
  }

  /// Solde opérationnel borné (ADR-063) : après les lignes de la
  /// transaction en cours, un compte borné doit rester dans ±10^15.
  Future<void> _checkBoundedBalances(
    String pendingTransactionId,
    Iterable<Account> accounts,
  ) async {
    for (final account in accounts.where((a) => a.function.bounded)) {
      final balance = await _signedBalance(
        account,
        includeTransactionId: pendingTransactionId,
      );
      if (!balance.isWithinMoneyRange) {
        throw const AccountingException(AccountingErrorCode.balanceOutOfRange);
      }
    }
  }

  Future<void> _markPosted(String transactionId) async {
    _step(LedgerStep.beforePost);
    await _db.customUpdate(
      "UPDATE transactions SET status = 'POSTED', posted_at = ? WHERE id = ?",
      variables: [Variable(_nowMs()), Variable(transactionId)],
    );
    _step(LedgerStep.posted);
  }

  // --- Soldes (US-011) ----------------------------------------------------

  @override
  Future<MoneyAggregate> balanceOf(String ownerId, String accountId) =>
      _guard(() async {
        final account = await _loadAccount(ownerId, accountId);
        return _signedBalance(account);
      });

  @override
  Future<Money> operationalBalanceOf(String ownerId, String accountId) =>
      _guard(() async {
        final account = await _loadAccount(ownerId, accountId);
        if (!account.function.bounded) {
          throw ArgumentError.value(accountId, 'accountId', 'solde non borné');
        }
        return (await _signedBalance(account)).toMoney();
      });

  /// Taille d'un paquet de lignes sommé par SQLite. 9 000 × 10^15 =
  /// 9·10^18 < 2^63 − 1 : une somme partielle ne peut jamais déborder.
  static const sumBucketRows = 9000;

  /// Complément exact de POSTED et REVERSED dans la contrainte CHECK de
  /// `transactions.status` (vérifié par test).
  static const _uncountedStatuses =
      "'DRAFT', 'PENDING_CONFIRMATION', 'REJECTED', 'CANCELLED'";

  static const _sqliteBusy = 5;
  static const _sqliteLocked = 6;
  static const _sqliteConstraint = 19;

  /// Solde exact dans le sens normal du compte, à partir des écritures
  /// POSTED et REVERSED (une écriture contre-passée reste comptée, sa
  /// contre-écriture l'annule). Les lignes sont sommées par paquets de
  /// [sumBucketRows] (rowid consécutifs) en entiers SQLite, puis les
  /// sommes partielles sont additionnées en BigInt : aucun flottant, aucun
  /// dépassement, quel que soit le volume historique (ADR-069).
  ///
  /// Les écritures non comptées sont écartées par leur petit nombre, au lieu
  /// de relire la transaction de chaque ligne : le résultat est le même
  /// (chaque ligne a une écriture et une transaction du même propriétaire,
  /// clés étrangères), le coût ne dépend plus de deux tables (ADR-102).
  Future<MoneyAggregate> _signedBalance(
    Account account, {
    String? includeTransactionId,
  }) async {
    final rows = await _db
        .customSelect(
          'SELECT sum(CASE p.side WHEN ? THEN p.amount_minor '
          'ELSE -p.amount_minor END) AS partial '
          'FROM postings p '
          'WHERE p.account_id = ? '
          'AND p.entry_id NOT IN ('
          'SELECT e.id FROM transactions t '
          'JOIN journal_entries e ON e.transaction_id = t.id '
          'WHERE t.owner_id = ? AND t.status IN ($_uncountedStatuses) '
          'AND t.id IS NOT ?) '
          'GROUP BY p.rowid / $_bucketRows',
          variables: [
            Variable(
              account.family.debitNormal
                  ? PostingSide.debit.code
                  : PostingSide.credit.code,
            ),
            Variable(account.id),
            Variable(account.ownerId),
            Variable(includeTransactionId),
          ],
        )
        .get();
    // Une seule instruction SELECT : SQLite la lit sur un instantané
    // cohérent de la base (aucune écriture concurrente visible à moitié).
    // Chaque ligne appartient à exactement un paquet (partition par rowid) :
    // ni omission ni doublon, et l'addition entière est indépendante de
    // l'ordre des paquets.
    var total = BigInt.zero;
    for (final row in rows) {
      total += BigInt.from(row.read<int>('partial'));
    }
    return MoneyAggregate(total, account.currency);
  }

  /// Toute erreur SQLite résiduelle devient une erreur comptable sans
  /// valeur : contrainte ou trigger → [AccountingErrorCode.integrityViolation],
  /// base occupée → [AccountingErrorCode.storageBusy], autre →
  /// [AccountingErrorCode.storageError]. Les erreurs métier passent telles
  /// quelles.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AccountingException {
      rethrow;
    } on MoneyException {
      rethrow;
    } on SqliteException catch (e) {
      throw AccountingException(switch (e.resultCode) {
        _sqliteConstraint => AccountingErrorCode.integrityViolation,
        _sqliteBusy || _sqliteLocked => AccountingErrorCode.storageBusy,
        _ => AccountingErrorCode.storageError,
      });
    }
  }
}
