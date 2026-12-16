import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_ledger.dart';
import 'package:financial_assistant/features/accounting/domain/canonical_payload.dart';
import 'package:financial_assistant/features/budget/application/budget_command.dart';
import 'package:financial_assistant/features/budget/application/budget_repository.dart';
import 'package:financial_assistant/features/budget/application/cycle_repository.dart';
import 'package:financial_assistant/features/budget/application/cycle_service.dart';
import 'package:financial_assistant/features/budget/application/income_repository.dart';
import 'package:financial_assistant/features/budget/application/plan_service.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/cycle_ledger.dart';
import 'package:financial_assistant/features/budget/domain/income.dart';
import 'package:financial_assistant/features/budget/domain/income_outlook.dart';
import 'package:financial_assistant/features/transactions/domain/search_text.dart';

/// Sources de revenus, revenus attendus et estimation de fin de cycle
/// (V0.3 lot 2, ADR-091).
///
/// Rien ici n'écrit dans le registre comptable ou budgétaire : un revenu
/// attendu ne change ni la trésorerie ni le disponible (AC-077-01).
final class IncomeService implements IncomeSourceRegister, IncomeOutlookSource {
  IncomeService({
    required this._incomes,
    required this._plans,
    required this._cycles,
    required this._budget,
    required this._ledger,
    required UnitOfWork unitOfWork,
    this._recurring,
    DateTime Function()? clock,
  }) : _uow = unitOfWork,
       _clock = clock ?? (() => DateTime.now().toUtc());

  final IncomeRepository _incomes;
  final PlanService _plans;
  final CycleRepository _cycles;
  final BudgetRepository _budget;
  final AccountingLedger _ledger;
  final RecurringIncomeLookup? _recurring;
  final UnitOfWork _uow;
  final DateTime Function() _clock;

  /// Une attente se prévoit au plus deux ans à l'avance.
  static const maxYearsAhead = 2;

  CivilDay _today() => CivilDay.parse(CycleService.zone.dateOf(_clock()));

  static Never _refuse(BudgetErrorCode code) => throw BudgetException(code);

  Future<String> _run(
    String ownerId,
    String key,
    String command,
    Map<String, Object> payload,
    Future<String> Function() action,
  ) => runBudgetCommand(
    receipts: _budget,
    ledger: _ledger,
    unitOfWork: _uow,
    clock: _clock,
    ownerId: ownerId,
    key: key,
    payload: {
      'command': command,
      'version': '1',
      'owner_id': ownerId,
      ...payload,
    },
    action: action,
  );

