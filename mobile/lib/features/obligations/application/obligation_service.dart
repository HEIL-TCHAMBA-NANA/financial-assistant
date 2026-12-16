import 'package:financial_assistant/core/commands/idempotent_command.dart';
import 'package:financial_assistant/core/commands/receipt_store.dart';
import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/core/time/civil_time_zone.dart';
import 'package:financial_assistant/features/accounting/domain/account.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_error.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_ledger.dart';
import 'package:financial_assistant/features/accounting/domain/canonical_payload.dart';
import 'package:financial_assistant/features/accounting/domain/commands.dart';
import 'package:financial_assistant/features/accounting/domain/transaction_kind.dart';
import 'package:financial_assistant/features/budget/domain/autonomy.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/obligations/application/obligation_repository.dart';
import 'package:financial_assistant/features/obligations/domain/obligation.dart';
import 'package:financial_assistant/features/transactions/domain/search_text.dart';
import 'package:financial_assistant/features/wallets/domain/text_rules.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';
import 'package:financial_assistant/features/wallets/domain/wallet_lookup.dart';

/// Dettes et créances (US-069 à US-074, ADR-093). Écriture comptable,
/// registre budgétaire et lien avec la dette dans une même transaction.
final class ObligationService implements ObligationTotalsLookup {
  ObligationService({
    required ObligationRepository repository,
    required this._receipts,
    required this._ledger,
    required this._budget,
    required this._wallets,
    required UnitOfWork unitOfWork,
    DateTime Function()? clock,
  }) : _repo = repository,
       _uow = unitOfWork,
       _clock = clock ?? (() => DateTime.now().toUtc());

  final ObligationRepository _repo;
  final ReceiptStore _receipts;
  final AccountingLedger _ledger;
  final BudgetRegister _budget;
  final WalletLookup _wallets;
  final UnitOfWork _uow;
  final DateTime Function() _clock;

  static const currency = Currency.xaf;
  static const _zone = CivilTimeZone.africaDouala;

  static CivilDay _dayOf(DateTime t) => CivilDay.parse(_zone.dateOf(t));

  // --- Lecture -----------------------------------------------------------------

  Future<ObligationReport> report(String ownerId) async => ObligationReport(
    items: await _repo.obligations(ownerId),
    today: _dayOf(_clock()),
  );

  @override
  Future<ObligationTotals> totals(String ownerId) async {
    final r = await report(ownerId);
    return (
      debts: r.total(ObligationKind.debt),
      receivables: r.total(ObligationKind.receivable),
      lateReceivables: r
          .open(ObligationKind.receivable)
          .where((o) => o.dueState(r.today) == DueState.late)
          .fold(BigInt.zero, (t, o) => t + BigInt.from(o.remaining.minor)),
    );
  }

  Future<List<Counterparty>> counterparties(String ownerId) =>
      _repo.counterparties(ownerId);

  Future<List<Wallet>> activeWallets(String ownerId) =>
      _wallets.activeWallets(ownerId);

  Future<List<Envelope>> activeEnvelopes(String ownerId) async {
    await _budget.ensureDefaults(ownerId);
    return [
      for (final e in await _budget.envelopes(ownerId))
        if (!e.archived) e,
    ];
  }

  // --- Commandes ---------------------------------------------------------------

