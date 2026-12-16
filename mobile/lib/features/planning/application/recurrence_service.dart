import 'package:financial_assistant/core/commands/idempotent_command.dart';
import 'package:financial_assistant/core/commands/receipt_store.dart';
import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/core/time/civil_time_zone.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_error.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_ledger.dart';
import 'package:financial_assistant/features/accounting/domain/canonical_payload.dart';
import 'package:financial_assistant/features/accounting/domain/commands.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/budget/domain/income.dart';
import 'package:financial_assistant/features/planning/application/recurrence_repository.dart';
import 'package:financial_assistant/features/planning/domain/recurrence.dart';
import 'package:financial_assistant/features/transactions/domain/category.dart';
import 'package:financial_assistant/features/transactions/domain/operation_recorder.dart';
import 'package:financial_assistant/features/wallets/domain/text_rules.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';
import 'package:financial_assistant/features/wallets/domain/wallet_lookup.dart';

typedef RecurrenceChoices = ({
  List<Wallet> wallets,
  List<Envelope> envelopes,
  List<Category> categories,
  List<IncomeSource> sources,
});

/// Récurrences (US-078, ADR-094). Aucune lecture ne crée d'opération ; seule
/// [confirm] le fait, sur demande explicite (AC-078-01).
final class RecurrenceService {
  RecurrenceService({
    required RecurrenceRepository repository,
    required this._receipts,
    required this._ledger,
    required this._budget,
    required this._wallets,
    required this._operations,
    required this._incomeSources,
    required UnitOfWork unitOfWork,
    DateTime Function()? clock,
  }) : _repo = repository,
       _uow = unitOfWork,
       _clock = clock ?? (() => DateTime.now().toUtc());

  final RecurrenceRepository _repo;
  final ReceiptStore _receipts;
  final AccountingLedger _ledger;
  final BudgetRegister _budget;
  final WalletLookup _wallets;
  final OperationRecorder _operations;
  final IncomeSourceRegister _incomeSources;
  final UnitOfWork _uow;
  final DateTime Function() _clock;

  /// Une échéance se prépare au plus deux ans à l'avance.
  static const maxYearsAhead = 2;

  /// Opérations proposées pour relier une échéance.
  static const maxEligible = 30;

  CivilDay today() =>
      CivilDay.parse(CivilTimeZone.africaDouala.dateOf(_clock()));

  static Never _refuse(RecurrenceErrorCode code) =>
      throw RecurrenceException(code);

  Future<List<Recurrence>> recurrences(String ownerId) =>
      _repo.recurrences(ownerId);

  Future<RecurrenceBook> _book(String ownerId) async => RecurrenceBook(
    await _repo.recurrences(ownerId),
    await _repo.marks(ownerId),
  );

  Future<List<Occurrence>> occurrences(
    String ownerId, {
    required CivilDay to,
  }) async => (await _book(ownerId)).occurrences(today(), to: to);

  Future<RecurrenceChoices> choices(String ownerId) async {
    await _operations.ensureDefaultCategories(ownerId);
    return (
      wallets: await _wallets.activeWallets(ownerId),
      envelopes: [
        for (final e in await _budget.envelopes(ownerId))
          if (!e.archived) e,
      ],
      categories: [
        for (final c in await _operations.categories(ownerId))
          if (!c.archived) c,
      ],
      sources: [
        for (final s in await _incomeSources.sources(ownerId))
          if (!s.archived) s,
      ],
    );
  }

