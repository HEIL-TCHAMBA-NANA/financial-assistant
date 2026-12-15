import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_budget_store.dart';
import 'package:financial_assistant/features/accounting/domain/account.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_error.dart';
import 'package:financial_assistant/features/accounting/domain/commands.dart';
import 'package:financial_assistant/features/accounting/domain/transaction_kind.dart';
import 'package:financial_assistant/features/accounting/infrastructure/sqlite_accounting_ledger.dart';
import 'package:financial_assistant/features/wallets/application/wallet_repository.dart';
import 'package:financial_assistant/features/wallets/application/wallet_service.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';
import 'package:financial_assistant/features/wallets/domain/wallet_error.dart';
import 'package:financial_assistant/features/wallets/infrastructure/sqlite_wallet_repository.dart';

import '../../support/accounting_fixture.dart';

/// US-023 à US-031 : service des portefeuilles sur le vrai registre et une
/// base SQLite réelle (en mémoire, ou fichier pour la persistance).
/// Données fictives uniquement.
const xaf = Currency.xaf;
final when = DateTime.utc(2026, 12, 6, 9);
Money m(int v) => Money(v, xaf);

Matcher throwsWallet(WalletErrorCode code) =>
    throwsA(isA<WalletException>().having((e) => e.code, 'code', code));

Matcher throwsAccounting(AccountingErrorCode code) =>
    throwsA(isA<AccountingException>().having((e) => e.code, 'code', code));

/// Dépôt qui échoue sur demande, pour éprouver l'atomicité.
final class _FailingRepository implements WalletRepository {
  _FailingRepository(this.inner);

  final WalletRepository inner;
  String? failOn;

  void _maybeFail(String step) {
    if (failOn == step) throw StateError('interruption simulée : $step');
  }

  @override
  Future<void> insertWallet(Wallet w, DateTime at) async {
    _maybeFail('insertWallet');
    await inner.insertWallet(w, at);
  }

  @override
  Future<void> markAdjusted({
    required String reconciliationId,
    required String transactionId,
    required AdjustmentReason reason,
    required String? note,
    required DateTime at,
  }) async {
    _maybeFail('markAdjusted');
    await inner.markAdjusted(
      reconciliationId: reconciliationId,
      transactionId: transactionId,
      reason: reason,
      note: note,
      at: at,
    );
  }

  @override
  Future<void> insertStatusEvent(
    String o,
    String w,
    WalletStatusAction a,
    DateTime at,
  ) async {
    _maybeFail('insertStatusEvent');
    await inner.insertStatusEvent(o, w, a, at);
  }

  @override
  Future<bool> claimReceipt({
    required String ownerId,
    required String key,
    required String command,
    required String hash,
    required String resultId,
    required DateTime at,
  }) async {
    _maybeFail('claimReceipt');
    return inner.claimReceipt(
      ownerId: ownerId,
      key: key,
      command: command,
      hash: hash,
      resultId: resultId,
      at: at,
    );
  }

  @override
  Future<void> renameWallet(
    String o,
    String w,
    String oldLabel,
    String newLabel,
    DateTime at,
  ) async {
    _maybeFail('renameWallet');
    await inner.renameWallet(o, w, oldLabel, newLabel, at);
  }

  @override
  Future<List<WalletLabelChange>> labelChanges(String w) =>
      inner.labelChanges(w);

  @override
  Future<Wallet?> wallet(String o, String w) => inner.wallet(o, w);
  @override
  Future<List<Wallet>> wallets(String o) => inner.wallets(o);
  @override
  Future<Wallet?> walletByAccount(String o, String a) =>
      inner.walletByAccount(o, a);
  @override
  Future<List<WalletStatusEvent>> statusEvents(String w) =>
      inner.statusEvents(w);
  @override
  Future<void> insertInstrument(String o, AccessInstrument i) =>
      inner.insertInstrument(o, i);
  @override
  Future<AccessInstrument?> instrument(String o, String i) =>
      inner.instrument(o, i);
  @override
  Future<List<AccessInstrument>> instruments(String w) => inner.instruments(w);
  @override
  Future<void> deactivateInstrument(String i, DateTime at) =>
      inner.deactivateInstrument(i, at);
  @override
  Future<void> insertReconciliation(String o, Reconciliation r) =>
      inner.insertReconciliation(o, r);
  @override
  Future<Reconciliation?> reconciliation(String o, String id) =>
      inner.reconciliation(o, id);
  @override
  Future<List<Reconciliation>> reconciliations(String w) =>
      inner.reconciliations(w);
  @override
  Future<({String command, String hash, String resultId})?> receipt(
    String o,
    String k,
  ) => inner.receipt(o, k);
}

