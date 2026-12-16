import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/accounting/domain/account.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_error.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_ledger.dart';
import 'package:financial_assistant/features/accounting/domain/canonical_payload.dart';
import 'package:financial_assistant/features/accounting/domain/commands.dart';
import 'package:financial_assistant/features/accounting/domain/transaction_kind.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/transactions/application/operations_repository.dart';
import 'package:financial_assistant/features/transactions/domain/category.dart';
import 'package:financial_assistant/features/transactions/domain/operation.dart';
import 'package:financial_assistant/features/transactions/domain/operation_recorder.dart';
import 'package:financial_assistant/features/transactions/domain/search_text.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';
import 'package:financial_assistant/features/wallets/domain/wallet_lookup.dart';

/// Opérations ordinaires (US-032 à US-041, ADR-077 à ADR-079).
///
/// Délègue au registre (écritures, contre-passations, soldes, date civile,
/// refus des dates futures) et au module Wallet (portefeuilles). Chaque
/// commande est atomique : reçu, écritures et métadonnées dans une même
/// transaction SQLite ; un rejeu ne produit aucun effet supplémentaire.
/// Le registre budgétaire est écrit dans la même transaction (INV-014).
final class OperationsService implements OperationRecorder {
  OperationsService({
    required this._ledger,
    required this._budget,
    required this._wallets,
    required OperationsRepository repository,
    required UnitOfWork unitOfWork,
    this._ids = const SecureUuidGenerator(),
    DateTime Function()? clock,
  }) : _repo = repository,
       _uow = unitOfWork,
       _clock = clock ?? (() => DateTime.now().toUtc());

  final AccountingLedger _ledger;
  final BudgetRegister _budget;
  final WalletLookup _wallets;
  final OperationsRepository _repo;
  final UnitOfWork _uow;
  final IdGenerator _ids;
  final DateTime Function() _clock;

  static const currency = Currency.xaf;
  static const maxLabelChars = 60;
  static const maxNoteChars = 280;

  // --- Catégories (US-035) -------------------------------------------------

  /// Catégories par défaut, créées une seule fois (si aucune n'existe).
  @override
  Future<void> ensureDefaultCategories(String ownerId) => _uow.run(() async {
    if ((await _repo.categories(ownerId)).isNotEmpty) return;
    for (final (kind, labels) in [
      (CategoryKind.income, defaultIncomeCategories),
      (CategoryKind.expense, defaultExpenseCategories),
    ]) {
      for (final label in labels) {
        final id = _ids.newId();
        await _repo.insertCategory(
          ownerId,
          Category(
            id: id,
            kind: kind,
            label: label,
            isDefault: true,
            archived: false,
          ),
          searchKey(label),
        );
        if (kind == CategoryKind.expense &&
            defaultEssentialCategories.contains(label)) {
          await _repo.setCategoryEssential(ownerId, id, true, _clock());
        }
      }
    }
  });

  /// Enveloppes proposées à la saisie (port du module Budget).
  Future<List<Envelope>> envelopes(String ownerId) =>
      _budget.envelopes(ownerId);

  /// Portefeuilles actifs proposés à la saisie (port du module Wallet).
  Future<List<Wallet>> activeWallets(String ownerId) =>
      _wallets.activeWallets(ownerId);

  @override
  Future<List<Category>> categories(String ownerId) =>
      _repo.categories(ownerId);

  Future<Category> addCategory({
    required String ownerId,
    required String idempotencyKey,
    required CategoryKind kind,
    required String label,
  }) async {
    _checkLabel(label);
    final id = await _idempotent(
      ownerId,
      idempotencyKey,
      {
        'command': 'add_category',
        'version': '1',
        'owner_id': ownerId,
        'kind': kind.code,
        'label': CanonicalText(label),
      },
      () async {
        final key = searchKey(label);
        if (await _repo.activeLabelExists(ownerId, kind, key)) {
          throw const OperationException(OperationErrorCode.duplicateCategory);
        }
        final c = Category(
          id: _ids.newId(),
          kind: kind,
          label: label,
          isDefault: false,
          archived: false,
        );
        await _repo.insertCategory(ownerId, c, key);
        return c.id;
      },
    );
    return (await _repo.category(ownerId, id))!;
  }