  /// Emprunt reçu ou prêt accordé. [walletId] nul : dette ou créance
  /// antérieure à l'application, sans mouvement d'argent.
  ///
  /// [envelopeId] nul : « Non affecté » pour un emprunt (DM-06), Help pour
  /// un prêt (DM-07). [fee] : frais d'envoi d'un prêt.
  Future<String> create({
    required String ownerId,
    required String idempotencyKey,
    required ObligationKind kind,
    required String counterparty,
    required Money amount,
    required DateTime occurredAt,
    String? walletId,
    String? envelopeId,
    Money? fee,
    CivilDay? dueOn,
    String? note,
    bool confirmNegativeBalance = false,
    String? derogationReason,
  }) async {
    final name = counterparty.trim();
    checkLabel(name);
    checkNote(note);
    _checkAmount(amount);
    final charges = _charges(fee);
    final lending = kind == ObligationKind.receivable;
    if (charges > 0 && (!lending || walletId == null)) {
      throw const ObligationException(ObligationErrorCode.invalidAmount);
    }
    // Une dette déjà existante peut être déjà en retard.
    if (dueOn != null && walletId != null && dueOn < _dayOf(occurredAt)) {
      throw const ObligationException(ObligationErrorCode.invalidDueDate);
    }
    return _command(
      ownerId,
      idempotencyKey,
      {
        'command': 'create_obligation',
        'version': '1',
        'owner_id': ownerId,
        'kind': kind.code,
        'counterparty': CanonicalText(name),
        'amount': amount.toDecimalString(),
        'fee': '$charges',
        'occurred_at_ms': '${occurredAt.toUtc().millisecondsSinceEpoch}',
        'wallet_id': walletId ?? '',
        'envelope_id': envelopeId ?? '',
        'due_on': dueOn?.toString() ?? '',
        'note': CanonicalText(note ?? ''),
        'derogation_reason': CanonicalText(derogationReason ?? ''),
      },
      () async {
        final wallet = await _activeWallet(ownerId, walletId);
        final account = await _ledger.openAccount(
          ownerId: ownerId,
          function: kind.function,
          currency: currency,
        );
        final id = await _repo.insertObligation(
          ownerId: ownerId,
          kind: kind,
          counterpartyId: await _counterparty(ownerId, name),
          accountId: account.id,
          note: note,
          dueOn: dueOn,
          at: _clock(),
        );
        final BudgetRule rule;
        if (envelopeId != null) {
          rule = ToEnvelope(envelopeId);
        } else if (lending) {
          rule = ToEnvelope(await _helpEnvelope(ownerId));
        } else {
          rule = const Unassigned();
        }
        await _post(
          ownerId: ownerId,
          key: idempotencyKey,
          obligationId: id,
          accountId: account.id,
          role: ObligationRole.origin,
          kind: wallet == null
              ? TransactionKind.obligationOpening
              : lending
              ? TransactionKind.lending
              : TransactionKind.borrowing,
          // Une créance naît au débit, une dette au crédit.
          accountSide: lending ? PostingSide.debit : PostingSide.credit,
          counterpart: wallet?.accountId,
          generic: AccountFunction.openingEquity,
          principal: amount,
          charges: charges,
          occurredAt: occurredAt,
          confirmNegativeBalance: confirmNegativeBalance,
          rule: rule,
          derogationReason: derogationReason,
        );
        return id;
      },
    );
  }

  /// Remboursement partiel ou total (US-072, US-073) : de ma dette, ou
  /// reçu pour un prêt. [amount] : principal, jamais plus que le restant dû.
  /// [charges] : intérêts et frais payés en plus, pour une dette.
  Future<String> pay({
    required String ownerId,
    required String idempotencyKey,
    required String obligationId,
    required String walletId,
    required Money amount,
    required DateTime occurredAt,
    Money? charges,
    String? envelopeId,
    bool confirmNegativeBalance = false,
    String? derogationReason,
  }) async {
    _checkAmount(amount);
    final extra = _charges(charges);
    return _command(
      ownerId,
      idempotencyKey,
      {
        'command': 'pay_obligation',
        'version': '1',
        'owner_id': ownerId,
        'obligation_id': obligationId,
        'wallet_id': walletId,
        'amount': amount.toDecimalString(),
        'charges': '$extra',
        'occurred_at_ms': '${occurredAt.toUtc().millisecondsSinceEpoch}',
        'envelope_id': envelopeId ?? '',
        'derogation_reason': CanonicalText(derogationReason ?? ''),
      },
      () async {
        final o = await _open(ownerId, obligationId);
        final debt = o.kind == ObligationKind.debt;
        // Un remboursement reçu retourne toujours à l'enveloppe du prêt.
        if (!debt && (extra > 0 || envelopeId != null)) {
          throw const ObligationException(ObligationErrorCode.invalidAmount);
        }
        if (amount.minor > o.remaining.minor) {
          throw const ObligationException(ObligationErrorCode.exceedsRemaining);
        }
        _checkNotBeforeOrigin(o, occurredAt);
        final wallet = await _activeWallet(ownerId, walletId);
        return _post(
          ownerId: ownerId,
          key: idempotencyKey,
          obligationId: o.id,
          accountId: o.accountId,
          role: ObligationRole.payment,
          kind: debt
              ? TransactionKind.debtRepayment
              : TransactionKind.loanCollection,
          accountSide: debt ? PostingSide.debit : PostingSide.credit,
          counterpart: wallet!.accountId,
          principal: amount,
          charges: extra,
          occurredAt: occurredAt,
          confirmNegativeBalance: confirmNegativeBalance,
          rule: debt
              ? ToEnvelope(envelopeId)
              : LikeTransaction(o.origin.transactionId),
          derogationReason: derogationReason,
        );
      },
    );
  }