  Future<IncomeReport> report(String ownerId) async {
    final today = _today();
    final plan = await _plans.report(ownerId);
    final cycle = plan.cycle;
    final sources = await _incomes.sources(ownerId);
    final book = IncomeBook(await _incomes.realIncomes(ownerId));
    final byId = {for (final s in sources) s.id: s};

    final views = <ExpectedView>[
      for (final e in await _incomes.expected(ownerId))
        if (!e.cancelled) _view(e, byId[e.sourceId], book, today),
    ];

    // Même rattachement que le bilan de cycle (opérations tardives, D-3) :
    // une annulation compte à sa propre date d'enregistrement.
    final settings = await _cycles.settings(ownerId);
    final ledger = CycleLedger(
      CycleCalendar(
        settings.isEmpty ? [CycleCalendar.defaultSetting] : settings,
      ),
      await _cycles.closures(ownerId),
      const [],
    );
    bool counts(CivilDay date, DateTime recordedAt) =>
        ledger.attributed(
          LineFact(
            movementId: '',
            kind: '',
            walletId: '',
            envelopeId: null,
            minor: 0,
            date: date,
            recordedAt: recordedAt,
          ),
        ) ==
        cycle;
    var real = BigInt.zero;
    final bySource = <String?, BigInt>{};
    for (final i in book.all) {
      var v = BigInt.zero;
      if (counts(i.date, i.recordedAt)) v += BigInt.from(i.amountMinor);
      if (i.reversedAt != null && counts(i.reversedOn!, i.reversedAt!)) {
        v -= BigInt.from(i.amountMinor);
      }
      if (v == BigInt.zero) continue;
      real += v;
      final s = book.sourceOf(i);
      bySource[s] = (bySource[s] ?? BigInt.zero) + v;
    }

    final recurring =
        await _recurring?.recurringIncomes(
          ownerId,
          today: today,
          to: cycle.end,
        ) ??
        const <RecurringIncome>[];
    BigInt sumRecurring(bool Function(RecurringIncome) test) => recurring
        .where(test)
        .fold(BigInt.zero, (t, r) => t + BigInt.from(r.minor));

    BigInt sum(Iterable<ExpectedView> l) =>
        l.fold(BigInt.zero, (t, v) => t + BigInt.from(v.expected.amountMinor));
    var spent = BigInt.zero;
    for (final p in plan.progress) {
      if (p.categoryId == null) spent += p.consumed;
    }
    var elapsed = 0;
    var total = 0;
    for (var d = cycle.start; d <= cycle.end; d = d.addDays(1)) {
      total++;
      if (d <= today) elapsed++;
    }
    BigInt? remaining;
    if (plan.plan case final p?) {
      remaining = BigInt.zero;
      for (final l in p.lines.where((l) => l.categoryId == null)) {
        final left = plan.of(l.envelopeId)!.remaining!;
        if (left > BigInt.zero) remaining = remaining! + left;
      }
    }
    return IncomeReport(
      today: today,
      cycle: cycle,
      sources: sources,
      seasons: {
        for (final s in sources)
          if (s.season != null) s.id: _season(s, book, today),
      },
      expected: views,
      expectedInCycle:
          sum(views.where((v) => cycle.contains(v.expected.expectedOn))) +
          sumRecurring((r) => cycle.contains(r.dueOn)),
      lateCount:
          views.where((v) => v.status == ExpectedStatus.late).length +
          recurring.where((r) => !r.received && r.dueOn < today).length,
      realInCycle: real,
      realBySource: bySource,
      forecast: CycleForecast(
        treasury: (await _budget.positions(ownerId))
            .fold(BigInt.zero, (t, p) => t + p.minor),
        plannedRemaining: remaining,
        spent: spent,
        atCurrentPace: CycleForecast.pace(
          spent,
          elapsed: elapsed,
          total: total,
        ),
        upcoming:
            sum(
              views.where(
                (v) =>
                    v.status == ExpectedStatus.upcoming &&
                    v.expected.expectedOn <= cycle.end,
              ),
            ) +
            sumRecurring((r) => !r.received && r.dueOn >= today),
      ),
    );
  }

  @override
  Future<IncomeOutlook> outlook(String ownerId, {required CivilDay to}) async {
    final today = _today();
    final settings = await _cycles.settings(ownerId);
    final calendar = CycleCalendar(
      settings.isEmpty ? [CycleCalendar.defaultSetting] : settings,
    );
    final current = calendar.cycleOf(today);
    final (:sources, :expected) = await expectations(ownerId);
    final recurring = await _recurring?.recurringIncomes(
      ownerId,
      today: today,
      to: to,
    );
    return IncomeOutlook(
      today: today,
      calendar: calendar,
      sources: sources,
      // Retards exclus : rien n'indique quand ils arriveront.
      upcoming: [
        for (final v in expected)
          if (v.status == ExpectedStatus.upcoming)
            (on: v.expected.expectedOn, minor: v.expected.amountMinor),
        for (final r in recurring ?? const <RecurringIncome>[])
          if (!r.received) (on: r.dueOn, minor: r.minor),
      ],
      receivedInCycle: (await _incomes.realIncomes(ownerId))
          .any((i) => i.active && current.contains(i.date)),
    );
  }

  static ExpectedView _view(
    ExpectedIncome e,
    IncomeSource? source,
    IncomeBook book,
    CivilDay today,
  ) {
    final received = e.receivedTransactionId == null
        ? null
        : book.activeVersion(e.receivedTransactionId!);
    return ExpectedView(
      expected: e,
      received: received,
      status: received != null
          ? ExpectedStatus.received
          : e.expectedOn < today
          ? ExpectedStatus.late
          : ExpectedStatus.upcoming,
      outOfSeason:
          source?.season != null && !source!.season!.contains(e.expectedOn),
    );
  }