  /// Renommer ne touche aucune écriture : l'historique affiche le nouveau
  /// libellé (métadonnée, ADR-050).
  Future<void> renameCategory({
    required String ownerId,
    required String idempotencyKey,
    required String categoryId,
    required String label,
  }) async {
    _checkLabel(label);
    await _idempotent(
      ownerId,
      idempotencyKey,
      {
        'command': 'rename_category',
        'version': '1',
        'owner_id': ownerId,
        'category_id': categoryId,
        'label': CanonicalText(label),
      },
      () async {
        final c = await _category(ownerId, categoryId);
        final key = searchKey(label);
        if (await _repo.activeLabelExists(
          ownerId,
          c.kind,
          key,
          exceptId: categoryId,
        )) {
          throw const OperationException(OperationErrorCode.duplicateCategory);
        }
        await _repo.renameCategory(categoryId, label, key);
        return categoryId;
      },
    );
  }

  /// Marque une catégorie de dépense essentielle ou non (DM-04). Simple
  /// métadonnée : aucune opération passée n'est modifiée.
  Future<void> setCategoryEssential({
    required String ownerId,
    required String idempotencyKey,
    required String categoryId,
    required bool essential,
  }) => _idempotent(
    ownerId,
    idempotencyKey,
    {
      'command': 'set_category_essential',
      'version': '1',
      'owner_id': ownerId,
      'category_id': categoryId,
      'essential': essential ? '1' : '0',
    },
    () async {
      final c = await _category(ownerId, categoryId);
      if (c.kind != CategoryKind.expense) {
        throw const OperationException(OperationErrorCode.categoryKindMismatch);
      }
      await _repo.setCategoryEssential(
        ownerId,
        categoryId,
        essential,
        _clock(),
      );
      return categoryId;
    },
  );

  /// Archivage : la catégorie n'est plus proposée ; l'historique associé
  /// est conservé.
  Future<void> archiveCategory({
    required String ownerId,
    required String idempotencyKey,
    required String categoryId,
  }) => _idempotent(
    ownerId,
    idempotencyKey,
    {
      'command': 'archive_category',
      'version': '1',
      'owner_id': ownerId,
      'category_id': categoryId,
    },
    () async {
      final c = await _category(ownerId, categoryId);
      if (!c.archived) await _repo.archiveCategory(categoryId, _clock());
      return categoryId;
    },
  );

  // --- Revenus et dépenses (US-032, US-033, US-036) --------------------------

  @override
  Future<String> recordIncome({
    required String ownerId,
    required String idempotencyKey,
    required String walletId,
    required Money amount,
    required DateTime occurredAt,
    String? categoryId,
    String? note,
    String? earmarkedEnvelopeId,
  }) => _recordOrdinary(
    ownerId: ownerId,
    key: idempotencyKey,
    kind: OperationKind.income,
    walletId: walletId,
    amount: amount,
    occurredAt: occurredAt,
    categoryId: categoryId,
    note: note,
    envelopeId: earmarkedEnvelopeId,
  );

  /// Dépense réelle : jamais bloquée ; solde négatif = confirmation
  /// explicite (ADR-051). Frais facultatifs : ligne FEES dans la même
  /// écriture, non remboursables.
  @override
  Future<String> recordExpense({
    required String ownerId,
    required String idempotencyKey,
    required String walletId,
    required Money amount,
    required DateTime occurredAt,
    String? categoryId,
    String? note,
    Money? fee,
    bool confirmNegativeBalance = false,
    String? envelopeId,
    String? derogationReason,
  }) => _recordOrdinary(
    ownerId: ownerId,
    key: idempotencyKey,
    kind: OperationKind.expense,
    derogationReason: derogationReason,
    walletId: walletId,
    amount: amount,
    occurredAt: occurredAt,
    categoryId: categoryId,
    note: note,
    fee: fee,
    confirmNegative: confirmNegativeBalance,
    envelopeId: envelopeId,
  );