  /// Créance irrécouvrable (DM-07) : tout le restant dû, uniquement sur
  /// décision explicite. Aucun effet sur les portefeuilles ni enveloppes.
  Future<String> writeOff({
    required String ownerId,
    required String idempotencyKey,
    required String obligationId,
    required DateTime occurredAt,
  }) => _command(
    ownerId,
    idempotencyKey,
    {
      'command': 'write_off_receivable',
      'version': '1',
      'owner_id': ownerId,
      'obligation_id': obligationId,
      'occurred_at_ms': '${occurredAt.toUtc().millisecondsSinceEpoch}',
    },
    () async {
      final o = await _open(ownerId, obligationId);
      if (o.kind != ObligationKind.receivable) {
        throw const ObligationException(ObligationErrorCode.notReceivable);
      }
      _checkNotBeforeOrigin(o, occurredAt);
      return _post(
        ownerId: ownerId,
        key: idempotencyKey,
        obligationId: o.id,
        accountId: o.accountId,
        role: ObligationRole.writeOff,
        kind: TransactionKind.receivableWriteOff,
        accountSide: PostingSide.credit,
        generic: AccountFunction.generalExpense,
        principal: o.remaining,
        charges: 0,
        occurredAt: occurredAt,
        confirmNegativeBalance: false,
        rule: const Unassigned(),
      );
    },
  );