void main() {
  late AppDatabase db;
  late SqliteAccountingLedger ledger;
  late _FailingRepository repo;
  late WalletService service;
  late SqlFixture sql;
  late String owner;
  var seq = 0;
  String key() => 'w-key-${(seq++).toString().padLeft(5, '0')}';

  WalletService build(AppDatabase database) {
    ledger = SqliteAccountingLedger(database);
    repo = _FailingRepository(SqliteWalletRepository(database));
    return WalletService(
      ledger: ledger,
      budget: SqliteBudgetStore(database),
      repository: repo,
      unitOfWork: DriftUnitOfWork(database),
    );
  }

  Future<Wallet> create(
    String label, {
    int? opening,
    WalletType type = WalletType.cash,
    String? idempotencyKey,
  }) => service.createWallet(
    ownerId: owner,
    idempotencyKey: idempotencyKey ?? key(),
    label: label,
    type: type,
    occurredAt: when,
    opening: opening == null ? null : m(opening),
  );

  Future<int> bal(Wallet w) async => (await service.balance(w)).minor;

  setUp(() async {
    db = AppDatabase.inMemory();
    service = build(db);
    sql = SqlFixture(db);
    owner = await service.bootstrap();
  });
  tearDown(() => db.close());

  group('US-023 Création, relation 1–1, Unicode', () {
    test('AC-023-01 : portefeuille valide créé et accessible', () async {
      final w = await create('Caisse', opening: 0);
      expect((await service.wallet(owner, w.id)).label, 'Caisse');
      expect(w.policy, BalancePolicy.nonNegative);
      final acc = await sql.select(
        'SELECT a.function, a.owner_id FROM wallets w '
        'JOIN accounts a ON a.id = w.account_id WHERE w.id = ?',
        [w.id],
      );
      expect(acc.single.read<String>('function'), 'WALLET');
      expect(acc.single.read<String>('owner_id'), owner);
    });

    test(
      '1–1 : deux portefeuilles = deux comptes distincts, aucun partagé',
      () async {
        final a = await create('A');
        final b = await create('B');
        expect(a.accountId, isNot(b.accountId));
        await expectLater(
          sql.exec(
            'INSERT INTO wallets (id, owner_id, account_id, currency, '
            "account_function, type, balance_policy, label, created_at) "
            "VALUES (?, ?, ?, 'XAF', 'WALLET', 'CASH', 'NON_NEGATIVE', 'C', 0)",
            [SqlFixture.ids.newId(), owner, a.accountId],
          ),
          throwsSql('UNIQUE'),
        );
        // Un compte non WALLET ne peut pas porter un portefeuille.
        final fees = (await sql.select(
          "SELECT id FROM accounts WHERE function = 'FEES'",
        )).single.read<String>('id');
        await expectLater(
          sql.exec(
            'INSERT INTO wallets (id, owner_id, account_id, currency, '
            "account_function, type, balance_policy, label, created_at) "
            "VALUES (?, ?, ?, 'XAF', 'WALLET', 'CASH', 'NON_NEGATIVE', 'C', 0)",
            [SqlFixture.ids.newId(), owner, fees],
          ),
          throwsSql('FOREIGN KEY'),
        );
      },
    );

    test('aucun solde stocké : pas de colonne de solde', () async {
      for (final t in ['wallets', 'access_instruments']) {
        final cols = await sql.select(
          "SELECT name FROM pragma_table_info('$t')",
        );
        expect(
          cols.map((c) => c.read<String>('name')),
          // balance_policy est une règle, pas un montant.
          isNot(
            contains(matches(r'^(balance|solde)(_minor)?$|amount|_balance$')),
          ),
          reason: t,
        );
      }
    });

    test('libellés Unicode conservés tels que saisis (NFC ≠ NFD)', () async {
      const nfc = 'Épargne – tontine 💰';
      const nfd = 'Épargne – tontine 💰';
      final a = await create(nfc);
      final b = await create(nfd);
      expect((await service.wallet(owner, a.id)).label, nfc);
      expect((await service.wallet(owner, b.id)).label, nfd);
      final ar = await create('محفظة نقود');
      expect((await service.wallet(owner, ar.id)).label, 'محفظة نقود');
    });

    test('libellés invalides refusés', () async {
      for (final bad in ['', '   ', 'a' * 61, 'ligne\nretour', 'x\u0000']) {
        await expectLater(
          create(bad),
          throwsWallet(WalletErrorCode.invalidLabel),
          reason: bad,
        );
      }
      expect(('é' * 60).runes.length, 60);
      await create('é' * 60);
    });

    test('tous les types validés, politique NON_NEGATIVE', () async {
      for (final t in WalletType.values) {
        final w = await create(t.label, type: t);
        expect(w.type, t);
        expect(w.policy, BalancePolicy.nonNegative);
      }
    });
  });

  group('US-024 Soldes d\'ouverture', () {
    test('solde nul : aucune écriture, aucune ligne nulle', () async {
      final w = await create('Vide', opening: 0);
      expect(await bal(w), 0);
      expect(await sql.count('transactions'), 0);
      expect(await sql.count('postings'), 0);
    });

    test(
      'AC-024-01 : 40 000 passe par les capitaux, ni revenu ni dîme',
      () async {
        final w = await create('Caisse', opening: 40000);
        expect(await bal(w), 40000);
        final rows = await sql.select(
          'SELECT t.kind, a.function, p.side, p.amount_minor FROM postings p '
          'JOIN journal_entries e ON e.id = p.entry_id '
          'JOIN transactions t ON t.id = e.transaction_id '
          'JOIN accounts a ON a.id = p.account_id ORDER BY p.line_no',
        );
        expect(
          rows.map(
            (r) =>
                '${r.read<String>('kind')}/${r.read<String>('function')}/'
                '${r.read<String>('side')}/${r.read<int>('amount_minor')}',
          ),
          [
            'OPENING_BALANCE/WALLET/DEBIT/40000',
            'OPENING_BALANCE/OPENING_EQUITY/CREDIT/40000',
          ],
        );
        final income = await sql.select(
          'SELECT count(*) AS n FROM postings p JOIN accounts a '
          "ON a.id = p.account_id WHERE a.family = 'INCOME'",
        );
        expect(income.single.read<int>('n'), 0, reason: 'pas un revenu');
      },
    );

    test('ouverture négative interdite', () async {
      await expectLater(
        create('X', opening: -1),
        throwsWallet(WalletErrorCode.openingNegativeForbidden),
      );
      expect(await sql.count('wallets'), 0);
      final w = await create('Y');
      await expectLater(
        service.recordOpening(
          ownerId: owner,
          idempotencyKey: key(),
          walletId: w.id,
          amount: m(-5),
          occurredAt: when,
        ),
        throwsWallet(WalletErrorCode.openingNegativeForbidden),
      );
    });

    test('ouverture ultérieure, puis seconde ouverture refusée (service et '
        'trigger)', () async {
      final w = await create('Banque', type: WalletType.bankAccount);
      await service.recordOpening(
        ownerId: owner,
        idempotencyKey: key(),
        walletId: w.id,
        amount: m(1000),
        occurredAt: when,
      );
      await expectLater(
        service.recordOpening(
          ownerId: owner,
          idempotencyKey: key(),
          walletId: w.id,
          amount: m(5),
          occurredAt: when,
        ),
        throwsWallet(WalletErrorCode.openingAlreadyExists),
      );
      // Même en contournant le service, le trigger refuse la seconde.
      final equity = (await sql.select(
        "SELECT id FROM accounts WHERE function = 'OPENING_EQUITY'",
      )).single.read<String>('id');
      await expectLater(
        ledger.post(
          PostEntryCommand(
            ownerId: owner,
            idempotencyKey: key(),
            occurredAt: when,
            currency: xaf,
            kind: TransactionKind.openingBalance,
            lines: [
              PostingLine(
                accountId: w.accountId,
                side: PostingSide.debit,
                amount: m(5),
              ),
              PostingLine(
                accountId: equity,
                side: PostingSide.credit,
                amount: m(5),
              ),
            ],
          ),
        ),
        throwsAccounting(AccountingErrorCode.integrityViolation),
      );
      expect(await bal(w), 1000);
    });

    test(
      'correction : contre-passation traçable puis nouvelle ouverture',
      () async {
        final w = await create('Caisse', opening: 40000);
        await service.reverseOpening(
          ownerId: owner,
          idempotencyKey: key(),
          walletId: w.id,
          occurredAt: when,
        );
        expect(await bal(w), 0);
        await service.recordOpening(
          ownerId: owner,
          idempotencyKey: key(),
          walletId: w.id,
          amount: m(45000),
          occurredAt: when,
        );
        expect(await bal(w), 45000);
        final h = await service.history(owner, w.id);
        expect(h.map((e) => '${e.item.kind.code}:${e.item.status}'), [
          'OPENING_BALANCE:REVERSED',
          'REVERSAL:POSTED',
          'OPENING_BALANCE:POSTED',
        ]);
        await expectLater(
          service.reverseOpening(
            ownerId: owner,
            idempotencyKey: key(),
            walletId: (await create('Sans ouverture')).id,
            occurredAt: when,
          ),
          throwsWallet(WalletErrorCode.noActiveOpening),
        );
      },
    );
  });

  group('US-027 / US-028 Transferts et frais', () {
    late Wallet cash;
    late Wallet momo;
    setUp(() async {
      cash = await create('Caisse', opening: 50000);
      momo = await create('MoMo', type: WalletType.mobileMoney, opening: 0);
    });

    Future<MoneyAggregate> treasury() => service.treasury(owner);

    test('AC-027-01 : transfert 10 000 sans frais, total conservé', () async {
      final before = await treasury();
      await service.transfer(
        ownerId: owner,
        idempotencyKey: key(),
        sourceWalletId: cash.id,
        destinationWalletId: momo.id,
        amount: m(10000),
        occurredAt: when,
      );
      expect(await bal(cash), 40000);
      expect(await bal(momo), 10000);
      expect(await treasury(), before);
    });

    test('AC-028-01 : frais ajoutés au départ, le total baisse des frais '
        'seulement', () async {
      final before = await treasury();
      await service.transfer(
        ownerId: owner,
        idempotencyKey: key(),
        sourceWalletId: cash.id,
        destinationWalletId: momo.id,
        amount: m(10000),
        fee: m(100),
        occurredAt: when,
      );
      expect(await bal(cash), 39900);
      expect(await bal(momo), 10000);
      expect((before - await treasury()).minor, BigInt.from(100));
      final fees = await sql.select(
        "SELECT t.kind FROM postings p JOIN accounts a ON a.id = p.account_id "
        'JOIN journal_entries e ON e.id = p.entry_id '
        'JOIN transactions t ON t.id = e.transaction_id '
        "WHERE a.function = 'FEES'",
      );
      expect(fees.single.read<String>('kind'), 'TRANSFER');
      expect(await sql.count('transactions'), 2, reason: 'une seule écriture');
    });

    test(
      'historique : contrepartie = portefeuille, frais côté source',
      () async {
        await service.transfer(
          ownerId: owner,
          idempotencyKey: key(),
          sourceWalletId: cash.id,
          destinationWalletId: momo.id,
          amount: m(10000),
          fee: m(100),
          occurredAt: when,
        );
        final out = (await service.history(owner, cash.id)).last;
        expect(out.counterpartLabels, ['MoMo']);
        expect(out.includesFees, isTrue);
        final inc = (await service.history(owner, momo.id)).last;
        expect(inc.counterpartLabels, ['Caisse']);
        expect(inc.includesFees, isFalse);
      },
    );

    test('frais retenus à l\'arrivée', () async {
      await service.transfer(
        ownerId: owner,
        idempotencyKey: key(),
        sourceWalletId: cash.id,
        destinationWalletId: momo.id,
        amount: m(10000),
        fee: m(150),
        feeMode: TransferFeeMode.deductedAtDestination,
        occurredAt: when,
      );
      expect(await bal(cash), 40000);
      expect(await bal(momo), 9850);
    });

    test('frais isolés : seule charge FEES', () async {
      await service.recordFee(
        ownerId: owner,
        idempotencyKey: key(),
        walletId: momo.id,
        fee: m(50),
        occurredAt: when,
        confirmNegativeBalance: true,
      );
      expect(await bal(momo), -50);
    });

    test(
      'même portefeuille, montants invalides, frais ≥ montant reçu',
      () async {
        await expectLater(
          service.transfer(
            ownerId: owner,
            idempotencyKey: key(),
            sourceWalletId: cash.id,
            destinationWalletId: cash.id,
            amount: m(1),
            occurredAt: when,
          ),
          throwsWallet(WalletErrorCode.sameWallet),
        );
        for (final (amount, fee) in [(0, 0), (-1, 0), (100, -1)]) {
          await expectLater(
            service.transfer(
              ownerId: owner,
              idempotencyKey: key(),
              sourceWalletId: cash.id,
              destinationWalletId: momo.id,
              amount: m(amount),
              fee: m(fee),
              occurredAt: when,
            ),
            throwsWallet(WalletErrorCode.invalidAmount),
          );
        }
        await expectLater(
          service.transfer(
            ownerId: owner,
            idempotencyKey: key(),
            sourceWalletId: cash.id,
            destinationWalletId: momo.id,
            amount: m(100),
            fee: m(100),
            feeMode: TransferFeeMode.deductedAtDestination,
            occurredAt: when,
          ),
          throwsWallet(WalletErrorCode.invalidAmount),
        );
        expect(await sql.count('transactions'), 1, reason: 'ouverture seule');
      },
    );

    test('devises différentes refusées', () async {
      await expectLater(
        service.transfer(
          ownerId: owner,
          idempotencyKey: key(),
          sourceWalletId: cash.id,
          destinationWalletId: momo.id,
          amount: Money(10, Currency('EUR')),
          occurredAt: when,
        ),
        throwsWallet(WalletErrorCode.currencyMismatch),
      );
    });

    test(
      'solde négatif : confirmation exigée, puis enregistré et signalé',
      () async {
        await expectLater(
          service.transfer(
            ownerId: owner,
            idempotencyKey: 'neg-transfer-1',
            sourceWalletId: momo.id,
            destinationWalletId: cash.id,
            amount: m(500),
            fee: m(25),
            occurredAt: when,
          ),
          throwsWallet(WalletErrorCode.negativeBalanceConfirmationRequired),
        );
        expect(await bal(momo), 0, reason: 'rien écrit sans confirmation');
        expect(await service.walletsNeedingReconciliation(owner), isEmpty);
        await service.transfer(
          ownerId: owner,
          idempotencyKey: 'neg-transfer-1',
          sourceWalletId: momo.id,
          destinationWalletId: cash.id,
          amount: m(500),
          fee: m(25),
          occurredAt: when,
          confirmNegativeBalance: true,
        );
        expect(await bal(momo), -525);
        final alerts = await service.walletsNeedingReconciliation(owner);
        expect(alerts.single.wallet.id, momo.id);
        // Aucune correction automatique : aucune écriture de dette, de
        // revenu ni d'ajustement.
        final kinds = await sql.select(
          'SELECT DISTINCT kind FROM transactions',
        );
        expect(kinds.map((r) => r.read<String>('kind')).toSet(), {
          'OPENING_BALANCE',
          'TRANSFER',
        });
      },
    );
  });

  group('Instruments d\'accès', () {
    test(
      'un instrument ne crée ni compte ni solde ; trésorerie inchangée',
      () async {
        final momo = await create(
          'MoMo',
          type: WalletType.mobileMoney,
          opening: 20000,
        );
        final accounts = await sql.count('accounts');
        final before = await service.treasury(owner);
        final card = await service.addInstrument(
          ownerId: owner,
          idempotencyKey: key(),
          walletId: momo.id,
          kind: InstrumentKind.virtualCard,
          label: 'Carte virtuelle MoMo',
        );
        expect(card.active, isTrue);
        expect(await sql.count('accounts'), accounts);
        expect(await service.treasury(owner), before);
        expect(
          before.minor,
          BigInt.from(20000),
          reason: 'pas de double compte',
        );
      },
    );

    test('aucune colonne de numéro, CVV, PIN ou secret', () async {
      final cols = await sql.select(
        "SELECT name FROM pragma_table_info('access_instruments')",
      );
      expect(cols.map((c) => c.read<String>('name')).toSet(), {
        'id',
        'owner_id',
        'wallet_id',
        'kind',
        'label',
        'status',
        'created_at',
        'deactivated_at',
      });
    });

    test('désactivation unique, puis immuable', () async {
      final w = await create('Banque', type: WalletType.bankAccount);
      final card = await service.addInstrument(
        ownerId: owner,
        idempotencyKey: key(),
        walletId: w.id,
        kind: InstrumentKind.debitCard,
        label: 'Carte de débit',
      );
      await service.deactivateInstrument(
        ownerId: owner,
        idempotencyKey: key(),
        instrumentId: card.id,
      );
      expect((await service.instruments(w.id)).single.active, isFalse);
      await expectLater(
        service.deactivateInstrument(
          ownerId: owner,
          idempotencyKey: key(),
          instrumentId: card.id,
        ),
        throwsWallet(WalletErrorCode.instrumentNotActive),
      );
      await expectLater(
        sql.exec("UPDATE access_instruments SET status = 'ACTIVE'"),
        throwsSql('INSTRUMENT_IMMUTABLE'),
      );
    });
  });

  group('US-029 / US-030 Rapprochement', () {
    late Wallet cash;
    setUp(() async => cash = await create('Caisse', opening: 10000));

    Future<Reconciliation> check(int observed) => service.checkBalance(
      ownerId: owner,
      idempotencyKey: key(),
      walletId: cash.id,
      observed: m(observed),
    );

    Future<Reconciliation> adjust(
      Reconciliation r, {
      bool reviewed = true,
      bool confirmed = true,
      String? note,
    }) => service.adjustBalance(
      ownerId: owner,
      idempotencyKey: key(),
      reconciliationId: r.id,
      reason: AdjustmentReason.countingError,
      causeReviewed: reviewed,
      confirmed: confirmed,
      note: note,
    );

    test('AC-029-01 : contrôle sans effet comptable, écart affiché', () async {
      final tx = await sql.count('transactions');
      final ok = await check(10000);
      expect(ok.status, ReconciliationStatus.matched);
      final r = await check(9200);
      expect(r.status, ReconciliationStatus.difference);
      expect(r.difference.minor, BigInt.from(-800));
      expect(await sql.count('transactions'), tx);
      expect(await bal(cash), 10000);
    });

    test(
      'AC-030-01 : ajustement justifié, confirmé, auditable (perte)',
      () async {
        final r = await check(9200);
        await expectLater(
          adjust(r, reviewed: false),
          throwsWallet(WalletErrorCode.causeReviewRequired),
        );
        await expectLater(
          adjust(r, confirmed: false),
          throwsWallet(WalletErrorCode.adjustmentNotConfirmed),
        );
        final done = await adjust(
          r,
          note: 'Billet de 1 000 introuvable — vérifié',
        );
        expect(done.status, ReconciliationStatus.adjusted);
        expect(done.note, 'Billet de 1 000 introuvable — vérifié');
        expect(await bal(cash), 9200);
        final rows = await sql.select(
          'SELECT a.function, p.side FROM postings p '
          'JOIN accounts a ON a.id = p.account_id '
          'JOIN journal_entries e ON e.id = p.entry_id '
          'WHERE e.transaction_id = ? ORDER BY p.line_no',
          [done.adjustmentTransactionId],
        );
        expect(
          rows.map(
            (x) => '${x.read<String>('function')}/${x.read<String>('side')}',
          ),
          ['RECONCILIATION_LOSS/DEBIT', 'WALLET/CREDIT'],
        );
        await expectLater(
          adjust(done),
          throwsWallet(WalletErrorCode.reconciliationNotAdjustable),
        );
      },
    );

    test('gain : RECONCILIATION_GAIN, séparé des revenus', () async {
      final r = await adjust(await check(10300));
      expect(await bal(cash), 10300);
      final rows = await sql.select(
        'SELECT a.function FROM postings p JOIN accounts a ON a.id = p.account_id '
        'JOIN journal_entries e ON e.id = p.entry_id WHERE e.transaction_id = ? '
        "AND p.side = 'CREDIT'",
        [r.adjustmentTransactionId],
      );
      expect(rows.single.read<String>('function'), 'RECONCILIATION_GAIN');
    });

    test(
      'contrôle obsolète refusé, même si le solde final est identique',
      () async {
        final r = await check(9000);
        final momo = await create('MoMo', opening: 0);
        // Aller-retour : le solde de la caisse revient à 10 000.
        await service.transfer(
          ownerId: owner,
          idempotencyKey: key(),
          sourceWalletId: cash.id,
          destinationWalletId: momo.id,
          amount: m(500),
          occurredAt: when,
        );
        await service.transfer(
          ownerId: owner,
          idempotencyKey: key(),
          sourceWalletId: momo.id,
          destinationWalletId: cash.id,
          amount: m(500),
          occurredAt: when,
        );
        expect(await bal(cash), 10000);
        expect(await service.isFresh(owner, r), isFalse);
        await expectLater(
          adjust(r),
          throwsWallet(WalletErrorCode.staleReconciliation),
        );
        expect(await bal(cash), 10000);
      },
    );

    test('fraîcheur et ajustement atomiques : échec après l\'écriture = '
        'aucune trace', () async {
      final r = await check(9500);
      final tx = await sql.count('transactions');
      repo.failOn = 'markAdjusted';
      await expectLater(adjust(r), throwsStateError);
      repo.failOn = null;
      expect(await sql.count('transactions'), tx);
      expect(await bal(cash), 10000);
      expect(
        (await service.reconciliations(cash.id)).last.status,
        ReconciliationStatus.difference,
      );
      await adjust(r);
      expect(await bal(cash), 9500);
    });
  });

  group('MNT-002 Renommage tracé', () {
    Future<void> rename(Wallet w, String label, {String? k}) =>
        service.renameWallet(
          ownerId: owner,
          idempotencyKey: k ?? key(),
          walletId: w.id,
          label: label,
        );

    test('libellé changé, historique gardé, aucun effet comptable', () async {
      final w = await create('Caisse', opening: 5000);
      final before = await sql.select(
        'SELECT count(*) AS n FROM transactions',
        const [],
      );
      await rename(w, 'Caisse maison');
      await rename(w, 'Tirelire 🐷');
      expect((await service.wallet(owner, w.id)).label, 'Tirelire 🐷');
      final changes = await service.labelChanges(w.id);
      expect(
        [for (final c in changes) (c.oldLabel, c.newLabel)],
        [('Caisse', 'Caisse maison'), ('Caisse maison', 'Tirelire 🐷')],
      );
      expect(await bal(w), 5000);
      final after = await sql.select(
        'SELECT count(*) AS n FROM transactions',
        const [],
      );
      expect(after.single.read<int>('n'), before.single.read<int>('n'));
    });

    test(
      'libellé invalide, identique ou portefeuille archivé : refus',
      () async {
        final w = await create('Caisse', opening: 0);
        await expectLater(
          rename(w, '   '),
          throwsWallet(WalletErrorCode.invalidLabel),
        );
        await expectLater(
          rename(w, 'x' * 61),
          throwsWallet(WalletErrorCode.invalidLabel),
        );
        await expectLater(
          rename(w, 'Caisse'),
          throwsWallet(WalletErrorCode.labelUnchanged),
        );
        await service.archiveWallet(
          ownerId: owner,
          idempotencyKey: key(),
          walletId: w.id,
        );
        await expectLater(
          rename(w, 'Autre'),
          throwsWallet(WalletErrorCode.walletArchived),
        );
        expect(await service.labelChanges(w.id), isEmpty);
      },
    );

    test(
      'idempotence : rejeu sans effet, contenu différent en conflit',
      () async {
        final w = await create('Caisse', opening: 0);
        await rename(w, 'MoMo perso', k: 'rename-key-01');
        await rename(w, 'MoMo perso', k: 'rename-key-01');
        expect(await service.labelChanges(w.id), hasLength(1));
        await expectLater(
          rename(w, 'Autre', k: 'rename-key-01'),
          throwsWallet(WalletErrorCode.idempotencyConflict),
        );
      },
    );

    test('échec pendant le renommage : rien n\'est écrit', () async {
      final w = await create('Caisse', opening: 0);
      repo.failOn = 'renameWallet';
      await expectLater(rename(w, 'Autre'), throwsA(isA<StateError>()));
      repo.failOn = null;
      expect((await service.wallet(owner, w.id)).label, 'Caisse');
      expect(await service.labelChanges(w.id), isEmpty);
    });

    test('la base refuse un libellé changé sans trace', () async {
      final w = await create('Caisse', opening: 0);
      await expectLater(
        db.customStatement(
          "UPDATE wallets SET label = 'Autre' WHERE id = '${w.id}'",
        ),
        throwsA(predicate((e) => '$e'.contains('WALLET_LABEL_UNTRACKED'))),
      );
    });
  });

  group('US-031 Archivage et réactivation', () {
    test(
      'AC-031-01 : solde non nul refusé ; nul accepté ; historique gardé',
      () async {
        final w = await create('Caisse', opening: 3000);
        final momo = await create('MoMo', opening: 0);
        await expectLater(
          service.archiveWallet(
            ownerId: owner,
            idempotencyKey: key(),
            walletId: w.id,
          ),
          throwsWallet(WalletErrorCode.balanceNotZero),
        );
        await service.transfer(
          ownerId: owner,
          idempotencyKey: key(),
          sourceWalletId: w.id,
          destinationWalletId: momo.id,
          amount: m(3000),
          occurredAt: when,
        );
        await service.archiveWallet(
          ownerId: owner,
          idempotencyKey: key(),
          walletId: w.id,
        );
        expect((await service.wallet(owner, w.id)).archived, isTrue);
        expect(await service.history(owner, w.id), hasLength(2));
        expect(
          (await service.walletSummaries(
            owner,
            archived: true,
          )).single.wallet.id,
          w.id,
        );
      },
    );

    test('opérations et contre-passations refusées tant que non réactivé ; '
        'réactivation explicite et tracée', () async {
      final w = await create('Caisse', opening: 0);
      final momo = await create('MoMo', opening: 1000);
      final t = await service.transfer(
        ownerId: owner,
        idempotencyKey: key(),
        sourceWalletId: momo.id,
        destinationWalletId: w.id,
        amount: m(400),
        occurredAt: when,
      );
      await service.transfer(
        ownerId: owner,
        idempotencyKey: key(),
        sourceWalletId: w.id,
        destinationWalletId: momo.id,
        amount: m(400),
        occurredAt: when,
      );
      final card = await service.addInstrument(
        ownerId: owner,
        idempotencyKey: key(),
        walletId: w.id,
        kind: InstrumentKind.prepaidLinkedCard,
        label: 'Carte liée',
      );
      await service.archiveWallet(
        ownerId: owner,
        idempotencyKey: key(),
        walletId: w.id,
      );
      expect((await service.instruments(w.id)).single.active, isFalse);
      await expectLater(
        service.recordFee(
          ownerId: owner,
          idempotencyKey: key(),
          walletId: w.id,
          fee: m(1),
          occurredAt: when,
          confirmNegativeBalance: true,
        ),
        throwsWallet(WalletErrorCode.walletArchived),
      );
      await expectLater(
        ledger.reverse(
          ReverseTransactionCommand(
            ownerId: owner,
            idempotencyKey: key(),
            transactionId: t.transactionId,
            occurredAt: when,
          ),
        ),
        throwsAccounting(AccountingErrorCode.accountArchived),
      );
      await expectLater(
        service.addInstrument(
          ownerId: owner,
          idempotencyKey: key(),
          walletId: w.id,
          kind: InstrumentKind.other,
          label: 'Autre',
        ),
        throwsWallet(WalletErrorCode.walletArchived),
      );
      await service.reactivateWallet(
        ownerId: owner,
        idempotencyKey: key(),
        walletId: w.id,
      );
      expect((await service.wallet(owner, w.id)).archived, isFalse);
      expect((await service.statusEvents(w.id)).map((e) => e.action), [
        WalletStatusAction.archived,
        WalletStatusAction.reactivated,
      ]);
      expect(
        (await service.instruments(w.id)).single.active,
        isFalse,
        reason: 'instrument non réactivé automatiquement (${card.id})',
      );
      await expectLater(
        service.reactivateWallet(
          ownerId: owner,
          idempotencyKey: key(),
          walletId: w.id,
        ),
        throwsWallet(WalletErrorCode.walletNotArchived),
      );
    });
  });

  group('Atomicité et idempotence', () {
    test(
      'création interrompue après ouverture du compte : rien ne reste',
      () async {
        final accounts = await sql.count('accounts');
        repo.failOn = 'insertWallet';
        await expectLater(create('X', opening: 500), throwsStateError);
        repo.failOn = 'claimReceipt';
        await expectLater(create('Y', opening: 500), throwsStateError);
        repo.failOn = null;
        expect(await sql.count('accounts'), accounts);
        expect(await sql.count('wallets'), 0);
        expect(await sql.count('transactions'), 0);
        expect(await sql.count('command_receipts'), 0);
      },
    );

    test('archivage interrompu à la trace : compte toujours actif', () async {
      final w = await create('Caisse');
      repo.failOn = 'insertStatusEvent';
      await expectLater(
        service.archiveWallet(
          ownerId: owner,
          idempotencyKey: key(),
          walletId: w.id,
        ),
        throwsStateError,
      );
      repo.failOn = null;
      expect((await service.wallet(owner, w.id)).archived, isFalse);
    });

    test(
      'création rejouée : même portefeuille ; contenu différent : conflit',
      () async {
        final a = await create(
          'Caisse',
          opening: 100,
          idempotencyKey: 'create-001',
        );
        final b = await create(
          'Caisse',
          opening: 100,
          idempotencyKey: 'create-001',
        );
        expect(b.id, a.id);
        expect(await sql.count('wallets'), 1);
        expect(await sql.count('transactions'), 1);
        await expectLater(
          create('Caisse 2', opening: 100, idempotencyKey: 'create-001'),
          throwsWallet(WalletErrorCode.idempotencyConflict),
        );
      },
    );

    test(
      'transfert rejoué après archivage de la source : résultat original',
      () async {
        final a = await create('A', opening: 100);
        final b = await create('B');
        final first = await service.transfer(
          ownerId: owner,
          idempotencyKey: 'transfer-01',
          sourceWalletId: a.id,
          destinationWalletId: b.id,
          amount: m(100),
          occurredAt: when,
        );
        await service.archiveWallet(
          ownerId: owner,
          idempotencyKey: key(),
          walletId: a.id,
        );
        final again = await service.transfer(
          ownerId: owner,
          idempotencyKey: 'transfer-01',
          sourceWalletId: a.id,
          destinationWalletId: b.id,
          amount: m(100),
          occurredAt: when,
        );
        expect(again.replayed, isTrue);
        expect(again.transactionId, first.transactionId);
        await expectLater(
          service.transfer(
            ownerId: owner,
            idempotencyKey: 'transfer-01',
            sourceWalletId: a.id,
            destinationWalletId: b.id,
            amount: m(99),
            occurredAt: when,
          ),
          throwsAccounting(AccountingErrorCode.idempotencyConflict),
        );
      },
    );

    test(
      'clé partagée entre une écriture et une commande du module : conflit',
      () async {
        final a = await create('A', opening: 100);
        final b = await create('B');
        await service.transfer(
          ownerId: owner,
          idempotencyKey: 'shared-key-1',
          sourceWalletId: a.id,
          destinationWalletId: b.id,
          amount: m(10),
          occurredAt: when,
        );
        await expectLater(
          create('C', idempotencyKey: 'shared-key-1'),
          throwsWallet(WalletErrorCode.idempotencyConflict),
        );
        await create('D', idempotencyKey: 'shared-key-2');
        await expectLater(
          service.recordFee(
            ownerId: owner,
            idempotencyKey: 'shared-key-2',
            walletId: a.id,
            fee: m(1),
            occurredAt: when,
          ),
          throwsWallet(WalletErrorCode.idempotencyConflict),
        );
      },
    );

    test('demandes concurrentes, même clé : un seul portefeuille', () async {
      final results = await Future.wait([
        for (var i = 0; i < 10; i++)
          create('Caisse', opening: 100, idempotencyKey: 'concurrent-1'),
      ]);
      expect(results.map((w) => w.id).toSet(), hasLength(1));
      expect(await sql.count('wallets'), 1);
      expect(await sql.count('transactions'), 1);
    });

    test('ajustement rejoué : un seul ajustement', () async {
      final w = await create('Caisse', opening: 1000);
      final r = await service.checkBalance(
        ownerId: owner,
        idempotencyKey: key(),
        walletId: w.id,
        observed: m(900),
      );
      Future<Reconciliation> go() => service.adjustBalance(
        ownerId: owner,
        idempotencyKey: 'adjust-k01',
        reconciliationId: r.id,
        reason: AdjustmentReason.other,
        causeReviewed: true,
        confirmed: true,
        note: 'Écart constaté',
      );
      final a = await go();
      final b = await go();
      expect(b.adjustmentTransactionId, a.adjustmentTransactionId);
      expect(await bal(w), 900);
    });
  });

  group('Comptes WALLET orphelins (anciens schémas)', () {
    test('détectés avec leur solde, jamais modifiés ni masqués', () async {
      // Compte WALLET créé directement dans le registre, comme en v2.
      final orphan = await ledger.openAccount(
        ownerId: owner,
        function: AccountFunction.wallet,
        currency: xaf,
      );
      final income = (await ledger.ensureGenericAccounts(
        owner,
        xaf,
      ))[AccountFunction.generalIncome]!;
      await ledger.post(
        PostEntryCommand(
          ownerId: owner,
          idempotencyKey: key(),
          occurredAt: when,
          currency: xaf,
          lines: [
            PostingLine(
              accountId: orphan.id,
              side: PostingSide.debit,
              amount: m(7500),
            ),
            PostingLine(
              accountId: income.id,
              side: PostingSide.credit,
              amount: m(7500),
            ),
          ],
        ),
      );
      await create('Caisse', opening: 1000);
      final tx = await sql.count('transactions');
      final orphans = await service.orphanWalletAccounts(owner);
      expect(orphans.single.accountId, orphan.id);
      expect(orphans.single.balance.minor, BigInt.from(7500));
      expect(await sql.count('transactions'), tx, reason: 'aucune écriture');
      expect(await sql.count('wallets'), 1, reason: 'aucune conversion');
    });

    test('aucun orphelin dans une base normale', () async {
      await create('Caisse', opening: 1000);
      expect(await service.orphanWalletAccounts(owner), isEmpty);
    });
  });

  group('Reçus de commandes (ADR-075)', () {
    Future<Map<String, int>> counts() async => {
      for (final t in [
        'wallets',
        'accounts',
        'transactions',
        'postings',
        'access_instruments',
        'reconciliations',
        'wallet_status_events',
        'command_receipts',
      ])
        t: await sql.count(t),
    };

    test('échec avant ou au moment du reçu : ni effet ni reçu', () async {
      final w = await create('Caisse', opening: 1000);
      final r = await service.checkBalance(
        ownerId: owner,
        idempotencyKey: key(),
        walletId: w.id,
        observed: m(900),
      );
      final before = await counts();
      for (final step in ['markAdjusted', 'claimReceipt']) {
        repo.failOn = step;
        await expectLater(
          service.adjustBalance(
            ownerId: owner,
            idempotencyKey: 'receipt-fail-1',
            reconciliationId: r.id,
            reason: AdjustmentReason.other,
            causeReviewed: true,
            confirmed: true,
          ),
          throwsStateError,
          reason: step,
        );
        expect(await counts(), before, reason: step);
      }
      repo.failOn = null;
      final done = await service.adjustBalance(
        ownerId: owner,
        idempotencyKey: 'receipt-fail-1',
        reconciliationId: r.id,
        reason: AdjustmentReason.other,
        causeReviewed: true,
        confirmed: true,
      );
      expect(done.status, ReconciliationStatus.adjusted);
    });

    test('échec métier : aucun reçu, la clé reste libre', () async {
      final w = await create('Caisse', opening: 1000);
      final receipts = await sql.count('command_receipts');
      await expectLater(
        service.archiveWallet(
          ownerId: owner,
          idempotencyKey: 'receipt-fail-2',
          walletId: w.id,
        ),
        throwsWallet(WalletErrorCode.balanceNotZero),
      );
      expect(await sql.count('command_receipts'), receipts);
    });

    test(
      'rejeu de chaque commande du module : aucun effet supplémentaire',
      () async {
        final w = await service.createWallet(
          ownerId: owner,
          idempotencyKey: 'replay-create',
          label: 'Caisse',
          type: WalletType.cash,
          occurredAt: when,
          opening: m(1000),
        );
        final empty = await service.createWallet(
          ownerId: owner,
          idempotencyKey: 'replay-create-2',
          label: 'Vide',
          type: WalletType.other,
          occurredAt: when,
        );
        final card = await service.addInstrument(
          ownerId: owner,
          idempotencyKey: 'replay-card',
          walletId: w.id,
          kind: InstrumentKind.debitCard,
          label: 'Carte',
        );
        final check = await service.checkBalance(
          ownerId: owner,
          idempotencyKey: 'replay-check',
          walletId: w.id,
          observed: m(950),
        );
        final commands = <Future<Object?> Function()>[
          () => service.createWallet(
            ownerId: owner,
            idempotencyKey: 'replay-create',
            label: 'Caisse',
            type: WalletType.cash,
            occurredAt: when,
            opening: m(1000),
          ),
          () => service.addInstrument(
            ownerId: owner,
            idempotencyKey: 'replay-card',
            walletId: w.id,
            kind: InstrumentKind.debitCard,
            label: 'Carte',
          ),
          () => service.deactivateInstrument(
            ownerId: owner,
            idempotencyKey: 'replay-deactivate',
            instrumentId: card.id,
          ),
          () => service.checkBalance(
            ownerId: owner,
            idempotencyKey: 'replay-check',
            walletId: w.id,
            observed: m(950),
          ),
          () => service.adjustBalance(
            ownerId: owner,
            idempotencyKey: 'replay-adjust',
            reconciliationId: check.id,
            reason: AdjustmentReason.countingError,
            causeReviewed: true,
            confirmed: true,
          ),
          () => service.archiveWallet(
            ownerId: owner,
            idempotencyKey: 'replay-archive',
            walletId: empty.id,
          ),
          () => service.reactivateWallet(
            ownerId: owner,
            idempotencyKey: 'replay-reactivate',
            walletId: empty.id,
          ),
        ];
        for (final c in commands) {
          await c();
        }
        final after = await counts();
        for (final c in commands) {
          await c();
          expect(await counts(), after, reason: 'rejeu sans effet');
        }
        expect(await bal(w), 950);
      },
    );
  });

  test(
    'persistance : données identiques après réouverture d\'un fichier',
    () async {
      final dir = await Directory.systemTemp.createTemp('fa_wallets_');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/app.db');
      var fdb = AppDatabase(NativeDatabase(file));
      var s = build(fdb);
      final o = await s.bootstrap();
      final w = await s.createWallet(
        ownerId: o,
        idempotencyKey: 'persist-w1',
        label: 'Épargne 💰',
        type: WalletType.cash,
        occurredAt: when,
        opening: m(7000),
      );
      final momo = await s.createWallet(
        ownerId: o,
        idempotencyKey: 'persist-w2',
        label: 'MoMo',
        type: WalletType.mobileMoney,
        occurredAt: when,
      );
      await s.transfer(
        ownerId: o,
        idempotencyKey: 'persist-t1',
        sourceWalletId: w.id,
        destinationWalletId: momo.id,
        amount: m(2000),
        fee: m(50),
        occurredAt: when,
      );
      await s.addInstrument(
        ownerId: o,
        idempotencyKey: 'persist-i1',
        walletId: momo.id,
        kind: InstrumentKind.virtualCard,
        label: 'Carte',
      );
      final r = await s.checkBalance(
        ownerId: o,
        idempotencyKey: 'persist-c1',
        walletId: w.id,
        observed: m(4900),
      );
      final before = [
        for (final x in await s.walletSummaries(o))
          '${x.wallet.label}=${x.balance.minor}',
      ];
      await fdb.close();

      fdb = AppDatabase(NativeDatabase(file));
      addTearDown(fdb.close);
      s = build(fdb);
      expect(await s.bootstrap(), o, reason: 'même propriétaire');
      expect([
        for (final x in await s.walletSummaries(o))
          '${x.wallet.label}=${x.balance.minor}',
      ], before);
      expect(before, ['Épargne 💰=4950', 'MoMo=2000']);
      expect((await s.instruments(momo.id)).single.label, 'Carte');
      expect(await s.isFresh(o, r), isTrue);
      final again = await s.createWallet(
        ownerId: o,
        idempotencyKey: 'persist-w1',
        label: 'Épargne 💰',
        type: WalletType.cash,
        occurredAt: when,
        opening: m(7000),
      );
      expect(again.id, w.id, reason: 'idempotence conservée');
    },
  );
}