  /// Remboursement d'une dépense ordinaire (US-034) : diminue la charge, ni
  /// revenu, ni répartition, ni dîme. Partiel ou multiple, jamais au-delà
  /// du montant remboursable. Catégorie = celle de la dépense.
  Future<String> recordRefund({
    required String ownerId,
    required String idempotencyKey,
    required String expenseTransactionId,
    required String walletId,
    required Money amount,
    required DateTime occurredAt,
    String? note,
  }) async {
    _checkAmount(amount);
    _checkNote(note);
    final payload = <String, Object>{
      'command': 'record_expense_refund',
      'version': '1',
      'owner_id': ownerId,
      'expense_id': expenseTransactionId,
      'wallet_id': walletId,
      'amount': amount.toDecimalString(),
      'occurred_at_ms': '${occurredAt.toUtc().millisecondsSinceEpoch}',
      'note': CanonicalText(note ?? ''),
    };
    return _idempotent(ownerId, idempotencyKey, payload, () async {
      final expense = await _repo.item(ownerId, expenseTransactionId);
      if (expense == null ||
          expense.kind != TransactionKind.expense ||
          expense.isCancelled) {
        throw const OperationException(OperationErrorCode.refundTargetInvalid);
      }
      final totals = await _repo.refundTotals(expenseTransactionId);
      if (totals.refunded + amount.minor > totals.refundable) {
        throw const OperationException(
          OperationErrorCode.refundExceedsRemaining,
        );
      }
      return _postOrdinary(
        ownerId: ownerId,
        ledgerKey: 'op:$idempotencyKey',
        kind: OperationKind.expenseRefund,
        wallet: await _activeWallet(ownerId, walletId),
        amount: amount,
        occurredAt: occurredAt,
        categoryId: expense.categoryId,
        categoryKind: expense.categoryId == null ? null : CategoryKind.expense,
        note: note,
        refundOf: expenseTransactionId,
        budgetRule: LikeTransaction(expenseTransactionId),
      );
    });
  }

  // --- Remboursement de frais (US-149, ADR-101) --------------------------------

  /// Opérations dont les frais sont remboursables.
  static const _feeOrigins = {
    TransactionKind.expense,
    TransactionKind.fee,
    TransactionKind.transfer,
  };

  /// Remboursement de tout ou partie des frais d'une opération : diminue
  /// FEES, revient à l'enveloppe qui les avait payés, n'est pas un revenu.
  Future<String> recordFeeRefund({
    required String ownerId,
    required String idempotencyKey,
    required String originalTransactionId,
    required String walletId,
    required Money amount,
    required DateTime occurredAt,
    String? note,
  }) async {
    _checkAmount(amount);
    _checkNote(note);
    final payload = <String, Object>{
      'command': 'record_fee_refund',
      'version': '1',
      'owner_id': ownerId,
      'original_id': originalTransactionId,
      'wallet_id': walletId,
      'amount': amount.toDecimalString(),
      'occurred_at_ms': '${occurredAt.toUtc().millisecondsSinceEpoch}',
      'note': CanonicalText(note ?? ''),
    };
    return _idempotent(ownerId, idempotencyKey, payload, () async {
      final original = await _repo.item(ownerId, originalTransactionId);
      final totals = await _repo.feeRefundTotals(originalTransactionId);
      if (original == null ||
          !_feeOrigins.contains(original.kind) ||
          original.isCancelled ||
          totals.refundable == 0) {
        throw const OperationException(OperationErrorCode.refundTargetInvalid);
      }
      if (totals.refunded + amount.minor > totals.refundable) {
        throw const OperationException(
          OperationErrorCode.refundExceedsRemaining,
        );
      }
      final wallet = await _activeWallet(ownerId, walletId);
      final generic = await _ledger.ensureGenericAccounts(ownerId, currency);
      final posted = await _ledger.post(
        PostEntryCommand(
          ownerId: ownerId,
          idempotencyKey: 'op:$idempotencyKey',
          occurredAt: occurredAt,
          currency: currency,
          kind: TransactionKind.feeRefund,
          lines: [
            _line(wallet.accountId, PostingSide.debit, amount.minor),
            _line(
              generic[AccountFunction.fees]!.id,
              PostingSide.credit,
              amount.minor,
            ),
          ],
        ),
      );
      final id = posted.transactionId;
      await _repo.insertDetails(
        transactionId: id,
        ownerId: ownerId,
        note: note,
        noteSearch: note == null ? null : searchKey(note),
      );
      await _repo.insertFeeRefund(
        transactionId: id,
        ownerId: ownerId,
        refundOf: originalTransactionId,
      );
      await _budget.recordTransaction(
        ownerId: ownerId,
        transactionId: id,
        rule: LikeFees(originalTransactionId),
      );
      return id;
    });
  }