  static SeasonState _season(
    IncomeSource source,
    IncomeBook book,
    CivilDay today,
  ) {
    final season = source.season!;
    if (!season.contains(today)) return SeasonState.closed;
    final start = season.startFor(today);
    return book.all.any(
          (i) => i.active && i.date >= start && book.sourceOf(i) == source.id,
        )
        ? SeasonState.resumed
        : SeasonState.resumptionUnconfirmed;
  }

  /// Sources et attentes non annulées, sans l'estimation (échéancier).
  Future<({List<IncomeSource> sources, List<ExpectedView> expected})>
  expectations(String ownerId) async {
    final today = _today();
    final sources = await _incomes.sources(ownerId);
    final byId = {for (final s in sources) s.id: s};
    final book = IncomeBook(await _incomes.realIncomes(ownerId));
    return (
      sources: sources,
      expected: [
        for (final e in await _incomes.expected(ownerId))
          if (!e.cancelled) _view(e, byId[e.sourceId], book, today),
      ],
    );
  }

  /// Revenus réels pouvant réaliser une attente, les plus récents d'abord :
  /// actifs et pas déjà liés à une autre attente.
  Future<List<RealIncome>> receivable(String ownerId) async {
    final book = IncomeBook(await _incomes.realIncomes(ownerId));
    final used = _usedIncomes(book, await _incomes.expected(ownerId));
    return [
      for (final i in book.all)
        if (i.active && !used.contains(i.transactionId)) i,
    ];
  }

  static Set<String> _usedIncomes(
    IncomeBook book,
    List<ExpectedIncome> expected,
  ) => {
    for (final e in expected)
      if (e.receivedTransactionId != null)
        ?book.activeVersion(e.receivedTransactionId!)?.transactionId,
  };

  /// Source d'un revenu réel ; `null` si l'opération n'est pas un revenu
  /// actif.
  Future<({RealIncome income, String? sourceId})?> incomeSource(
    String ownerId,
    String transactionId,
  ) async {
    final book = IncomeBook(await _incomes.realIncomes(ownerId));
    final i = book.all
        .where((i) => i.transactionId == transactionId && i.active)
        .firstOrNull;
    return i == null ? null : (income: i, sourceId: book.sourceOf(i));
  }

  @override
  Future<List<IncomeSource>> sources(String ownerId) =>
      _incomes.sources(ownerId);

  Future<IncomeSource> _source(String ownerId, String id) async =>
      (await _incomes.sources(ownerId)).where((s) => s.id == id).firstOrNull ??
      _refuse(BudgetErrorCode.incomeSourceNotFound);

  static String _checkSource(String label, IncomeNature nature, Season? s) {
    final clean = label.trim();
    if (clean.isEmpty || clean.length > 60 || clean.contains('\n')) {
      _refuse(BudgetErrorCode.invalidLabel);
    }
    if ((nature == IncomeNature.seasonal) != (s != null) ||
        !(s?.valid ?? true)) {
      _refuse(BudgetErrorCode.invalidSeason);
    }
    return clean;
  }

  /// Crée une source, ou modifie [sourceId] (US-075, US-076).
  Future<String> saveSource({
    required String ownerId,
    required String idempotencyKey,
    required String label,
    required IncomeNature nature,
    Season? season,
    String? sourceId,
  }) async {
    final clean = _checkSource(label, nature, season);
    return _run(
      ownerId,
      idempotencyKey,
      'save_income_source',
      {
        'source_id': sourceId ?? '',
        'label': CanonicalText(clean),
        'nature': nature.code,
        'season': season == null ? '' : '${season.from}-${season.to}',
      },
      () async {
        final search = searchKey(clean);
        if (sourceId != null && (await _source(ownerId, sourceId)).archived) {
          _refuse(BudgetErrorCode.incomeSourceNotFound);
        }
        if (await _incomes.activeSourceLabelExists(
          ownerId,
          search,
          exceptId: sourceId,
        )) {
          _refuse(BudgetErrorCode.incomeSourceDuplicate);
        }
        if (sourceId == null) {
          return _incomes.insertSource(
            ownerId: ownerId,
            label: clean,
            labelSearch: search,
            nature: nature,
            season: season,
            at: _clock(),
          );
        }
        await _incomes.updateSource(
          sourceId: sourceId,
          label: clean,
          labelSearch: search,
          nature: nature,
          season: season,
          at: _clock(),
        );
        return sourceId;
      },
    );
  }

