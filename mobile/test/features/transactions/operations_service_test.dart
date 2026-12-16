import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_budget_store.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_error.dart';
import 'package:financial_assistant/features/accounting/domain/transaction_kind.dart';
import 'package:financial_assistant/features/accounting/infrastructure/sqlite_accounting_ledger.dart';
import 'package:financial_assistant/features/transactions/application/operations_repository.dart';
import 'package:financial_assistant/features/transactions/application/operations_service.dart';
import 'package:financial_assistant/features/transactions/domain/category.dart';
import 'package:financial_assistant/features/transactions/domain/operation.dart';
import 'package:financial_assistant/features/transactions/domain/search_text.dart';
import 'package:financial_assistant/features/transactions/infrastructure/sqlite_operations_repository.dart';
import 'package:financial_assistant/features/wallets/application/wallet_service.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';
import 'package:financial_assistant/features/wallets/infrastructure/sqlite_wallet_repository.dart';

import '../../support/accounting_fixture.dart';
import '../../support/gen.dart';

/// US-032 à US-041 sur le vrai registre et une base SQLite réelle.
/// Données fictives uniquement.
const xaf = Currency.xaf;
Money m(int v) => Money(v, xaf);
final day = DateTime.utc(2026, 12, 1, 9);

Matcher throwsOp(OperationErrorCode code) =>
    throwsA(isA<OperationException>().having((e) => e.code, 'code', code));

/// Dépôt qui échoue sur demande (atomicité).
final class _Failing implements OperationsRepository {
  _Failing(this.inner);
  final OperationsRepository inner;
  bool failDetails = false;

  @override
  Future<List<HistoryItem>> feeRefundsOf(String ownerId, String id) =>
      inner.feeRefundsOf(ownerId, id);

  @override
  Future<({int refundable, int refunded})> feeRefundTotals(String id) =>
      inner.feeRefundTotals(id);

  @override
  Future<void> insertFeeRefund({
    required String transactionId,
    required String ownerId,
    required String refundOf,
  }) => inner.insertFeeRefund(
    transactionId: transactionId,
    ownerId: ownerId,
    refundOf: refundOf,
  );

  @override
  Future<void> setCategoryEssential(
    String ownerId,
    String id,
    bool essential,
    DateTime at,
  ) => inner.setCategoryEssential(ownerId, id, essential, at);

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
  }) async {
    if (failDetails) throw StateError('interruption simulée');
    await inner.insertDetails(
      transactionId: transactionId,
      ownerId: ownerId,
      categoryId: categoryId,
      categoryKind: categoryKind,
      note: note,
      noteSearch: noteSearch,
      refundOf: refundOf,
      corrects: corrects,
    );
  }

  @override
  Future<void> updateMetadata({
    required String transactionId,
    required String? categoryId,
    required CategoryKind? categoryKind,
    required String? note,
    required String? noteSearch,
  }) => inner.updateMetadata(
    transactionId: transactionId,
    categoryId: categoryId,
    categoryKind: categoryKind,
    note: note,
    noteSearch: noteSearch,
  );
  @override
  Future<List<MetadataChange>> metadataChanges(String id) =>
      inner.metadataChanges(id);
  @override
  Future<List<Category>> categories(String o) => inner.categories(o);
  @override
  Future<Category?> category(String o, String id) => inner.category(o, id);
  @override
  Future<void> insertCategory(String o, Category c, String s) =>
      inner.insertCategory(o, c, s);
  @override
  Future<void> renameCategory(String id, String l, String s) =>
      inner.renameCategory(id, l, s);
  @override
  Future<void> archiveCategory(String id, DateTime at) =>
      inner.archiveCategory(id, at);
  @override
  Future<bool> activeLabelExists(
    String o,
    CategoryKind k,
    String s, {
    String? exceptId,
  }) => inner.activeLabelExists(o, k, s, exceptId: exceptId);
  @override
  Future<HistoryPage> history(
    String o,
    HistoryFilter f,
    HistoryCursor? a,
    int l,
  ) => inner.history(o, f, a, l);
  @override
  Future<HistoryItem?> item(String o, String id) => inner.item(o, id);
  @override
  Future<List<HistoryItem>> refundsOf(String o, String id) =>
      inner.refundsOf(o, id);
  @override
  Future<({int refundable, int refunded})> refundTotals(String id) =>
      inner.refundTotals(id);
  @override
  Future<({String command, String hash, String resultId})?> receipt(
    String o,
    String k,
  ) => inner.receipt(o, k);
  @override
  Future<bool> claimReceipt({
    required String ownerId,
    required String key,
    required String command,
    required String hash,
    required String resultId,
    required DateTime at,
  }) => inner.claimReceipt(
    ownerId: ownerId,
    key: key,
    command: command,
    hash: hash,
    resultId: resultId,
    at: at,
  );
}