  // --- Corrections et annulations (US-039, US-040) ---------------------------

  /// Correction : contre-passation de l'original **et** opération de
  /// remplacement, dans une même transaction ; lien `corrects` conservé.
  /// Refusée pour une dépense ayant des remboursements actifs.
  Future<String> correct({
    required String ownerId,
    required String idempotencyKey,
    required String transactionId,
    required String walletId,
    required Money amount,
    required DateTime occurredAt,
    String? categoryId,
    String? note,
    Money? fee,
    bool confirmNegativeBalance = false,
    String? envelopeId,
    String? derogationReason,
  }) async {
    _checkAmount(amount);
    _checkNote(note);
    final payload = <String, Object>{
      'command': 'correct_operation',
      'version': '1',
      'owner_id': ownerId,
      'transaction_id': transactionId,
      'wallet_id': walletId,
      'amount': amount.toDecimalString(),
      'fee': (fee?.minor ?? 0).toString(),
      'occurred_at_ms': '${occurredAt.toUtc().millisecondsSinceEpoch}',
      'category_id': categoryId ?? '',
      'note': CanonicalText(note ?? ''),
      // Clé présente seulement si choisie : les reçus antérieurs restent
      // valides.
      'envelope_id': ?envelopeId,
      'derogation_reason': ?_reasonText(derogationReason),
    };
    return _idempotent(ownerId, idempotencyKey, payload, () async {
      final original = await _repo.item(ownerId, transactionId);
      if (original == null ||
          original.isCancelled ||
          !const {
            TransactionKind.income,
            TransactionKind.expense,
            TransactionKind.expenseRefund,
          }.contains(original.kind)) {
        throw const OperationException(OperationErrorCode.notCorrectable);
      }
      await _checkNoActiveRefunds(ownerId, original);
      final kind = OperationKind.values.firstWhere(
        (k) => k.transactionKind == original.kind,
      );
      // Affectation du remplacement : celle choisie, sinon celle de
      // l'original (lue avant la contre-passation).
      final rule = kind == OperationKind.expenseRefund
          ? LikeTransaction(original.refundOf!)
          : envelopeId != null
          ? ToEnvelope(envelopeId)
          : await _budget.ruleOf(ownerId, transactionId) ?? _defaultRule(kind);
      final reversal = await _ledger.reverse(
        ReverseTransactionCommand(
          ownerId: ownerId,
          idempotencyKey: 'op:$idempotencyKey:rev',
          transactionId: transactionId,
          occurredAt: _clock(),
        ),
      );
      await _budget.recordReversal(
        ownerId: ownerId,
        reversalTransactionId: reversal.transactionId,
        originalTransactionId: transactionId,
      );
      if (kind == OperationKind.expenseRefund) {
        // Plafond recalculé après l'annulation de l'original (même transaction).
        final totals = await _repo.refundTotals(original.refundOf!);
        if (totals.refunded + amount.minor > totals.refundable) {
          throw const OperationException(
            OperationErrorCode.refundExceedsRemaining,
          );
        }
      }
      final category = kind == OperationKind.expenseRefund
          ? original.categoryId
          : categoryId;
      return _postOrdinary(
        ownerId: ownerId,
        ledgerKey: 'op:$idempotencyKey:new',
        kind: kind,
        wallet: await _activeWallet(ownerId, walletId),
        amount: amount,
        occurredAt: occurredAt,
        categoryId: category,
        categoryKind: category == null ? null : _categoryKindFor(kind),
        note: note,
        fee: kind == OperationKind.expense ? fee : null,
        confirmNegative: confirmNegativeBalance,
        refundOf: original.refundOf,
        corrects: transactionId,
        derogationReason: derogationReason,
        checkCategory: kind != OperationKind.expenseRefund,
        budgetRule: rule,
      );
    });
  }