  /// Annule une opération par contre-passation. L'opération d'origine ne
  /// s'annule que sans remboursement ni perte actifs.
  Future<String> cancelOperation({
    required String ownerId,
    required String idempotencyKey,
    required String obligationId,
    required String transactionId,
  }) => _command(
    ownerId,
    idempotencyKey,
    {
      'command': 'cancel_obligation_operation',
      'version': '1',
      'owner_id': ownerId,
      'obligation_id': obligationId,
      'transaction_id': transactionId,
    },
    () async {
      final o = await _obligation(ownerId, obligationId);
      final op = o.operations
          .where((x) => x.transactionId == transactionId && !x.cancelled)
          .firstOrNull;
      if (op == null) {
        throw const ObligationException(ObligationErrorCode.operationNotActive);
      }
      if (op.role == ObligationRole.origin && o.hasActiveFollowUp) {
        throw const ObligationException(ObligationErrorCode.hasPayments);
      }
      final r = await _ledger.reverse(
        ReverseTransactionCommand(
          ownerId: ownerId,
          idempotencyKey: 'obl:$idempotencyKey',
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

  /// Échéance (US-071) ; nulle : retirée.
  Future<void> setDueOn({
    required String ownerId,
    required String idempotencyKey,
    required String obligationId,
    required CivilDay? dueOn,
  }) => _command(
    ownerId,
    idempotencyKey,
    {
      'command': 'set_obligation_due_date',
      'version': '1',
      'owner_id': ownerId,
      'obligation_id': obligationId,
      'due_on': dueOn?.toString() ?? '',
    },
    () async {
      final o = await _open(ownerId, obligationId);
      if (dueOn != null &&
          o.origin.kind != TransactionKind.obligationOpening &&
          dueOn < o.origin.date) {
        throw const ObligationException(ObligationErrorCode.invalidDueDate);
      }
      await _repo.setDueOn(o.id, dueOn);
      return o.id;
    },
  );

  /// Renomme la contrepartie, dans toutes ses dettes et créances.
  Future<void> renameCounterparty({
    required String ownerId,
    required String idempotencyKey,
    required String counterpartyId,
    required String label,
  }) async {
    final name = label.trim();
    checkLabel(name);
    await _command(
      ownerId,
      idempotencyKey,
      {
        'command': 'rename_counterparty',
        'version': '1',
        'owner_id': ownerId,
        'counterparty_id': counterpartyId,
        'label': CanonicalText(name),
      },
      () async {
        if (!(await _repo.counterparties(ownerId))
            .any((c) => c.id == counterpartyId)) {
          throw const ObligationException(ObligationErrorCode.notFound);
        }
        final key = searchKey(name);
        final same = await _repo.counterpartyByKey(ownerId, key);
        if (same != null && same.id != counterpartyId) {
          throw const ObligationException(
            ObligationErrorCode.duplicateCounterparty,
          );
        }
        await _repo.renameCounterparty(
          id: counterpartyId,
          label: name,
          labelSearch: key,
          at: _clock(),
        );
        return counterpartyId;
      },
    );
  }

  // --- Outils internes ---------------------------------------------------------

  /// Écriture : [accountSide] du compte de la dette ou créance, en face
  /// d'un portefeuille ([counterpart]) ou d'un compte générique. Les
  /// [charges] s'ajoutent à ce qui sort du portefeuille.
  Future<String> _post({
    required String ownerId,
    required String key,
    required String obligationId,
    required String accountId,
    required ObligationRole role,
    required TransactionKind kind,
    required PostingSide accountSide,
    required Money principal,
    required int charges,
    required DateTime occurredAt,
    required bool confirmNegativeBalance,
    required BudgetRule rule,
    String? counterpart,
    AccountFunction? generic,
    String? derogationReason,
  }) async {
    final accounts = await _ledger.ensureGenericAccounts(ownerId, currency);
    final total = Money(principal.minor + charges, currency);
    if (counterpart != null &&
        accountSide == PostingSide.debit &&
        !confirmNegativeBalance) {
      final balance = await _ledger.balanceOf(ownerId, counterpart);
      if (balance.add(-total).isNegative) {
        throw const ObligationException(
          ObligationErrorCode.negativeBalanceConfirmationRequired,
        );
      }
    }
    final posted = await _ledger.post(
      PostEntryCommand(
        ownerId: ownerId,
        idempotencyKey: 'obl:$key',
        occurredAt: occurredAt,
        currency: currency,
        kind: kind,
        lines: [
          PostingLine(
            accountId: accountId,
            side: accountSide,
            amount: principal,
          ),
          if (charges > 0)
            PostingLine(
              accountId: accounts[AccountFunction.fees]!.id,
              side: PostingSide.debit,
              amount: Money(charges, currency),
            ),
          PostingLine(
            accountId: counterpart ?? accounts[generic]!.id,
            side: accountSide.opposite,
            amount: total,
          ),
        ],
      ),
    );
    await _repo.insertOperation(
      ownerId: ownerId,
      obligationId: obligationId,
      transactionId: posted.transactionId,
      role: role,
    );
    await _budget.recordTransaction(
      ownerId: ownerId,
      transactionId: posted.transactionId,
      rule: rule,
      derogationReason: derogationReason,
    );
    return posted.transactionId;
  }

  Future<String> _counterparty(String ownerId, String name) async {
    final key = searchKey(name);
    return (await _repo.counterpartyByKey(ownerId, key))?.id ??
        await _repo.insertCounterparty(
          ownerId: ownerId,
          label: name,
          labelSearch: key,
          at: _clock(),
        );
  }

  Future<String> _helpEnvelope(String ownerId) async =>
      (await activeEnvelopes(ownerId))
          .firstWhere((e) => e.code == EnvelopeCode.help)
          .id;

  Future<Wallet?> _activeWallet(String ownerId, String? id) async {
    if (id == null) return null;
    final w = await _wallets.wallet(ownerId, id);
    if (w.archived) {
      throw const AccountingException(AccountingErrorCode.accountArchived);
    }
    return w;
  }

  Future<Obligation> _obligation(String ownerId, String id) async =>
      (await _repo.obligations(ownerId, id: id)).firstOrNull ??
      (throw const ObligationException(ObligationErrorCode.notFound));

  Future<Obligation> _open(String ownerId, String id) async {
    final o = await _obligation(ownerId, id);
    if (!o.isOpen) throw const ObligationException(ObligationErrorCode.closed);
    return o;
  }

  static void _checkNotBeforeOrigin(Obligation o, DateTime at) {
    // Dette déjà existante : sa date est celle de la saisie, pas du prêt.
    if (o.origin.kind != TransactionKind.obligationOpening &&
        _dayOf(at) < o.origin.date) {
      throw const ObligationException(ObligationErrorCode.beforeOrigin);
    }
  }

  static void _checkAmount(Money m) {
    if (!m.isPositive || m.currency != currency) {
      throw const ObligationException(ObligationErrorCode.invalidAmount);
    }
  }

  static int _charges(Money? m) {
    if (m == null) return 0;
    if (m.isNegative || m.currency != currency) {
      throw const ObligationException(ObligationErrorCode.invalidAmount);
    }
    return m.minor;
  }

  Future<String> _command(
    String ownerId,
    String key,
    Map<String, Object> payload,
    Future<String> Function() action,
  ) async {
    if (!idempotencyKeyPattern.hasMatch(key)) {
      throw const AccountingException(
        AccountingErrorCode.invalidIdempotencyKey,
      );
    }
    return runWithReceipt(
      receipts: _receipts,
      unitOfWork: _uow,
      clock: _clock,
      ownerId: ownerId,
      key: key,
      command: payload['command']! as String,
      hash: payloadHash(payload),
      keyTaken: () async =>
          await _ledger.findByIdempotencyKey(ownerId, key) != null,
      conflict: const ObligationException(
        ObligationErrorCode.idempotencyConflict,
      ),
      action: action,
    );
  }
}