  /// Archive ou réactive une source. Refusé tant qu'un revenu en est encore
  /// attendu. L'historique garde la source.
  Future<void> setSourceArchived({
    required String ownerId,
    required String idempotencyKey,
    required String sourceId,
    required bool archived,
  }) => _run(
    ownerId,
    idempotencyKey,
    'archive_income_source',
    {'source_id': sourceId, 'archived': '$archived'},
    () async {
      final source = await _source(ownerId, sourceId);
      if (archived) {
        final book = IncomeBook(await _incomes.realIncomes(ownerId));
        final pending = (await _incomes.expected(ownerId)).any(
          (e) =>
              e.sourceId == sourceId &&
              !e.cancelled &&
              (e.receivedTransactionId == null ||
                  book.activeVersion(e.receivedTransactionId!) == null),
        );
        if (pending) _refuse(BudgetErrorCode.incomeSourceInUse);
      } else if (await _incomes.activeSourceLabelExists(
        ownerId,
        searchKey(source.label),
        exceptId: sourceId,
      )) {
        _refuse(BudgetErrorCode.incomeSourceDuplicate);
      }
      await _incomes.setSourceArchived(sourceId, archived ? _clock() : null);
      return sourceId;
    },
  );

  /// Enregistre un revenu attendu (US-077), ou remplace [replaces] : montant
  /// et date d'une attente sont figés, l'ancienne est annulée.
  Future<String> saveExpected({
    required String ownerId,
    required String idempotencyKey,
    required String sourceId,
    required int amountMinor,
    required CivilDay expectedOn,
    String? replaces,
  }) => _run(
    ownerId,
    idempotencyKey,
    'save_expected_income',
    {
      'source_id': sourceId,
      'amount': '$amountMinor',
      'expected_on': '$expectedOn',
      'replaces': replaces ?? '',
    },
    () async {
      if (amountMinor < 1 || amountMinor > Money.maxAbsMinor) {
        _refuse(BudgetErrorCode.invalidAmount);
      }
      final today = _today();
      if (expectedOn < today || expectedOn.year > today.year + maxYearsAhead) {
        _refuse(BudgetErrorCode.invalidExpectedDate);
      }
      if ((await _source(ownerId, sourceId)).archived) {
        _refuse(BudgetErrorCode.incomeSourceNotFound);
      }
      if (replaces != null) {
        await _pending(ownerId, replaces);
        await _incomes.cancelExpected(replaces, _clock());
      }
      return _incomes.insertExpected(
        ownerId: ownerId,
        sourceId: sourceId,
        amountMinor: amountMinor,
        expectedOn: expectedOn,
        at: _clock(),
      );
    },
  );

  /// Attente ni annulée, ni réalisée par un revenu actif.
  Future<ExpectedIncome> _pending(String ownerId, String id) async {
    final e = (await _incomes.expected(ownerId))
        .where((e) => e.id == id && !e.cancelled)
        .firstOrNull;
    if (e == null) _refuse(BudgetErrorCode.expectedIncomeClosed);
    final linked = e.receivedTransactionId;
    if (linked != null &&
        IncomeBook(await _incomes.realIncomes(ownerId)).activeVersion(linked) !=
            null) {
      _refuse(BudgetErrorCode.expectedIncomeClosed);
    }
    return e;
  }

  Future<void> cancelExpected({
    required String ownerId,
    required String idempotencyKey,
    required String expectedId,
  }) => _run(
    ownerId,
    idempotencyKey,
    'cancel_expected_income',
    {'expected_id': expectedId},
    () async {
      await _pending(ownerId, expectedId);
      await _incomes.cancelExpected(expectedId, _clock());
      return expectedId;
    },
  );