  /// Annulation (contre-passation seule) ; l'original reste visible.
  Future<String> cancel({
    required String ownerId,
    required String idempotencyKey,
    required String transactionId,
  }) => _idempotent(
    ownerId,
    idempotencyKey,
    {
      'command': 'cancel_operation',
      'version': '1',
      'owner_id': ownerId,
      'transaction_id': transactionId,
    },
    () async {
      final original = await _repo.item(ownerId, transactionId);
      if (original == null ||
          original.isCancelled ||
          !const {
            TransactionKind.income,
            TransactionKind.expense,
            TransactionKind.expenseRefund,
            TransactionKind.transfer,
            TransactionKind.fee,
            TransactionKind.feeRefund,
          }.contains(original.kind)) {
        throw const OperationException(OperationErrorCode.notCancellable);
      }
      await _checkNoActiveRefunds(ownerId, original);
      final r = await _ledger.reverse(
        ReverseTransactionCommand(
          ownerId: ownerId,
          idempotencyKey: 'op:$idempotencyKey',
          transactionId: transactionId,
          occurredAt: _clock(),
        ),
      );
      await _budget.recordReversal(
        ownerId: ownerId,
        reversalTransactionId: r.transactionId,
        originalTransactionId: transactionId,
      );
      return r.transactionId;
    },
  );

  // --- Métadonnées (ADR-079, précision du 6 décembre 2026) ------------------

  /// Modifie la catégorie et la note d'une opération active, **sans**
  /// contre-passation : ce ne sont pas des faits comptables. Chaque
  /// changement est tracé (ancienne valeur, nouvelle valeur, date). Un
  /// montant, une date ou un portefeuille se corrigent par [correct].
  ///
  /// Un remboursement suit toujours la catégorie de sa dépense : changer la
  /// catégorie d'une dépense met à jour celle de ses remboursements actifs,
  /// dans la même transaction.
  Future<void> updateMetadata({
    required String ownerId,
    required String idempotencyKey,
    required String transactionId,
    required String? categoryId,
    required String? note,
  }) async {
    _checkNote(note);
    await _idempotent(
      ownerId,
      idempotencyKey,
      {
        'command': 'update_operation_metadata',
        'version': '1',
        'owner_id': ownerId,
        'transaction_id': transactionId,
        'category_id': categoryId ?? '',
        'note': CanonicalText(note ?? ''),
      },
      () async {
        final item = await _repo.item(ownerId, transactionId);
        if (item == null ||
            item.isCancelled ||
            !const {
              TransactionKind.income,
              TransactionKind.expense,
              TransactionKind.expenseRefund,
            }.contains(item.kind)) {
          throw const OperationException(OperationErrorCode.notEditable);
        }
        final kind = OperationKind.values.firstWhere(
          (k) => k.transactionKind == item.kind,
        );
        if (kind == OperationKind.expenseRefund &&
            categoryId != item.categoryId) {
          throw const OperationException(
            OperationErrorCode.refundCategoryFollowsExpense,
          );
        }
        if (categoryId != null && categoryId != item.categoryId) {
          final c = await _category(ownerId, categoryId);
          if (c.kind != _categoryKindFor(kind)) {
            throw const OperationException(
              OperationErrorCode.categoryKindMismatch,
            );
          }
          if (c.archived) {
            throw const OperationException(OperationErrorCode.categoryArchived);
          }
        }
        final categoryKind = categoryId == null ? null : _categoryKindFor(kind);
        await _repo.updateMetadata(
          transactionId: transactionId,
          categoryId: categoryId,
          categoryKind: categoryKind,
          note: note,
          noteSearch: note == null ? null : searchKey(note),
        );
        if (kind == OperationKind.expense && categoryId != item.categoryId) {
          for (final r in await _repo.refundsOf(ownerId, transactionId)) {
            if (r.isCancelled) continue;
            await _repo.updateMetadata(
              transactionId: r.transactionId,
              categoryId: categoryId,
              categoryKind: categoryKind,
              note: r.note,
              noteSearch: r.note == null ? null : searchKey(r.note!),
            );
          }
        }
        return transactionId;
      },
    );
  }