  Future<String> create({
    required String ownerId,
    required String idempotencyKey,
    required RecurrenceKind kind,
    required String label,
    required Money amount,
    required RecurrenceRule rule,
    String? categoryId,
    String? envelopeId,
    String? walletId,
    String? sourceId,
  }) => _command(
    ownerId,
    idempotencyKey,
    {
      'command': 'create_recurrence',
      'version': '1',
      'owner_id': ownerId,
      'kind': kind.code,
      'label': CanonicalText(label),
      'amount': amount.toDecimalString(),
      'unit': rule.unit.code,
      'every': '${rule.every}',
      'first_on': '${rule.firstOn}',
      'ends_on': '${rule.endsOn ?? ''}',
      'category_id': categoryId ?? '',
      'envelope_id': envelopeId ?? '',
      'wallet_id': walletId ?? '',
      'source_id': sourceId ?? '',
    },
    () async {
      if (rule.every < 1 || rule.every > RecurrenceRule.maxEvery) {
        _refuse(RecurrenceErrorCode.invalidRule);
      }
      final now = today();
      if (rule.firstOn < now || rule.firstOn.year > now.year + maxYearsAhead) {
        _refuse(RecurrenceErrorCode.invalidFirstDate);
      }
      final draft = Recurrence(
        id: '',
        kind: kind,
        label: label,
        amountMinor: amount.minor,
        rule: rule,
        categoryId: categoryId,
        envelopeId: envelopeId,
        walletId: walletId,
        sourceId: sourceId,
      );
      await _check(ownerId, draft, amount, null);
      return _repo.insert(ownerId: ownerId, draft: draft, at: _clock());
    },
  );

  /// Modifie les échéances non traitées d'un modèle non arrêté.
  Future<void> update({
    required String ownerId,
    required String idempotencyKey,
    required String recurrenceId,
    required String label,
    required Money amount,
    CivilDay? endsOn,
    String? categoryId,
    String? envelopeId,
    String? walletId,
    String? sourceId,
  }) => _command(
    ownerId,
    idempotencyKey,
    {
      'command': 'update_recurrence',
      'version': '1',
      'owner_id': ownerId,
      'recurrence_id': recurrenceId,
      'label': CanonicalText(label),
      'amount': amount.toDecimalString(),
      'ends_on': '${endsOn ?? ''}',
      'category_id': categoryId ?? '',
      'envelope_id': envelopeId ?? '',
      'wallet_id': walletId ?? '',
      'source_id': sourceId ?? '',
    },
    () async {
      final old = await _active(ownerId, recurrenceId);
      if (endsOn != null && endsOn < today()) {
        _refuse(RecurrenceErrorCode.invalidEndDate);
      }
      final changed = Recurrence(
        id: old.id,
        kind: old.kind,
        label: label,
        amountMinor: amount.minor,
        rule: _withEnd(old.rule, endsOn),
        categoryId: categoryId,
        envelopeId: envelopeId,
        walletId: walletId,
        sourceId: sourceId,
      );
      await _check(ownerId, changed, amount, old);
      await _repo.update(changed, _clock());
      return recurrenceId;
    },
  );

  /// Plus d'échéance à partir d'aujourd'hui ; les retards restent.
  Future<void> stop({
    required String ownerId,
    required String idempotencyKey,
    required String recurrenceId,
  }) => _command(
    ownerId,
    idempotencyKey,
    {
      'command': 'stop_recurrence',
      'version': '1',
      'owner_id': ownerId,
      'recurrence_id': recurrenceId,
    },
    () async {
      final old = await _active(ownerId, recurrenceId);
      await _repo.update(
        Recurrence(
          id: old.id,
          kind: old.kind,
          label: old.label,
          amountMinor: old.amountMinor,
          rule: _withEnd(old.rule, today().addDays(-1)),
          categoryId: old.categoryId,
          envelopeId: old.envelopeId,
          walletId: old.walletId,
          sourceId: old.sourceId,
        ),
        _clock(),
      );
      return recurrenceId;
    },
  );