  /// Relie une attente au revenu **déjà enregistré** qui la réalise. Aucune
  /// opération n'est créée ; le revenu prend la source de l'attente.
  Future<void> markReceived({
    required String ownerId,
    required String idempotencyKey,
    required String expectedId,
    required String transactionId,
  }) => _run(
    ownerId,
    idempotencyKey,
    'receive_expected_income',
    {'expected_id': expectedId, 'transaction_id': transactionId},
    () async {
      final e = await _pending(ownerId, expectedId);
      if (!(await receivable(ownerId))
          .any((i) => i.transactionId == transactionId)) {
        _refuse(BudgetErrorCode.incomeNotEligible);
      }
      await _incomes.setReceived(expectedId, transactionId);
      await _incomes.setTransactionSource(
        ownerId: ownerId,
        transactionId: transactionId,
        sourceId: e.sourceId,
        at: _clock(),
      );
      return expectedId;
    },
  );

  /// Défait un lien posé par erreur : l'attente redevient à recevoir. Le
  /// revenu réel ne change pas.
  Future<void> unlinkReceived({
    required String ownerId,
    required String idempotencyKey,
    required String expectedId,
  }) => _run(
    ownerId,
    idempotencyKey,
    'unlink_expected_income',
    {'expected_id': expectedId},
    () async {
      final e = (await _incomes.expected(ownerId))
          .where((e) => e.id == expectedId && !e.cancelled)
          .firstOrNull;
      if (e?.receivedTransactionId == null) {
        _refuse(BudgetErrorCode.expectedIncomeClosed);
      }
      await _incomes.setReceived(expectedId, null);
      return expectedId;
    },
  );

  /// Source d'un revenu réel ; `null` la retire. Sans effet comptable.
  @override
  Future<void> setIncomeSource({
    required String ownerId,
    required String idempotencyKey,
    required String transactionId,
    required String? sourceId,
  }) => _run(
    ownerId,
    idempotencyKey,
    'set_income_source',
    {'transaction_id': transactionId, 'source_id': sourceId ?? ''},
    () async {
      final current = await incomeSource(ownerId, transactionId);
      if (current == null) _refuse(BudgetErrorCode.incomeNotEligible);
      if (sourceId != null &&
          sourceId != current.sourceId &&
          (await _source(ownerId, sourceId)).archived) {
        _refuse(BudgetErrorCode.incomeSourceNotFound);
      }
      await _incomes.setTransactionSource(
        ownerId: ownerId,
        transactionId: transactionId,
        sourceId: sourceId,
        at: _clock(),
      );
      return transactionId;
    },
  );
}

final class IncomeReport {
  const IncomeReport({
    required this.today,
    required this.cycle,
    required this.sources,
    required this.seasons,
    required this.expected,
    required this.expectedInCycle,
    required this.lateCount,
    required this.realInCycle,
    required this.realBySource,
    required this.forecast,
  });

  final CivilDay today;

  /// Cycle en cours.
  final Cycle cycle;
  final List<IncomeSource> sources;

  /// État de chaque source saisonnière.
  final Map<String, SeasonState> seasons;

  /// Attentes non annulées, par date prévue.
  final List<ExpectedView> expected;

  /// Attendu pour le cycle (reçu, à venir et en retard), revenus récurrents
  /// compris.
  final BigInt expectedInCycle;

  /// Attentes et échéances récurrentes en retard, hors estimation.
  final int lateCount;

  /// Revenus réels du cycle, nets des annulations.
  final BigInt realInCycle;

  /// Même total par source ; `null` : source non précisée.
  final Map<String?, BigInt> realBySource;
  final CycleForecast forecast;

  List<ExpectedView> withStatus(ExpectedStatus s) => [
    for (final v in expected)
      if (v.status == s) v,
  ];

  IncomeSource? source(String? id) =>
      sources.where((s) => s.id == id).firstOrNull;
}