  Future<List<MetadataChange>> metadataChanges(String transactionId) =>
      _repo.metadataChanges(transactionId);

  // --- Consultation (US-037, US-038) ------------------------------------------

  Future<HistoryPage> history(
    String ownerId, {
    HistoryFilter filter = const HistoryFilter(),
    HistoryCursor? after,
    int limit = 50,
  }) => _repo.history(ownerId, filter, after, limit);

  Future<OperationDetail> detail(String ownerId, String transactionId) async {
    final item = await _repo.item(ownerId, transactionId);
    if (item == null) {
      throw const OperationException(OperationErrorCode.operationNotFound);
    }
    final fees = _feeOrigins.contains(item.kind)
        ? await _repo.feeRefundTotals(transactionId)
        : (refundable: 0, refunded: 0);
    final hasFees = fees.refundable > 0;
    final feeRefunds = hasFees
        ? await _repo.feeRefundsOf(ownerId, transactionId)
        : const <HistoryItem>[];
    final feesMoney = hasFees ? Money(fees.refundable, currency) : null;
    final feesRefunded = hasFees ? Money(fees.refunded, currency) : null;
    if (item.kind != TransactionKind.expense) {
      return OperationDetail(
        item,
        const [],
        null,
        null,
        fees: feesMoney,
        feesRefunded: feesRefunded,
        feeRefunds: feeRefunds,
      );
    }
    final totals = await _repo.refundTotals(transactionId);
    return OperationDetail(
      item,
      await _repo.refundsOf(ownerId, transactionId),
      Money(totals.refundable, currency),
      Money(totals.refunded, currency),
      fees: feesMoney,
      feesRefunded: feesRefunded,
      feeRefunds: feeRefunds,
    );
  }

  // --- Outils internes ----------------------------------------------------------

  Future<String> _recordOrdinary({
    required String ownerId,
    required String key,
    required OperationKind kind,
    required String walletId,
    required Money amount,
    required DateTime occurredAt,
    String? categoryId,
    String? note,
    Money? fee,
    bool confirmNegative = false,
    String? envelopeId,
    String? derogationReason,
  }) async {
    _checkAmount(amount);
    _checkNote(note);
    if (fee != null && (fee.isNegative || fee.currency != currency)) {
      throw const OperationException(OperationErrorCode.invalidAmount);
    }
    final payload = <String, Object>{
      'command': 'record_${kind.transactionKind.code.toLowerCase()}',
      'version': '1',
      'owner_id': ownerId,
      'wallet_id': walletId,
      'amount': amount.toDecimalString(),
      'fee': (fee?.minor ?? 0).toString(),
      'occurred_at_ms': '${occurredAt.toUtc().millisecondsSinceEpoch}',
      'category_id': categoryId ?? '',
      'note': CanonicalText(note ?? ''),
      'envelope_id': ?envelopeId,
      'derogation_reason': ?_reasonText(derogationReason),
    };
    return _idempotent(ownerId, key, payload, () async {
      return _postOrdinary(
        ownerId: ownerId,
        ledgerKey: 'op:$key',
        kind: kind,
        wallet: await _activeWallet(ownerId, walletId),
        amount: amount,
        occurredAt: occurredAt,
        categoryId: categoryId,
        categoryKind: categoryId == null ? null : _categoryKindFor(kind),
        note: note,
        fee: fee,
        confirmNegative: confirmNegative,
        budgetRule: envelopeId != null
            ? ToEnvelope(envelopeId)
            : _defaultRule(kind),
        derogationReason: derogationReason,
      );
    });
  }