  /// Enregistre l'opération réelle d'une échéance et les relie, dans une
  /// même transaction. Montant, date et portefeuille sont ceux du réel.
  Future<String> confirm({
    required String ownerId,
    required String idempotencyKey,
    required String recurrenceId,
    required CivilDay dueOn,
    required String walletId,
    required Money amount,
    required DateTime occurredAt,
    Money? fee,
    String? note,
    bool confirmNegativeBalance = false,
    String? derogationReason,
  }) => _command(
    ownerId,
    idempotencyKey,
    {
      'command': 'confirm_occurrence',
      'version': '1',
      'owner_id': ownerId,
      'recurrence_id': recurrenceId,
      'due_on': '$dueOn',
      'wallet_id': walletId,
      'amount': amount.toDecimalString(),
      'fee': '${fee?.minor ?? 0}',
      'occurred_at_ms': '${occurredAt.toUtc().millisecondsSinceEpoch}',
      'note': CanonicalText(note ?? ''),
      'derogation_reason': CanonicalText(derogationReason ?? ''),
    },
    () async {
      final r = await _pending(ownerId, recurrenceId, dueOn);
      final key = 'rec:$idempotencyKey';
      final String transactionId;
      if (r.kind == RecurrenceKind.income) {
        if (fee != null && !fee.isZero) {
          _refuse(RecurrenceErrorCode.invalidAmount);
        }
        transactionId = await _operations.recordIncome(
          ownerId: ownerId,
          idempotencyKey: key,
          walletId: walletId,
          amount: amount,
          occurredAt: occurredAt,
          categoryId: r.categoryId,
          note: note,
          earmarkedEnvelopeId: r.envelopeId,
        );
        await _applySource(ownerId, '$key:src', r, transactionId);
      } else {
        transactionId = await _operations.recordExpense(
          ownerId: ownerId,
          idempotencyKey: key,
          walletId: walletId,
          amount: amount,
          occurredAt: occurredAt,
          categoryId: r.categoryId,
          note: note,
          fee: fee,
          confirmNegativeBalance: confirmNegativeBalance,
          envelopeId: r.envelopeId,
          derogationReason: derogationReason,
        );
      }
      await _repo.setMark(
        ownerId: ownerId,
        recurrenceId: recurrenceId,
        dueOn: dueOn,
        expectedMinor: r.amountMinor,
        at: _clock(),
        transactionId: transactionId,
      );
      return transactionId;
    },
  );

  /// Opérations déjà saisies qui peuvent réaliser une échéance.
  Future<List<LinkedOperation>> eligible(
    String ownerId,
    RecurrenceKind kind,
  ) async {
    final used = {
      for (final m in await _repo.marks(ownerId)) ?m.operation?.transactionId,
    };
    return (await _repo.operations(
      ownerId,
      kind,
    )).where((o) => !used.contains(o.transactionId)).take(maxEligible).toList();
  }

  /// Relie une échéance à une opération déjà saisie ; rien n'est créé.
  Future<void> link({
    required String ownerId,
    required String idempotencyKey,
    required String recurrenceId,
    required CivilDay dueOn,
    required String transactionId,
  }) => _command(
    ownerId,
    idempotencyKey,
    {
      'command': 'link_occurrence',
      'version': '1',
      'owner_id': ownerId,
      'recurrence_id': recurrenceId,
      'due_on': '$dueOn',
      'transaction_id': transactionId,
    },
    () async {
      final r = await _pending(ownerId, recurrenceId, dueOn);
      if (!(await eligible(
        ownerId,
        r.kind,
      )).any((o) => o.transactionId == transactionId)) {
        _refuse(RecurrenceErrorCode.operationNotEligible);
      }
      await _applySource(ownerId, 'rec:$idempotencyKey:src', r, transactionId);
      await _repo.setMark(
        ownerId: ownerId,
        recurrenceId: recurrenceId,
        dueOn: dueOn,
        expectedMinor: r.amountMinor,
        at: _clock(),
        transactionId: transactionId,
      );
      return recurrenceId;
    },
  );

  /// Échéance qui n'aura pas lieu.
  Future<void> skip({
    required String ownerId,
    required String idempotencyKey,
    required String recurrenceId,
    required CivilDay dueOn,
  }) => _command(
    ownerId,
    idempotencyKey,
    {
      'command': 'skip_occurrence',
      'version': '1',
      'owner_id': ownerId,
      'recurrence_id': recurrenceId,
      'due_on': '$dueOn',
    },
    () async {
      final r = await _pending(ownerId, recurrenceId, dueOn);
      await _repo.setMark(
        ownerId: ownerId,
        recurrenceId: recurrenceId,
        dueOn: dueOn,
        expectedMinor: r.amountMinor,
        at: _clock(),
        skipped: true,
      );
      return recurrenceId;
    },
  );