void main() {
  late AppDatabase db;
  late WalletService wallets;
  late OperationsService ops;
  late _Failing repo;
  late SqlFixture sql;
  late String owner;
  late Wallet cash;
  late Wallet momo;
  late Map<String, Category> cats;
  var seq = 0;
  String key() => 'op-key-${(seq++).toString().padLeft(5, '0')}';

  (WalletService, OperationsService) build(AppDatabase d) {
    final ledger = SqliteAccountingLedger(d);
    final w = WalletService(
      ledger: ledger,
      budget: SqliteBudgetStore(d),
      repository: SqliteWalletRepository(d),
      unitOfWork: DriftUnitOfWork(d),
    );
    repo = _Failing(SqliteOperationsRepository(d));
    return (
      w,
      OperationsService(
        ledger: ledger,
        budget: SqliteBudgetStore(d),
        wallets: w,
        repository: repo,
        unitOfWork: DriftUnitOfWork(d),
      ),
    );
  }

  Future<int> bal(Wallet w) async => (await wallets.balance(w)).minor;

  Future<String> expense(
    int amount, {
    Wallet? w,
    String category = 'Alimentation',
    int? fee,
    DateTime? at,
    String? note,
    bool confirm = false,
  }) => ops.recordExpense(
    ownerId: owner,
    idempotencyKey: key(),
    walletId: (w ?? cash).id,
    amount: m(amount),
    occurredAt: at ?? day,
    categoryId: cats[category]!.id,
    fee: fee == null ? null : m(fee),
    note: note,
    confirmNegativeBalance: confirm,
  );

  setUp(() async {
    db = AppDatabase.inMemory();
    (wallets, ops) = build(db);
    sql = SqlFixture(db);
    owner = await wallets.bootstrap();
    await ops.ensureDefaultCategories(owner);
    cats = {for (final c in await ops.categories(owner)) c.label: c};
    cash = await wallets.createWallet(
      ownerId: owner,
      idempotencyKey: key(),
      label: 'Caisse',
      type: WalletType.cash,
      occurredAt: day,
      opening: m(50000),
    );
    momo = await wallets.createWallet(
      ownerId: owner,
      idempotencyKey: key(),
      label: 'MoMo',
      type: WalletType.mobileMoney,
      occurredAt: day,
    );
  });
  tearDown(() => db.close());

  group('US-035 Catégories', () {
    test(
      'catégories par défaut créées une seule fois, liste validée',
      () async {
        await ops.ensureDefaultCategories(owner);
        final all = await ops.categories(owner);
        expect(all.where((c) => c.kind == CategoryKind.income), hasLength(7));
        expect(all.where((c) => c.kind == CategoryKind.expense), hasLength(18));
        expect(cats.keys, containsAll(['Dîme', 'Cours de soutien', 'Hygiène']));
      },
    );

    test('ajout Unicode, doublon (insensible aux accents) refusé, '
        'renommage et archivage', () async {
      final c = await ops.addCategory(
        ownerId: owner,
        idempotencyKey: key(),
        kind: CategoryKind.expense,
        label: 'Épargne scolaire 📚',
      );
      expect(c.label, 'Épargne scolaire 📚');
      await expectLater(
        ops.addCategory(
          ownerId: owner,
          idempotencyKey: key(),
          kind: CategoryKind.expense,
          label: 'ALIMENTATION',
        ),
        throwsOp(OperationErrorCode.duplicateCategory),
      );
      await expectLater(
        ops.addCategory(
          ownerId: owner,
          idempotencyKey: key(),
          kind: CategoryKind.expense,
          label: 'Etudes',
        ),
        throwsOp(OperationErrorCode.duplicateCategory),
        reason: '« Études » existe déjà',
      );
      await ops.renameCategory(
        ownerId: owner,
        idempotencyKey: key(),
        categoryId: c.id,
        label: 'Scolarité',
      );
      final tx = await expense(100, category: 'Transport');
      await ops.archiveCategory(
        ownerId: owner,
        idempotencyKey: key(),
        categoryId: cats['Transport']!.id,
      );
      final item = (await ops.detail(owner, tx)).item;
      expect(item.categoryLabel, 'Transport', reason: 'historique conservé');
      await expectLater(
        expense(50, category: 'Transport'),
        throwsOp(OperationErrorCode.categoryArchived),
      );
    });

    test('catégorie de revenu refusée pour une dépense', () async {
      await expectLater(
        expense(100, category: 'Salaire'),
        throwsOp(OperationErrorCode.categoryKindMismatch),
      );
    });
  });

  group('US-032 / US-033 / US-036 Revenus, dépenses, notes, dates', () {
    test(
      'AC-032-01 : revenu confirmé augmente la trésorerie une seule fois',
      () async {
        final k = key();
        Future<String> go() => ops.recordIncome(
          ownerId: owner,
          idempotencyKey: k,
          walletId: momo.id,
          amount: m(120000),
          occurredAt: day,
          categoryId: cats['Salaire']!.id,
          note: 'Salaire de novembre — fictif',
        );
        final a = await go();
        final b = await go();
        expect(b, a);
        expect(await bal(momo), 120000);
        final d = (await ops.detail(owner, a)).item;
        expect(d.kind, TransactionKind.income);
        expect(d.categoryLabel, 'Salaire');
        expect(d.note, 'Salaire de novembre — fictif');
      },
    );

    test(
      'AC-033-01 : dépense avec frais ; solde négatif sur confirmation',
      () async {
        await expense(1000, fee: 50);
        expect(await bal(cash), 48950);
        final k = key();
        await expectLater(
          ops.recordExpense(
            ownerId: owner,
            idempotencyKey: k,
            walletId: momo.id,
            amount: m(300),
            occurredAt: day,
          ),
          throwsOp(OperationErrorCode.negativeBalanceConfirmationRequired),
        );
        await ops.recordExpense(
          ownerId: owner,
          idempotencyKey: k,
          walletId: momo.id,
          amount: m(300),
          occurredAt: day,
          confirmNegativeBalance: true,
        );
        expect(await bal(momo), -300);
      },
    );

    test('dates : passée acceptée sans falsifier la saisie ; future refusée ; '
        'date civile figée', () async {
      final tx = await expense(100, at: DateTime.utc(2026, 3, 9, 23, 30));
      final d = (await ops.detail(owner, tx)).item;
      expect(d.occurredOn, '2026-03-10', reason: 'Douala = UTC+1');
      expect(d.recordedAt.isAfter(d.occurredAt), isTrue);
      expect(d.postedAt.isBefore(d.recordedAt), isFalse);
      await expectLater(
        expense(100, at: DateTime.now().toUtc().add(const Duration(days: 1))),
        throwsA(
          isA<AccountingException>().having(
            (e) => e.code,
            'code',
            AccountingErrorCode.futureDate,
          ),
        ),
      );
    });

    test(
      'note Unicode conservée telle quelle ; recherche sans accents',
      () async {
        await expense(700, note: 'Pain & Café — boulangerie Élysée');
        final page = await ops.history(
          owner,
          filter: const HistoryFilter(text: 'cafe elysee'),
        );
        expect(page.items.single.note, 'Pain & Café — boulangerie Élysée');
        expect(searchKey('Pain & Café — Élysée'), 'pain & cafe — elysee');
      },
    );
  });

  group('US-034 Remboursements de dépenses', () {
    test(
      'partiels et multiples, plafonnés, ni revenu ni répartition',
      () async {
        final exp = await expense(10000, fee: 200, category: 'Santé');
        Future<String> refund(int v, {Wallet? w}) => ops.recordRefund(
          ownerId: owner,
          idempotencyKey: key(),
          expenseTransactionId: exp,
          walletId: (w ?? momo).id,
          amount: m(v),
          occurredAt: day,
        );
        await refund(4000);
        await refund(6000, w: cash);
        await expectLater(
          refund(1),
          throwsOp(OperationErrorCode.refundExceedsRemaining),
          reason: 'frais non remboursables : plafond = 10 000',
        );
        final detail = await ops.detail(owner, exp);
        expect(detail.refunds, hasLength(2));
        expect(detail.remaining, m(0));
        expect(detail.refunds.first.categoryLabel, 'Santé');
        final income = await sql.select(
          'SELECT count(*) AS n FROM postings p JOIN accounts a '
          "ON a.id = p.account_id WHERE a.family = 'INCOME'",
        );
        expect(income.single.read<int>('n'), 0, reason: 'jamais un revenu');
        expect(await bal(cash), 50000 - 10200 + 6000);
      },
    );

    test('cible invalide : revenu ou dépense annulée', () async {
      final inc = await ops.recordIncome(
        ownerId: owner,
        idempotencyKey: key(),
        walletId: cash.id,
        amount: m(100),
        occurredAt: day,
      );
      final exp = await expense(500);
      await ops.cancel(
        ownerId: owner,
        idempotencyKey: key(),
        transactionId: exp,
      );
      for (final target in [inc, exp]) {
        await expectLater(
          ops.recordRefund(
            ownerId: owner,
            idempotencyKey: key(),
            expenseTransactionId: target,
            walletId: cash.id,
            amount: m(10),
            occurredAt: day,
          ),
          throwsOp(OperationErrorCode.refundTargetInvalid),
        );
      }
    });

    test('défense SQL : dépassement refusé même hors service', () async {
      final exp = await expense(100);
      await ops.recordRefund(
        ownerId: owner,
        idempotencyKey: key(),
        expenseTransactionId: exp,
        walletId: cash.id,
        amount: m(100),
        occurredAt: day,
      );
      // Remboursement écrit directement : le trigger refuse le lien.
      final (tx, entry) = await sql.draft(owner, kind: 'EXPENSE_REFUND');
      final expenseAcc = (await sql.select(
        "SELECT id FROM accounts WHERE function = 'GENERAL_EXPENSE'",
      )).single.read<String>('id');
      await sql.posting(entry, owner, cash.accountId, 1, 'DEBIT', 1);
      await sql.posting(entry, owner, expenseAcc, 2, 'CREDIT', 1);
      await sql.post(tx);
      await expectLater(
        sql.exec(
          'INSERT INTO transaction_details (transaction_id, owner_id, '
          'refund_of) VALUES (?, ?, ?)',
          [tx, owner, exp],
        ),
        throwsSql('REFUND_EXCEEDS_REMAINING'),
      );
    });
  });

  group('US-039 / US-040 Corrections et annulations', () {
    test(
      'AC-039-01 : contre-passation + remplacement, liens conservés',
      () async {
        final orig = await expense(5000, category: 'Transport', note: 'Taxi');
        final repl = await ops.correct(
          ownerId: owner,
          idempotencyKey: key(),
          transactionId: orig,
          walletId: momo.id,
          amount: m(4500),
          occurredAt: day,
          categoryId: cats['Transport']!.id,
          note: 'Taxi (montant corrigé)',
          confirmNegativeBalance: true,
        );
        final o = (await ops.detail(owner, orig)).item;
        final r = (await ops.detail(owner, repl)).item;
        expect(o.isCancelled, isTrue);
        expect(o.correctedBy, repl);
        expect(r.corrects, orig);
        expect(await bal(cash), 50000);
        expect(await bal(momo), -4500);
      },
    );

    test('correction interrompue : aucune correction partielle', () async {
      final orig = await expense(5000);
      final before = await sql.count('transactions');
      repo.failDetails = true;
      await expectLater(
        ops.correct(
          ownerId: owner,
          idempotencyKey: key(),
          transactionId: orig,
          walletId: cash.id,
          amount: m(4000),
          occurredAt: day,
        ),
        throwsStateError,
      );
      repo.failDetails = false;
      expect(await sql.count('transactions'), before);
      expect((await ops.detail(owner, orig)).item.isCancelled, isFalse);
      expect(await bal(cash), 45000);
    });

    test('dépense remboursée : ni correction ni annulation tant que des '
        'remboursements sont actifs', () async {
      final exp = await expense(3000);
      final refund = await ops.recordRefund(
        ownerId: owner,
        idempotencyKey: key(),
        expenseTransactionId: exp,
        walletId: cash.id,
        amount: m(1000),
        occurredAt: day,
      );
      await expectLater(
        ops.cancel(ownerId: owner, idempotencyKey: key(), transactionId: exp),
        throwsOp(OperationErrorCode.hasActiveRefunds),
      );
      await expectLater(
        ops.correct(
          ownerId: owner,
          idempotencyKey: key(),
          transactionId: exp,
          walletId: cash.id,
          amount: m(2000),
          occurredAt: day,
        ),
        throwsOp(OperationErrorCode.hasActiveRefunds),
      );
      // Correction du remboursement : plafond respecté, lien conservé.
      final newRefund = await ops.correct(
        ownerId: owner,
        idempotencyKey: key(),
        transactionId: refund,
        walletId: cash.id,
        amount: m(3000),
        occurredAt: day,
      );
      expect((await ops.detail(owner, newRefund)).item.refundOf, exp);
      await expectLater(
        ops.correct(
          ownerId: owner,
          idempotencyKey: key(),
          transactionId: newRefund,
          walletId: cash.id,
          amount: m(3001),
          occurredAt: day,
        ),
        throwsOp(OperationErrorCode.refundExceedsRemaining),
      );
      await ops.cancel(
        ownerId: owner,
        idempotencyKey: key(),
        transactionId: newRefund,
      );
      await ops.cancel(
        ownerId: owner,
        idempotencyKey: key(),
        transactionId: exp,
      );
      expect(await bal(cash), 50000);
    });

    test(
      'AC-040-01 : annulation d\'un transfert ; historique conservé',
      () async {
        final t = await wallets.transfer(
          ownerId: owner,
          idempotencyKey: key(),
          sourceWalletId: cash.id,
          destinationWalletId: momo.id,
          amount: m(1000),
          occurredAt: day,
        );
        await ops.cancel(
          ownerId: owner,
          idempotencyKey: key(),
          transactionId: t.transactionId,
        );
        expect(await bal(momo), 0);
        expect(
          (await ops.detail(owner, t.transactionId)).item.isCancelled,
          isTrue,
        );
        await expectLater(
          ops.cancel(
            ownerId: owner,
            idempotencyKey: key(),
            transactionId: t.transactionId,
          ),
          throwsOp(OperationErrorCode.notCancellable),
        );
      },
    );

    test('rejeu de chaque commande : aucun effet supplémentaire', () async {
      final exp = await expense(800);
      final commands = <Future<Object?> Function()>[
        () => ops.recordIncome(
          ownerId: owner,
          idempotencyKey: 'replay-inc',
          walletId: cash.id,
          amount: m(10),
          occurredAt: day,
        ),
        () => ops.recordRefund(
          ownerId: owner,
          idempotencyKey: 'replay-ref',
          expenseTransactionId: exp,
          walletId: cash.id,
          amount: m(100),
          occurredAt: day,
        ),
        () => ops.addCategory(
          ownerId: owner,
          idempotencyKey: 'replay-cat',
          kind: CategoryKind.income,
          label: 'Bourse',
        ),
      ];
      for (final c in commands) {
        await c();
      }
      final n = await sql.count('transactions');
      final r = await sql.count('command_receipts');
      for (final c in commands) {
        await c();
      }
      expect(await sql.count('transactions'), n);
      expect(await sql.count('command_receipts'), r);
      await expectLater(
        ops.recordIncome(
          ownerId: owner,
          idempotencyKey: 'replay-inc',
          walletId: cash.id,
          amount: m(11),
          occurredAt: day,
        ),
        throwsOp(OperationErrorCode.idempotencyConflict),
      );
    });
  });

  group('Modification des métadonnées (ADR-079)', () {
    test(
      'catégorie et note modifiées sans contre-passation, traçées',
      () async {
        final exp = await expense(1200, category: 'Transport', note: 'Taxi');
        final tx = await sql.count('transactions');
        await ops.updateMetadata(
          ownerId: owner,
          idempotencyKey: key(),
          transactionId: exp,
          categoryId: cats['Loisirs']!.id,
          note: 'Taxi — sortie cinéma',
        );
        expect(await sql.count('transactions'), tx, reason: 'aucune écriture');
        final d = (await ops.detail(owner, exp)).item;
        expect(d.categoryLabel, 'Loisirs');
        expect(d.note, 'Taxi — sortie cinéma');
        final changes = {
          for (final c in await ops.metadataChanges(exp)) c.field: c,
        };
        expect(changes.keys.toSet(), {'CATEGORY', 'NOTE'});
        expect(changes['CATEGORY']!.oldValue, cats['Transport']!.id);
        expect(changes['CATEGORY']!.newValue, cats['Loisirs']!.id);
        expect(changes['NOTE']!.oldValue, 'Taxi');
        expect(
          (await ops.history(
            owner,
            filter: const HistoryFilter(text: 'cinema'),
          )).items.single.transactionId,
          exp,
        );
        await expectLater(
          sql.exec('DELETE FROM transaction_metadata_changes'),
          throwsSql('METADATA_HISTORY_IMMUTABLE'),
        );
      },
    );

    test(
      'dépense remboursée : métadonnées modifiables, remboursements '
      'alignés ; catégorie d\'un remboursement non modifiable seule',
      () async {
        final exp = await expense(3000, category: 'Santé');
        final refund = await ops.recordRefund(
          ownerId: owner,
          idempotencyKey: key(),
          expenseTransactionId: exp,
          walletId: cash.id,
          amount: m(1000),
          occurredAt: day,
        );
        await ops.updateMetadata(
          ownerId: owner,
          idempotencyKey: key(),
          transactionId: exp,
          categoryId: cats['Hygiène']!.id,
          note: null,
        );
        expect((await ops.detail(owner, refund)).item.categoryLabel, 'Hygiène');
        expect(await ops.metadataChanges(refund), hasLength(1));
        await expectLater(
          ops.updateMetadata(
            ownerId: owner,
            idempotencyKey: key(),
            transactionId: refund,
            categoryId: cats['Santé']!.id,
            note: null,
          ),
          throwsOp(OperationErrorCode.refundCategoryFollowsExpense),
        );
        // La note d'un remboursement reste modifiable.
        await ops.updateMetadata(
          ownerId: owner,
          idempotencyKey: key(),
          transactionId: refund,
          categoryId: cats['Hygiène']!.id,
          note: 'Remboursement partiel',
        );
        expect(
          (await ops.detail(owner, refund)).item.note,
          'Remboursement partiel',
        );
      },
    );

    test(
      'opération annulée, mauvaise nature, catégorie archivée : refus',
      () async {
        final exp = await expense(500);
        await expectLater(
          ops.updateMetadata(
            ownerId: owner,
            idempotencyKey: key(),
            transactionId: exp,
            categoryId: cats['Salaire']!.id,
            note: null,
          ),
          throwsOp(OperationErrorCode.categoryKindMismatch),
        );
        await ops.cancel(
          ownerId: owner,
          idempotencyKey: key(),
          transactionId: exp,
        );
        await expectLater(
          ops.updateMetadata(
            ownerId: owner,
            idempotencyKey: key(),
            transactionId: exp,
            categoryId: null,
            note: 'x',
          ),
          throwsOp(OperationErrorCode.notEditable),
        );
        // Défense SQL : liens figés, opération annulée non modifiable.
        await expectLater(
          sql.exec(
            "UPDATE transaction_details SET note = 'y', note_search = 'y' "
            'WHERE transaction_id = ?',
            [exp],
          ),
          throwsSql('DETAILS_IMMUTABLE'),
        );
      },
    );
  });

  group('US-037 / US-038 Historique paginé et filtres', () {
    test('ordre déterministe ; pages concaténées = liste complète, sans '
        'doublon ni omission (graine $propertySeed)', () async {
      final gen = Gen(propertySeed);
      for (var i = 0; i < 37; i++) {
        await expense(
          gen.intInRange(1, 500),
          at: DateTime.utc(
            2026,
            11,
            gen.intInRange(1, 28),
            gen.intInRange(0, 23),
          ),
        );
      }
      final full = (await ops.history(owner, limit: 1000)).items;
      final ids = full.map((i) => i.transactionId).toList();
      for (var k = 0; k < full.length - 1; k++) {
        expect(
          full[k].occurredAt.isBefore(full[k + 1].occurredAt),
          isFalse,
          reason: 'tri décroissant par date réelle',
        );
      }
      for (final size in [1, 3, 7, 50]) {
        final seen = <String>[];
        HistoryCursor? cursor;
        do {
          final page = await ops.history(owner, after: cursor, limit: size);
          seen.addAll(page.items.map((i) => i.transactionId));
          cursor = page.next;
        } while (cursor != null);
        expect(seen, ids, reason: 'taille de page $size');
      }
    });

    test(
      'filtres : période, portefeuille, type, catégorie, non classée',
      () async {
        await expense(
          100,
          at: DateTime.utc(2026, 11, 5),
          category: 'Transport',
        );
        await expense(
          200,
          at: DateTime.utc(2026, 11, 20),
          w: momo,
          confirm: true,
        );
        await ops.recordIncome(
          ownerId: owner,
          idempotencyKey: key(),
          walletId: cash.id,
          amount: m(900),
          occurredAt: DateTime.utc(2026, 11, 10),
        );
        Future<int> count(HistoryFilter f) async =>
            (await ops.history(owner, filter: f)).items.length;
        expect(
          await count(
            const HistoryFilter(from: '2026-11-01', to: '2026-11-15'),
          ),
          2,
        );
        expect(await count(HistoryFilter(walletId: momo.id)), 1);
        expect(
          await count(const HistoryFilter(kinds: {TransactionKind.income})),
          1,
        );
        expect(
          await count(HistoryFilter(categoryId: cats['Transport']!.id)),
          1,
        );
        expect(
          await count(
            const HistoryFilter(
              uncategorizedOnly: true,
              kinds: {TransactionKind.income},
            ),
          ),
          1,
        );
      },
    );

    test('recherche : % et _ littéraux, plusieurs mots', () async {
      await expense(100, note: 'Remise 100% fidélité');
      await expense(200, note: 'Achat_rapide');
      await expense(300, note: 'Sans rapport');
      Future<List<String?>> find(String t) async => [
        for (final i in (await ops.history(
          owner,
          filter: HistoryFilter(text: t),
        )).items)
          i.note,
      ];
      expect(await find('100%'), ['Remise 100% fidélité']);
      expect(await find('_'), ['Achat_rapide']);
      expect(await find('FIDELITE remise'), ['Remise 100% fidélité']);
      expect(await find('%'), ['Remise 100% fidélité']);
    });

    test('filtre portefeuille : solde après chaque opération exact', () async {
      await expense(1000, at: DateTime.utc(2026, 12, 2));
      await expense(500, at: DateTime.utc(2026, 12, 3));
      final items = (await ops.history(
        owner,
        filter: HistoryFilter(walletId: cash.id),
      )).items;
      expect(items.map((i) => i.walletBalanceAfter!.minor.toInt()), [
        48500,
        49000,
        50000,
      ]);
    });
  });

  test(
    'persistance : historique, catégories et liens après réouverture',
    () async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      addTearDown(
        () => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false,
      );
      final dir = await Directory.systemTemp.createTemp('fa_ops_');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/app.db');
      var d = AppDatabase(NativeDatabase(file));
      var (w, o) = build(d);
      final ow = await w.bootstrap();
      await o.ensureDefaultCategories(ow);
      final c = {for (final x in await o.categories(ow)) x.label: x};
      final wl = await w.createWallet(
        ownerId: ow,
        idempotencyKey: 'p-w1-key',
        label: 'Caisse',
        type: WalletType.cash,
        occurredAt: day,
        opening: m(10000),
      );
      final exp = await o.recordExpense(
        ownerId: ow,
        idempotencyKey: 'p-e1-key',
        walletId: wl.id,
        amount: m(2000),
        occurredAt: day,
        categoryId: c['Santé']!.id,
        note: 'Pharmacie — fictif',
      );
      await o.recordRefund(
        ownerId: ow,
        idempotencyKey: 'p-r1-key',
        expenseTransactionId: exp,
        walletId: wl.id,
        amount: m(500),
        occurredAt: day,
      );
      final before = (await o.history(ow)).items
          .map((i) => i.transactionId)
          .toList();
      await d.close();
      d = AppDatabase(NativeDatabase(file));
      addTearDown(d.close);
      (w, o) = build(d);
      expect((await o.history(ow)).items.map((i) => i.transactionId), before);
      final detail = await o.detail(ow, exp);
      expect(detail.item.note, 'Pharmacie — fictif');
      expect(detail.remaining, m(1500));
      expect(await o.categories(ow), hasLength(25));
    },
  );
}