  /// Justification de dérogation dans la charge canonique, seulement si
  /// elle est fournie (les reçus antérieurs restent valides).
  static CanonicalText? _reasonText(String? reason) =>
      reason == null ? null : CanonicalText(reason);

  /// Affectation par défaut : revenu libre réparti selon la politique
  /// (RM-003, RM-011) ; dépense sur Personal Usage (H-2).
  static BudgetRule _defaultRule(OperationKind kind) => switch (kind) {
    OperationKind.income => const ByPolicy(),
    _ => const ToEnvelope(),
  };

  /// Écriture et métadonnées d'une opération ordinaire.
  Future<String> _postOrdinary({
    required String ownerId,
    required String ledgerKey,
    required OperationKind kind,
    required Wallet wallet,
    required Money amount,
    required DateTime occurredAt,
    String? categoryId,
    CategoryKind? categoryKind,
    String? note,
    Money? fee,
    bool confirmNegative = false,
    String? refundOf,
    String? corrects,
    bool checkCategory = true,
    required BudgetRule budgetRule,
    String? derogationReason,
  }) async {
    if (categoryId != null && checkCategory) {
      final c = await _category(ownerId, categoryId);
      if (c.kind != categoryKind) {
        throw const OperationException(OperationErrorCode.categoryKindMismatch);
      }
      if (c.archived) {
        throw const OperationException(OperationErrorCode.categoryArchived);
      }
    }
    final generic = await _ledger.ensureGenericAccounts(ownerId, currency);
    final feeMinor = fee?.minor ?? 0;
    final List<PostingLine> lines;
    switch (kind) {
      case OperationKind.income:
        lines = [
          _line(wallet.accountId, PostingSide.debit, amount.minor),
          _line(
            generic[AccountFunction.generalIncome]!.id,
            PostingSide.credit,
            amount.minor,
          ),
        ];
      case OperationKind.expense:
        final outflow = MoneyAggregate(
          BigInt.from(amount.minor + feeMinor),
          currency,
        );
        final balance = await _ledger.balanceOf(ownerId, wallet.accountId);
        if ((balance - outflow).isNegative && !confirmNegative) {
          throw const OperationException(
            OperationErrorCode.negativeBalanceConfirmationRequired,
          );
        }
        lines = [
          _line(
            generic[AccountFunction.generalExpense]!.id,
            PostingSide.debit,
            amount.minor,
          ),
          if (feeMinor > 0)
            _line(
              generic[AccountFunction.fees]!.id,
              PostingSide.debit,
              feeMinor,
            ),
          _line(wallet.accountId, PostingSide.credit, amount.minor + feeMinor),
        ];
      case OperationKind.expenseRefund:
        lines = [
          _line(wallet.accountId, PostingSide.debit, amount.minor),
          _line(
            generic[AccountFunction.generalExpense]!.id,
            PostingSide.credit,
            amount.minor,
          ),
        ];
    }
    final posted = await _ledger.post(
      PostEntryCommand(
        ownerId: ownerId,
        idempotencyKey: ledgerKey,
        occurredAt: occurredAt,
        currency: currency,
        kind: kind.transactionKind,
        lines: lines,
      ),
    );
    await _repo.insertDetails(
      transactionId: posted.transactionId,
      ownerId: ownerId,
      categoryId: categoryId,
      categoryKind: categoryId == null ? null : categoryKind,
      note: note,
      noteSearch: note == null ? null : searchKey(note),
      refundOf: refundOf,
      corrects: corrects,
    );
    await _budget.recordTransaction(
      ownerId: ownerId,
      transactionId: posted.transactionId,
      rule: budgetRule,
      derogationReason: derogationReason,
    );
    return posted.transactionId;
  }