  /// Remet une échéance à traiter. L'opération reliée ne change pas.
  Future<void> reopen({
    required String ownerId,
    required String idempotencyKey,
    required String recurrenceId,
    required CivilDay dueOn,
  }) => _command(
    ownerId,
    idempotencyKey,
    {
      'command': 'reopen_occurrence',
      'version': '1',
      'owner_id': ownerId,
      'recurrence_id': recurrenceId,
      'due_on': '$dueOn',
    },
    () async {
      final r = await _recurrence(ownerId, recurrenceId);
      if (!(await _book(ownerId)).settled(recurrenceId, dueOn)) {
        _refuse(RecurrenceErrorCode.occurrenceClosed);
      }
      await _repo.setMark(
        ownerId: ownerId,
        recurrenceId: recurrenceId,
        dueOn: dueOn,
        expectedMinor: r.amountMinor,
        at: _clock(),
      );
      return recurrenceId;
    },
  );

  // --- Outils internes -----------------------------------------------------

  static RecurrenceRule _withEnd(RecurrenceRule r, CivilDay? end) =>
      RecurrenceRule(
        unit: r.unit,
        every: r.every,
        firstOn: r.firstOn,
        endsOn: end,
      );

  Future<Recurrence> _recurrence(String ownerId, String id) async =>
      (await _repo.recurrences(ownerId)).where((r) => r.id == id).firstOrNull ??
      _refuse(RecurrenceErrorCode.notFound);

  Future<Recurrence> _active(String ownerId, String id) async {
    final r = await _recurrence(ownerId, id);
    if (r.endedOn(today())) _refuse(RecurrenceErrorCode.ended);
    return r;
  }

  /// Modèle d'une échéance existante et encore à traiter.
  Future<Recurrence> _pending(String ownerId, String id, CivilDay day) async {
    final r = await _recurrence(ownerId, id);
    if (!r.rule.includes(day) || (await _book(ownerId)).settled(id, day)) {
      _refuse(RecurrenceErrorCode.occurrenceClosed);
    }
    return r;
  }

  /// Source du modèle, si elle est encore active.
  Future<void> _applySource(
    String ownerId,
    String key,
    Recurrence r,
    String transactionId,
  ) async {
    final id = r.sourceId;
    if (id == null ||
        !(await _incomeSources.sources(ownerId))
            .any((s) => s.id == id && !s.archived)) {
      return;
    }
    await _incomeSources.setIncomeSource(
      ownerId: ownerId,
      idempotencyKey: key,
      transactionId: transactionId,
      sourceId: id,
    );
  }

  /// Un choix nouveau doit être actif ; un ancien choix archivé depuis peut
  /// rester tel quel.
  Future<void> _check(
    String ownerId,
    Recurrence r,
    Money amount,
    Recurrence? old,
  ) async {
    checkLabel(r.label);
    if (!amount.isPositive || amount.currency != Currency.xaf) {
      _refuse(RecurrenceErrorCode.invalidAmount);
    }
    final end = r.rule.endsOn;
    if (end != null && end < r.rule.firstOn) {
      _refuse(RecurrenceErrorCode.invalidEndDate);
    }
    final c = await choices(ownerId);
    void known(String? id, String? before, Iterable<String> ids) {
      if (id != null && id != before && !ids.contains(id)) {
        _refuse(RecurrenceErrorCode.invalidChoice);
      }
    }

    known(r.walletId, old?.walletId, c.wallets.map((w) => w.id));
    known(r.envelopeId, old?.envelopeId, c.envelopes.map((e) => e.id));
    known(
      r.categoryId,
      old?.categoryId,
      c.categories.where((x) => x.kind.code == r.kind.code).map((x) => x.id),
    );
    known(
      r.sourceId,
      old?.sourceId,
      r.kind == RecurrenceKind.income
          ? c.sources.map((s) => s.id)
          : const <String>[],
    );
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
      conflict: const RecurrenceException(
        RecurrenceErrorCode.idempotencyConflict,
      ),
      action: action,
    );
  }
}
