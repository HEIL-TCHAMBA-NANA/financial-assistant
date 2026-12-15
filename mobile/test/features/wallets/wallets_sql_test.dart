import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_budget_store.dart';
import 'package:financial_assistant/features/accounting/infrastructure/sqlite_accounting_ledger.dart';
import 'package:financial_assistant/features/wallets/application/wallet_service.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';
import 'package:financial_assistant/features/wallets/infrastructure/sqlite_wallet_repository.dart';

import '../../support/accounting_fixture.dart';

/// Défense SQL du schéma v3 (ADR-075), par SQL direct. Données fictives.
void main() {
  late AppDatabase db;
  late SqlFixture f;
  late WalletService service;
  late String owner;
  late Wallet wallet;

  setUp(() async {
    db = AppDatabase.inMemory();
    f = SqlFixture(db);
    service = WalletService(
      ledger: SqliteAccountingLedger(db),
      budget: SqliteBudgetStore(db),
      repository: SqliteWalletRepository(db),
      unitOfWork: DriftUnitOfWork(db),
    );
    owner = await service.bootstrap();
    wallet = await service.createWallet(
      ownerId: owner,
      idempotencyKey: 'sql-wallet-1',
      label: 'Caisse',
      type: WalletType.cash,
      occurredAt: DateTime.utc(2026, 12, 6),
      opening: Money(1000, Currency.xaf),
    );
  });
  tearDown(() => db.close());

  test('structure d\'un portefeuille figée ; libellé modifiable s\'il est '
      'tracé (MNT-002) ; aucune suppression', () async {
    for (final (col, value) in [
      ('type', 'BANK_ACCOUNT'),
      ('currency', 'EUR'),
      ('account_id', SqlFixture.ids.newId()),
      ('balance_policy', 'NON_NEGATIVE'),
    ]) {
      if (col == 'balance_policy') continue; // valeur identique : sans effet
      await expectLater(
        f.exec('UPDATE wallets SET $col = ? WHERE id = ?', [value, wallet.id]),
        throwsA(anything),
        reason: col,
      );
    }
    await expectLater(
      f.exec("UPDATE wallets SET label = 'Caisse principale'"),
      throwsSql('WALLET_LABEL_UNTRACKED'),
    );
    await f.exec('INSERT INTO wallet_label_changes VALUES (?, ?, ?, ?, ?, ?)', [
      SqlFixture.ids.newId(),
      owner,
      wallet.id,
      wallet.label,
      'Caisse principale',
      1,
    ]);
    await f.exec("UPDATE wallets SET label = 'Caisse principale'");
    await expectLater(
      f.exec('DELETE FROM wallets'),
      throwsSql('WALLET_IMMUTABLE'),
    );
  });

  test('politique autre que NON_NEGATIVE refusée (pas de découvert)', () async {
    await expectLater(
      f.exec("UPDATE wallets SET balance_policy = 'NEGATIVE_ALLOWED'"),
      throwsA(anything),
    );
  });

  test('archivage du compte refusé tant que le solde n\'est pas nul', () async {
    await expectLater(
      f.exec('UPDATE accounts SET archived_at = 1 WHERE id = ?', [
        wallet.accountId,
      ]),
      throwsSql('BALANCE_NOT_ZERO'),
    );
  });

  test('ouverture mal formée refusée par le trigger', () async {
    final income = (await f.select(
      "SELECT id FROM accounts WHERE function = 'GENERAL_INCOME'",
    )).single.read<String>('id');
    final (tx, entry) = await f.draft(owner, kind: 'OPENING_BALANCE');
    await f.posting(entry, owner, wallet.accountId, 1, 'DEBIT', 10);
    await f.posting(entry, owner, income, 2, 'CREDIT', 10);
    await expectLater(f.post(tx), throwsSql('OPENING_INVALID'));
  });

  test('contrôle : seule transition DIFFERENCE → ADJUSTED, vers un '
      'ajustement validé ; aucune suppression', () async {
    final r = await service.checkBalance(
      ownerId: owner,
      idempotencyKey: 'sql-check-1',
      walletId: wallet.id,
      observed: Money(900, Currency.xaf),
    );
    await expectLater(
      f.exec(
        "UPDATE reconciliations SET status = 'ADJUSTED', reason = 'OTHER', "
        'adjusted_at = 1, adjustment_transaction_id = ? WHERE id = ?',
        [SqlFixture.ids.newId(), r.id],
      ),
      throwsA(anything),
    );
    await expectLater(
      f.exec('UPDATE reconciliations SET observed_minor = 1000'),
      throwsSql('RECONCILIATION_IMMUTABLE'),
    );
    await expectLater(
      f.exec('DELETE FROM reconciliations'),
      throwsSql('RECONCILIATION_IMMUTABLE'),
    );
    await expectLater(
      f.exec(
        'INSERT INTO reconciliations (id, owner_id, wallet_id, observed_minor, '
        "expected_minor, ledger_marker, checked_at, status) VALUES (?, ?, ?, "
        "5, 5, 0, 0, 'DIFFERENCE')",
        [SqlFixture.ids.newId(), owner, wallet.id],
      ),
      throwsSql('CHECK'),
      reason: 'DIFFERENCE impose observé ≠ attendu',
    );
  });

  test('reçus et événements : ajout seulement', () async {
    await service.archiveWallet(
      ownerId: owner,
      idempotencyKey: 'sql-archive-0',
      walletId: (await service.createWallet(
        ownerId: owner,
        idempotencyKey: 'sql-wallet-2',
        label: 'Vide',
        type: WalletType.other,
        occurredAt: DateTime.utc(2026, 12, 6),
      )).id,
    );
    await expectLater(
      f.exec("UPDATE command_receipts SET command = 'x'"),
      throwsSql('RECEIPT_IMMUTABLE'),
    );
    await expectLater(
      f.exec('DELETE FROM command_receipts'),
      throwsSql('RECEIPT_IMMUTABLE'),
    );
    await expectLater(
      f.exec("UPDATE wallet_status_events SET event = 'REACTIVATED'"),
      throwsSql('EVENT_IMMUTABLE'),
    );
    await expectLater(
      f.exec('DELETE FROM wallet_status_events'),
      throwsSql('EVENT_IMMUTABLE'),
    );
  });

  test('instrument : jamais créé désactivé ni sur portefeuille archivé, '
      'jamais pour un autre propriétaire', () async {
    await expectLater(
      f.exec(
        'INSERT INTO access_instruments (id, owner_id, wallet_id, kind, label, '
        "status, created_at, deactivated_at) VALUES (?, ?, ?, 'OTHER', 'x', "
        "'DEACTIVATED', 0, 0)",
        [SqlFixture.ids.newId(), owner, wallet.id],
      ),
      throwsSql('INSTRUMENT_INVALID'),
    );
    final intruder = await f.owner();
    await expectLater(
      f.exec(
        'INSERT INTO access_instruments (id, owner_id, wallet_id, kind, label, '
        "status, created_at) VALUES (?, ?, ?, 'OTHER', 'x', 'ACTIVE', 0)",
        [SqlFixture.ids.newId(), intruder, wallet.id],
      ),
      throwsSql('FOREIGN KEY'),
    );
  });
}