  static PostingLine _line(String account, PostingSide side, int minor) =>
      PostingLine(
        accountId: account,
        side: side,
        amount: Money(minor, currency),
      );

  static CategoryKind _categoryKindFor(OperationKind kind) =>
      kind == OperationKind.income ? CategoryKind.income : CategoryKind.expense;

  Future<void> _checkNoActiveRefunds(
    String ownerId,
    HistoryItem original,
  ) async {
    final id = original.transactionId;
    final refunds = [
      ...await _repo.refundsOf(ownerId, id),
      ...await _repo.feeRefundsOf(ownerId, id),
    ];
    if (refunds.any((r) => !r.isCancelled)) {
      throw const OperationException(OperationErrorCode.hasActiveRefunds);
    }
  }

  Future<Wallet> _activeWallet(String ownerId, String walletId) async {
    final w = await _wallets.wallet(ownerId, walletId);
    if (w.archived) {
      throw const AccountingException(AccountingErrorCode.accountArchived);
    }
    return w;
  }

  Future<Category> _category(String ownerId, String id) async {
    final c = await _repo.category(ownerId, id);
    if (c == null) {
      throw const OperationException(OperationErrorCode.categoryNotFound);
    }
    return c;
  }

  void _checkAmount(Money amount) {
    if (!amount.isPositive || amount.currency != currency) {
      throw const OperationException(OperationErrorCode.invalidAmount);
    }
  }

  static void _checkLabel(String label) {
    if (label.trim().isEmpty ||
        label.runes.length > maxLabelChars ||
        label.contains('\n') ||
        !_validText(label)) {
      throw const OperationException(OperationErrorCode.invalidLabel);
    }
  }

  static void _checkNote(String? note) {
    if (note == null) return;
    if (note.runes.length > maxNoteChars || !_validText(note)) {
      throw const OperationException(OperationErrorCode.invalidNote);
    }
  }

  /// Unicode valide : aucun substitut isolé ni caractère de contrôle (hors
  /// retour à la ligne dans une note).
  static bool _validText(String s) {
    final u = s.codeUnits;
    for (var i = 0; i < u.length; i++) {
      final c = u[i];
      if (c >= 0xD800 && c <= 0xDBFF) {
        if (i + 1 >= u.length || u[i + 1] < 0xDC00 || u[i + 1] > 0xDFFF) {
          return false;
        }
        i++;
      } else if ((c >= 0xDC00 && c <= 0xDFFF) ||
          c == 0x7F ||
          (c < 0x20 && c != 0x0A)) {
        return false;
      }
    }
    return true;
  }

  /// Reçu de commande atomique avec l'effet (ADR-075) : rejeu sans effet,
  /// conflit si la clé porte un autre contenu ou une écriture du registre.
  Future<String> _idempotent(
    String ownerId,
    String key,
    Map<String, Object> payload,
    Future<String> Function() action,
  ) {
    if (!idempotencyKeyPattern.hasMatch(key)) {
      throw const AccountingException(
        AccountingErrorCode.invalidIdempotencyKey,
      );
    }
    final hash = payloadHash(payload);
    final command = payload['command']! as String;
    return _uow.run(() async {
      final existing = await _repo.receipt(ownerId, key);
      if (existing != null) {
        if (existing.hash == hash && existing.command == command) {
          return existing.resultId;
        }
        throw const OperationException(OperationErrorCode.idempotencyConflict);
      }
      if (await _ledger.findByIdempotencyKey(ownerId, key) != null) {
        throw const OperationException(OperationErrorCode.idempotencyConflict);
      }
      final result = await action();
      final claimed = await _repo.claimReceipt(
        ownerId: ownerId,
        key: key,
        command: command,
        hash: hash,
        resultId: result,
        at: _clock(),
      );
      if (!claimed) {
        throw const OperationException(OperationErrorCode.idempotencyConflict);
      }
      return result;
    });
  }
}
