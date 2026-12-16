import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/app/schedule_sources.dart';
import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/accounting/infrastructure/sqlite_accounting_ledger.dart';
import 'package:financial_assistant/features/budget/application/income_service.dart';
import 'package:financial_assistant/features/budget/application/plan_service.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/budget/domain/income.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_cycle_store.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_income_store.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_plan_store.dart';
import 'package:financial_assistant/features/obligations/application/obligation_service.dart';
import 'package:financial_assistant/features/obligations/domain/obligation.dart';
import 'package:financial_assistant/features/obligations/infrastructure/sqlite_obligation_store.dart';
import 'package:financial_assistant/features/planning/application/recurrence_service.dart';
import 'package:financial_assistant/features/planning/application/recurring_incomes.dart';
import 'package:financial_assistant/features/planning/application/schedule_service.dart';
import 'package:financial_assistant/features/planning/domain/recurrence.dart';
import 'package:financial_assistant/features/planning/domain/schedule.dart';
import 'package:financial_assistant/features/planning/infrastructure/sqlite_recurrence_store.dart';
import 'package:financial_assistant/features/transactions/domain/operation.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

import '../budget/cycle_test.dart' show CycleFixture, d, m, noon;

/// Récurrences et échéancier (V0.4 lot 2, ADR-094). Données fictives.
/// Cycle : 9 octobre au 8 novembre 2026. Revenu initial de 100 000.
void main() {
  group('rythme', () {
    List<String> dates(
      RecurrenceUnit unit,
      int every,
      String first,
      String to, {
      String? end,
    }) => [
      for (final x in RecurrenceRule(
        unit: unit,
        every: every,
        firstOn: d(first),
        endsOn: end == null ? null : d(end),
      ).until(d(to)))
        '$x',
    ];

    test('le 31 : dernier jour des mois courts, puis retour au 31', () {
      expect(dates(RecurrenceUnit.month, 1, '2027-12-31', '2028-05-01'), [
        '2027-12-31',
        '2028-01-31',
        '2028-02-29',
        '2028-03-31',
        '2028-04-30',
      ]);
    });

    test('trimestre, année bissextile, quinzaine, fin comprise', () {
      expect(dates(RecurrenceUnit.month, 3, '2026-11-15', '2027-06-01'), [
        '2026-11-15',
        '2027-02-15',
        '2027-05-15',
      ]);
      expect(dates(RecurrenceUnit.month, 12, '2028-02-29', '2030-01-01'), [
        '2028-02-29',
        '2029-02-28',
      ]);
      expect(
        dates(
          RecurrenceUnit.week,
          2,
          '2026-12-20',
          '2027-12-31',
          end: '2027-01-17',
        ),
        ['2026-12-20', '2027-01-03', '2027-01-17'],
      );
      expect(
        dates(
          RecurrenceUnit.week,
          1,
          '2026-12-20',
          '2027-12-31',
          end: '2026-12-19',
        ),
        isEmpty,
      );
    });
  });

  late CycleFixture f;
  late RecurrenceService service;
  late IncomeService incomes;
  late ObligationService obligations;
  late ScheduleService schedule;
  late Wallet cash;

  setUp(() async {
    f = CycleFixture();
    await f.start();
    f.now = noon('2026-10-10');
    final ledger = SqliteAccountingLedger(f.db);
    final uow = DriftUnitOfWork(f.db);
    DateTime clock() => f.now;
    final store = SqliteRecurrenceStore(f.db);
    incomes = IncomeService(
      incomes: SqliteIncomeStore(f.db),
      recurring: RecurringIncomes(store),
      plans: PlanService(
        plans: SqlitePlanStore(f.db),
        cycles: SqliteCycleStore(f.db),
        budget: f.store,
        ledger: ledger,
        unitOfWork: uow,
        clock: clock,
      ),
      cycles: SqliteCycleStore(f.db),
      budget: f.store,
      ledger: ledger,
      unitOfWork: uow,
      clock: clock,
    );
    service = RecurrenceService(
      repository: store,
      receipts: f.store,
      ledger: ledger,
      budget: f.store,
      wallets: f.wallets,
      operations: f.ops,
      incomeSources: incomes,
      unitOfWork: uow,
      clock: clock,
    );
    obligations = ObligationService(
      repository: SqliteObligationStore(f.db),
      receipts: f.store,
      ledger: ledger,
      budget: f.store,
      wallets: f.wallets,
      unitOfWork: uow,
      clock: clock,
    );
    schedule = ScheduleService([
      RecurrenceSchedule(service),
      ExpectedIncomeSchedule(incomes),
      ObligationSchedule(obligations),
    ], clock: clock);
    cash = await f.wallet('Caisse');
    await f.income(cash, 100000, '2026-10-10');
  });
  tearDown(() => f.db.close());

  Future<String> create({
    RecurrenceKind kind = RecurrenceKind.expense,
    String label = 'Loyer fictif',
    int amount = 5000,
    RecurrenceUnit unit = RecurrenceUnit.week,
    int every = 1,
    String first = '2026-10-12',
    String? end,
    String? category,
    EnvelopeCode? envelope,
    String? source,
    String? key,
  }) => service.create(
    ownerId: f.owner,
    idempotencyKey: key ?? f.key(),
    kind: kind,
    label: label,
    amount: m(amount),
    rule: RecurrenceRule(
      unit: unit,
      every: every,
      firstOn: d(first),
      endsOn: end == null ? null : d(end),
    ),
    categoryId: category,
    envelopeId: envelope == null ? null : f.main[envelope],
    walletId: cash.id,
    sourceId: source,
  );

  Future<String> confirm(
    String id,
    String due, {
    int amount = 5000,
    int? fee,
    String? on,
    String? key,
    bool negative = false,
    String? reason,
  }) => service.confirm(
    ownerId: f.owner,
    idempotencyKey: key ?? f.key(),
    recurrenceId: id,
    dueOn: d(due),
    walletId: cash.id,
    amount: m(amount),
    fee: fee == null ? null : m(fee),
    occurredAt: noon(on ?? due),
    confirmNegativeBalance: negative,
    derogationReason: reason,
  );

  Future<void> skip(String id, String due) => service.skip(
    ownerId: f.owner,
    idempotencyKey: f.key(),
    recurrenceId: id,
    dueOn: d(due),
  );
  Future<void> reopen(String id, String due) => service.reopen(
    ownerId: f.owner,
    idempotencyKey: f.key(),
    recurrenceId: id,
    dueOn: d(due),
  );
  Future<void> link(String id, String due, String tx) => service.link(
    ownerId: f.owner,
    idempotencyKey: f.key(),
    recurrenceId: id,
    dueOn: d(due),
    transactionId: tx,
  );

  Future<Map<String, OccurrenceStatus>> states(String to) async => {
    for (final o in await service.occurrences(f.owner, to: d(to)))
      '${o.dueOn}': o.status,
  };
  Future<int> balance() async {
    final p = await f.store.positions(f.owner);
    return p.fold<BigInt>(BigInt.zero, (t, x) => t + x.minor).toInt();
  }

  Matcher refused(RecurrenceErrorCode code) =>
      throwsA(isA<RecurrenceException>().having((e) => e.code, 'code', code));

  test('AC-078-01 : le temps passe, aucune opération n\'est créée', () async {
    final transactions = await f.count('transactions');
    await create();
    await create(
      kind: RecurrenceKind.income,
      label: 'Salaire fictif',
      amount: 50000,
    );
    f.now = noon('2027-03-01');
    await service.occurrences(f.owner, to: d('2027-06-01'));
    await schedule.report(f.owner, days: 90);
    await incomes.report(f.owner);
    expect(await f.count('transactions'), transactions);
    expect(await f.count('recurrence_occurrences'), 0);
    expect(await balance(), 100000);
  });

  test('confirmer : une opération, liée, au montant réel ; rejeu sans '
      'effet', () async {
    final id = await create();
    f.now = noon('2026-10-20');
    final before = await f.count('transactions');
    const key = 'confirm-replay-1';
    final tx = await confirm(id, '2026-10-12', amount: 5500, fee: 50, key: key);
    expect(
      await confirm(id, '2026-10-12', amount: 5500, fee: 50, key: key),
      tx,
    );
    expect(await f.count('transactions'), before + 1);
    expect(await balance(), 100000 - 5550);
    final done = (await service.occurrences(
      f.owner,
      to: d('2026-10-31'),
    )).firstWhere((o) => o.status == OccurrenceStatus.realized);
    expect(done.operation!.transactionId, tx);
    expect(done.operation!.amountMinor, 5550);
    expect(done.expectedMinor, 5000);
    expect(await states('2026-10-31'), {
      '2026-10-12': OccurrenceStatus.realized,
      '2026-10-19': OccurrenceStatus.late,
      '2026-10-26': OccurrenceStatus.upcoming,
    });
    // Ni deux fois, ni une date qui n'est pas une échéance.
    await expectLater(
      confirm(id, '2026-10-12'),
      refused(RecurrenceErrorCode.occurrenceClosed),
    );
    await expectLater(
      confirm(id, '2026-10-13'),
      refused(RecurrenceErrorCode.occurrenceClosed),
    );
    await expectLater(
      confirm(id, '2026-10-19', amount: 1, key: key),
      refused(RecurrenceErrorCode.idempotencyConflict),
    );
  });

  test('refus de l\'opération : ni opération, ni lien', () async {
    final id = await create(amount: 200000);
    final savings = await create(
      label: 'Formation fictive',
      envelope: EnvelopeCode.savings,
    );
    f.now = noon('2026-10-14');
    final before = await f.count('transactions');
    await expectLater(
      confirm(id, '2026-10-12', amount: 200000),
      throwsA(
        isA<OperationException>().having(
          (e) => e.code,
          'code',
          OperationErrorCode.negativeBalanceConfirmationRequired,
        ),
      ),
    );
    await expectLater(
      confirm(savings, '2026-10-12'),
      throwsA(
        isA<BudgetException>().having(
          (e) => e.code,
          'code',
          BudgetErrorCode.derogationRequired,
        ),
      ),
    );
    expect(await f.count('transactions'), before);
    expect(await f.count('recurrence_occurrences'), 0);
    await confirm(savings, '2026-10-12', reason: 'Motif fictif');
    expect(await f.count('transactions'), before + 1);
  });

  test('annulation, correction, lien retiré', () async {
    final id = await create();
    f.now = noon('2026-10-14');
    final tx = await confirm(id, '2026-10-12');
    final corrected = await f.ops.correct(
      ownerId: f.owner,
      idempotencyKey: f.key(),
      transactionId: tx,
      walletId: cash.id,
      amount: m(4000),
      occurredAt: noon('2026-10-13'),
    );
    final o = (await service.occurrences(f.owner, to: d('2026-10-12'))).single;
    expect(o.operation!.transactionId, corrected);
    expect(o.operation!.amountMinor, 4000);
    await f.ops.cancel(
      ownerId: f.owner,
      idempotencyKey: f.key(),
      transactionId: corrected,
    );
    expect(await states('2026-10-12'), {'2026-10-12': OccurrenceStatus.late});
    final again = await confirm(id, '2026-10-12');
    final count = await f.count('transactions');
    await reopen(id, '2026-10-12');
    expect(await states('2026-10-12'), {'2026-10-12': OccurrenceStatus.late});
    expect(await f.count('transactions'), count);
    // L'opération déliée redevient proposée, puis ne l'est plus.
    expect(
      (await service.eligible(
        f.owner,
        RecurrenceKind.expense,
      )).map((o) => o.transactionId),
      [again],
    );
    await link(id, '2026-10-12', again);
    expect(await service.eligible(f.owner, RecurrenceKind.expense), isEmpty);
    expect(await f.count('transactions'), count);
  });

  test('relier : même nature seulement, une seule échéance', () async {
    final id = await create();
    f.now = noon('2026-10-20');
    final income = await f.income(cash, 5000, '2026-10-19');
    final expense = await f.expense(cash, 4800, '2026-10-12');
    await expectLater(
      link(id, '2026-10-12', income),
      refused(RecurrenceErrorCode.operationNotEligible),
    );
    await link(id, '2026-10-12', expense);
    await expectLater(
      link(id, '2026-10-19', expense),
      refused(RecurrenceErrorCode.operationNotEligible),
    );
    // Défense en profondeur dans la base.
    await expectLater(
      f.db.customStatement(
        'UPDATE recurrence_occurrences SET transaction_id = ?',
        [income],
      ),
      throwsA(predicate((e) => '$e'.contains('RECURRENCE_OPERATION_INVALID'))),
    );
    for (final sql in [
      'DELETE FROM recurrence_occurrences',
      'DELETE FROM recurrences',
      "UPDATE recurrences SET first_on = '2026-01-01'",
    ]) {
      await expectLater(
        f.db.customStatement(sql),
        throwsA(predicate((e) => '$e'.contains('RECURRENCE_IMMUTABLE'))),
        reason: sql,
      );
    }
  });

  test('ignorer, rétablir ; arrêter garde les retards', () async {
    final id = await create();
    f.now = noon('2026-10-27');
    await skip(id, '2026-10-12');
    await skip(id, '2026-11-02');
    expect(await states('2026-11-03'), {
      '2026-10-12': OccurrenceStatus.skipped,
      '2026-10-19': OccurrenceStatus.late,
      '2026-10-26': OccurrenceStatus.late,
      '2026-11-02': OccurrenceStatus.skipped,
    });
    await reopen(id, '2026-10-12');
    await expectLater(
      reopen(id, '2026-10-12'),
      refused(RecurrenceErrorCode.occurrenceClosed),
    );
    await service.stop(
      ownerId: f.owner,
      idempotencyKey: f.key(),
      recurrenceId: id,
    );
    expect(await states('2027-01-01'), {
      '2026-10-12': OccurrenceStatus.late,
      '2026-10-19': OccurrenceStatus.late,
      '2026-10-26': OccurrenceStatus.late,
      '2026-11-02': OccurrenceStatus.skipped,
    });
    await confirm(id, '2026-10-19');
    await expectLater(
      service.update(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        recurrenceId: id,
        label: 'Reprise',
        amount: m(1),
      ),
      refused(RecurrenceErrorCode.ended),
    );
  });

  test('modifier : ne change que les échéances non traitées', () async {
    final id = await create();
    f.now = noon('2026-10-20');
    await confirm(id, '2026-10-12');
    await service.update(
      ownerId: f.owner,
      idempotencyKey: f.key(),
      recurrenceId: id,
      label: 'Loyer révisé',
      amount: m(6000),
      endsOn: d('2026-10-26'),
    );
    final all = await service.occurrences(f.owner, to: d('2026-12-01'));
    expect(all.map((o) => o.expectedMinor), [5000, 6000, 6000]);
    expect(all.first.recurrence.label, 'Loyer révisé');
  });

  test('saisies refusées', () async {
    for (final (action, code) in <(Future<String> Function(), dynamic)>[
      (() => create(first: '2026-10-09'), RecurrenceErrorCode.invalidFirstDate),
      (() => create(first: '2029-01-01'), RecurrenceErrorCode.invalidFirstDate),
      (() => create(every: 13), RecurrenceErrorCode.invalidRule),
      (() => create(every: 0), RecurrenceErrorCode.invalidRule),
      (() => create(amount: 0), RecurrenceErrorCode.invalidAmount),
      (() => create(end: '2026-10-11'), RecurrenceErrorCode.invalidEndDate),
      (() => create(category: 'x'), RecurrenceErrorCode.invalidChoice),
      (() => create(source: 'x'), RecurrenceErrorCode.invalidChoice),
    ]) {
      await expectLater(action(), refused(code as RecurrenceErrorCode));
    }
    final incomeCategory = (await service.choices(f.owner)).categories
        .firstWhere((c) => c.kind.code == 'INCOME');
    await expectLater(
      create(category: incomeCategory.id),
      refused(RecurrenceErrorCode.invalidChoice),
    );
    expect(await f.count('recurrences'), 0);
  });

  test('revenu récurrent : source posée, estimation, réparti comme un '
      'revenu', () async {
    final source = await incomes.saveSource(
      ownerId: f.owner,
      idempotencyKey: f.key(),
      label: 'Employeur fictif',
      nature: IncomeNature.regular,
    );
    final id = await create(
      kind: RecurrenceKind.income,
      label: 'Salaire fictif',
      amount: 20000,
      source: source,
    );
    BigInt n(int v) => BigInt.from(v);
    // Échéances du cycle : 12, 19, 26 octobre et 2 novembre.
    var r = await incomes.report(f.owner);
    expect(r.forecast.upcoming, n(80000));
    expect(r.expectedInCycle, n(80000));
    expect(r.forecast.treasury, n(100000));
    f.now = noon('2026-10-20');
    final tx = await confirm(id, '2026-10-12', amount: 21000);
    r = await incomes.report(f.owner);
    expect(r.forecast.upcoming, n(40000), reason: 'retard et reçu exclus');
    expect(r.expectedInCycle, n(80000));
    expect(r.lateCount, 1);
    expect(r.realBySource[source], n(21000));
    final line = await f.store.ruleOf(f.owner, tx);
    expect(line, isA<ByPolicy>());
  });

  test('AC-079-01 : échéancier unique, attendu distinct du réalisé', () async {
    final rent = await create();
    final source = await incomes.saveSource(
      ownerId: f.owner,
      idempotencyKey: f.key(),
      label: 'Cours fictifs',
      nature: IncomeNature.occasional,
    );
    await incomes.saveExpected(
      ownerId: f.owner,
      idempotencyKey: f.key(),
      sourceId: source,
      amountMinor: 7000,
      expectedOn: d('2026-10-30'),
    );
    Future<String> obligation(ObligationKind kind, String who, String? due) =>
        obligations.create(
          ownerId: f.owner,
          idempotencyKey: f.key(),
          kind: kind,
          counterparty: who,
          amount: Money(10000, Currency.xaf),
          occurredAt: noon('2026-10-10'),
          walletId: cash.id,
          dueOn: due == null ? null : d(due),
        );
    final debt = await obligation(
      ObligationKind.debt,
      'Awa Fictive',
      '2026-10-25',
    );
    await obligation(ObligationKind.receivable, 'Éric Exemple', '2026-10-15');
    await obligation(ObligationKind.debt, 'Sans Date', null);
    f.now = noon('2026-10-20');
    await confirm(rent, '2026-10-12', amount: 5200);
    await obligations.pay(
      ownerId: f.owner,
      idempotencyKey: f.key(),
      obligationId: debt,
      walletId: cash.id,
      amount: m(4000),
      occurredAt: noon('2026-10-18'),
    );
    final r = await schedule.report(f.owner, days: 14);
    List<String> rows(List<ScheduleItem> l) => [
      for (final i in l)
        '${i.label} ${i.dueOn ?? '-'} ${i.realizedMinor ?? i.expectedMinor}',
    ];
    expect(rows(r.late), [
      'Éric Exemple 2026-10-15 10000',
      'Loyer fictif 2026-10-19 5000',
    ]);
    expect(rows(r.upcoming), [
      'Awa Fictive 2026-10-25 6000',
      'Loyer fictif 2026-10-26 5000',
      'Cours fictifs 2026-10-30 7000',
      'Loyer fictif 2026-11-02 5000',
    ]);
    expect(rows(r.realized), [
      'Awa Fictive - 4000',
      'Loyer fictif 2026-10-12 5200',
    ]);
    expect(
      ScheduleReport.total(r.upcoming, incoming: false),
      BigInt.from(16000),
    );
    expect(ScheduleReport.total(r.upcoming, incoming: true), BigInt.from(7000));
    expect(
      ScheduleReport.total(r.realized, incoming: false),
      BigInt.from(9200),
    );
    expect(r.soon, 2);
  });
}
