import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/features/accounting/infrastructure/sqlite_accounting_ledger.dart';
import 'package:financial_assistant/features/budget/application/income_service.dart';
import 'package:financial_assistant/features/budget/application/plan_service.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/budget/domain/income.dart';
import 'package:financial_assistant/features/budget/domain/plan.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_cycle_store.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_income_store.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_plan_store.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

import 'cycle_test.dart' show CycleFixture, m, noon;

/// Sources, saisonnalité, revenus attendus et estimation de fin de cycle
/// (V0.3 lot 2, ADR-091). Données fictives. Cycle : 9 octobre au 8 novembre.
void main() {
  late CycleFixture f;
  late IncomeService incomes;
  late PlanService plans;
  late Wallet cash;

  setUp(() async {
    f = CycleFixture();
    await f.start();
    plans = PlanService(
      plans: SqlitePlanStore(f.db),
      cycles: SqliteCycleStore(f.db),
      budget: f.store,
      ledger: SqliteAccountingLedger(f.db),
      unitOfWork: DriftUnitOfWork(f.db),
      clock: () => f.now,
    );
    incomes = IncomeService(
      incomes: SqliteIncomeStore(f.db),
      plans: plans,
      cycles: SqliteCycleStore(f.db),
      budget: f.store,
      ledger: SqliteAccountingLedger(f.db),
      unitOfWork: DriftUnitOfWork(f.db),
      clock: () => f.now,
    );
    cash = await f.wallet('Caisse');
  });
  tearDown(() => f.db.close());

  Matcher refused(BudgetErrorCode code) =>
      throwsA(isA<BudgetException>().having((e) => e.code, 'code', code));

  Future<String> source(
    String label, {
    IncomeNature nature = IncomeNature.regular,
    Season? season,
    String? id,
  }) => incomes.saveSource(
    ownerId: f.owner,
    idempotencyKey: f.key(),
    label: label,
    nature: nature,
    season: season,
    sourceId: id,
  );

  Future<String> expectIncome(String s, int v, String on, {String? replaces}) =>
      incomes.saveExpected(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        sourceId: s,
        amountMinor: v,
        expectedOn: CivilDay.parse(on),
        replaces: replaces,
      );

  Future<void> receive(String expected, String tx) => incomes.markReceived(
    ownerId: f.owner,
    idempotencyKey: f.key(),
    expectedId: expected,
    transactionId: tx,
  );

  Future<void> reverse(String tx) => f.ops.cancel(
    ownerId: f.owner,
    idempotencyKey: f.key(),
    transactionId: tx,
  );

  Future<IncomeReport> report() => incomes.report(f.owner);

  Future<int> count(String table) async =>
      (await f.db.customSelect('SELECT count(*) AS n FROM $table').getSingle())
          .read<int>('n');

  test('AC-075-01 : source et nature persistées, modifiables ; nom unique '
      'parmi les actives', () async {
    final id = await source('Cours de soutien');
    var s = (await incomes.sources(f.owner)).single;
    expect((s.label, s.nature), ('Cours de soutien', IncomeNature.regular));
    await expectLater(
      source('cours de SOUTIEN'),
      refused(BudgetErrorCode.incomeSourceDuplicate),
    );
    await source(
      'Cours',
      nature: IncomeNature.seasonal,
      season: const Season(9, 5),
      id: id,
    );
    s = (await incomes.sources(f.owner)).single;
    expect((s.label, s.season!.from, s.season!.to), ('Cours', 9, 5));
    // Libellé Unicode conservé tel que saisi (ADR-070).
    await source('Développement été 🌞');
    expect([
      for (final s in await incomes.sources(f.owner)) s.label,
    ], contains('Développement été 🌞'));
    await expectLater(source('  '), refused(BudgetErrorCode.invalidLabel));
    await expectLater(
      source('Vente', nature: IncomeNature.seasonal),
      refused(BudgetErrorCode.invalidSeason),
    );
    await expectLater(
      source('Vente', season: const Season(9, 5)),
      refused(BudgetErrorCode.invalidSeason),
    );
    await expectLater(
      source(
        'Vente',
        nature: IncomeNature.seasonal,
        season: const Season(0, 13),
      ),
      refused(BudgetErrorCode.invalidSeason),
    );
  });

  test('saison : passage de l\'année et début', () {
    const s = Season(9, 5);
    final inside = {
      for (var month = 1; month <= 12; month++)
        if (s.contains(CivilDay(2026, month, 15))) month,
    };
    expect(inside, {9, 10, 11, 12, 1, 2, 3, 4, 5});
    expect(s.startFor(CivilDay(2026, 10, 10)), CivilDay(2026, 9, 1));
    expect(s.startFor(CivilDay(2027, 2, 1)), CivilDay(2026, 9, 1));
    const summer = Season(6, 8);
    expect(summer.contains(CivilDay(2026, 8, 31)), isTrue);
    expect(summer.contains(CivilDay(2026, 9, 1)), isFalse);
    expect(summer.startFor(CivilDay(2026, 7, 1)), CivilDay(2026, 6, 1));
  });

  test('AC-076-01 : reprise non garantie, confirmée par un revenu réel de '
      'la saison seulement', () async {
    f.now = noon('2026-07-10');
    final id = await source(
      'Cours',
      nature: IncomeNature.seasonal,
      season: const Season(9, 5),
    );
    expect((await report()).seasons[id], SeasonState.closed);

    f.now = noon('2026-10-10');
    expect((await report()).seasons[id], SeasonState.resumptionUnconfirmed);
    // Aucun revenu n'est supposé.
    expect((await report()).forecast.upcoming, BigInt.zero);

    Future<void> attach(String tx) => incomes.setIncomeSource(
      ownerId: f.owner,
      idempotencyKey: f.key(),
      transactionId: tx,
      sourceId: id,
    );
    await attach(await f.income(cash, 5000, '2026-05-20'));
    expect((await report()).seasons[id], SeasonState.resumptionUnconfirmed);
    final tx = await f.income(cash, 5000, '2026-10-10');
    await attach(tx);
    expect((await report()).seasons[id], SeasonState.resumed);
    await reverse(tx);
    expect((await report()).seasons[id], SeasonState.resumptionUnconfirmed);

    // Attente hors saison : permise et signalée.
    await expectIncome(id, 1000, '2027-07-01');
    expect((await report()).expected.single.outOfSeason, isTrue);
  });

  test('AC-077-01, TEST-008 : un revenu attendu de 60 000 ne change ni la '
      'trésorerie, ni le disponible, ni les registres', () async {
    await f.income(cash, 10000, '2026-10-10');
    final before = await f.budget.overview(f.owner);
    final tables = [
      'transactions',
      'postings',
      'budget_movements',
      'budget_lines',
    ];
    final rows = [for (final t in tables) await count(t)];

    await expectIncome(await source('Salaire'), 60000, '2026-10-25');

    final after = await f.budget.overview(f.owner);
    expect(after.treasury.minor, before.treasury.minor);
    expect(after.available.minor, before.available.minor);
    expect([for (final t in tables) await count(t)], rows);
    final r = await report();
    expect(r.forecast.treasury, BigInt.from(10000));
    expect(r.forecast.upcoming, BigInt.from(60000));
    expect(r.expectedInCycle, BigInt.from(60000));
    expect(r.realInCycle, BigInt.from(10000));
  });

  test('réception : lien vers un revenu réel, écart, source reprise, un '
      'revenu ne sert qu\'une fois', () async {
    final s = await source('Salaire');
    final e1 = await expectIncome(s, 60000, '2026-10-12');
    final e2 = await expectIncome(s, 60000, '2026-10-20');
    final tx = await f.income(cash, 45000, '2026-10-10');
    final transactions = await count('transactions');
    await receive(e1, tx);
    expect(await count('transactions'), transactions);

    final r = await report();
    final v = r.withStatus(ExpectedStatus.received).single;
    expect((v.expected.id, v.gap), (e1, -15000));
    expect(r.realBySource, {s: BigInt.from(45000)});
    expect(r.forecast.upcoming, BigInt.from(60000));

    await expectLater(
      receive(e2, tx),
      refused(BudgetErrorCode.incomeNotEligible),
    );
    await expectLater(
      receive(e1, tx),
      refused(BudgetErrorCode.expectedIncomeClosed),
    );
    final expense = await f.expense(cash, 100, '2026-10-10');
    await expectLater(
      receive(e2, expense),
      refused(BudgetErrorCode.incomeNotEligible),
    );

    await incomes.unlinkReceived(
      ownerId: f.owner,
      idempotencyKey: f.key(),
      expectedId: e1,
    );
    expect((await report()).withStatus(ExpectedStatus.received), isEmpty);
    await receive(e2, tx);
  });

  test('revenu corrigé : le lien et la source suivent ; annulé : l\'attente '
      'redevient à recevoir', () async {
    final s = await source('Salaire');
    final e = await expectIncome(s, 60000, '2026-10-12');
    final tx = await f.income(cash, 45000, '2026-10-10');
    await receive(e, tx);
    final fixed = await f.ops.correct(
      ownerId: f.owner,
      idempotencyKey: f.key(),
      transactionId: tx,
      walletId: cash.id,
      amount: m(60000),
      occurredAt: noon('2026-10-10'),
    );
    var r = await report();
    expect(r.expected.single.gap, 0);
    expect(r.expected.single.received!.transactionId, fixed);
    expect(r.realBySource, {s: BigInt.from(60000)});
    expect(await incomes.receivable(f.owner), isEmpty);

    await reverse(fixed);
    r = await report();
    expect(r.expected.single.status, ExpectedStatus.upcoming);
    expect(r.realInCycle, BigInt.zero);
    await receive(e, await f.income(cash, 60000, '2026-10-10'));
    expect((await report()).expected.single.status, ExpectedStatus.received);
  });

  test(
    'en retard : signalé, hors estimation ; nouvelle date ou abandon',
    () async {
      final s = await source('Salaire');
      final e = await expectIncome(s, 60000, '2026-10-12');
      f.now = noon('2026-10-12');
      expect((await report()).expected.single.status, ExpectedStatus.upcoming);
      f.now = noon('2026-10-13');
      var r = await report();
      expect(r.expected.single.status, ExpectedStatus.late);
      expect(r.forecast.upcoming, BigInt.zero);
      expect(r.expectedInCycle, BigInt.from(60000));

      final moved = await expectIncome(s, 50000, '2026-10-30', replaces: e);
      r = await report();
      expect(r.expected.single.expected.id, moved);
      expect(r.forecast.upcoming, BigInt.from(50000));
      await expectLater(
        expectIncome(s, 1, '2026-10-30', replaces: e),
        refused(BudgetErrorCode.expectedIncomeClosed),
      );

      await expectLater(
        incomes.setSourceArchived(
          ownerId: f.owner,
          idempotencyKey: f.key(),
          sourceId: s,
          archived: true,
        ),
        refused(BudgetErrorCode.incomeSourceInUse),
      );
      await incomes.cancelExpected(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        expectedId: moved,
      );
      expect((await report()).expected, isEmpty);
      expect(await count('expected_incomes'), 2);
      await incomes.setSourceArchived(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        sourceId: s,
        archived: true,
      );
      await expectLater(
        expectIncome(s, 1, '2026-10-30'),
        refused(BudgetErrorCode.incomeSourceNotFound),
      );
    },
  );

  test(
    'revenu tardif : compté dans le cycle suivant, comme le bilan',
    () async {
      await f.income(cash, 10000, '2026-10-10');
      f.now = noon('2026-11-10');
      final p = (await f.cycles.proposal(f.owner))!;
      await f.cycles.close(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        cycleStart: p.cycle.start,
        sweeps: p.sweeps,
      );
      expect((await report()).realInCycle, BigInt.zero);
      await f.income(cash, 700, '2026-10-12');
      expect((await report()).realInCycle, BigInt.from(700));
    },
  );

  test('dates et montants refusés', () async {
    final s = await source('Salaire');
    for (final on in ['2026-10-09', '2029-01-01']) {
      await expectLater(
        expectIncome(s, 1, on),
        refused(BudgetErrorCode.invalidExpectedDate),
      );
    }
    await expectLater(
      expectIncome(s, 0, '2026-10-12'),
      refused(BudgetErrorCode.invalidAmount),
    );
    expect(await count('expected_incomes'), 0);
  });

  test('estimation : indéterminée sans budget ; sinon trésorerie − reste '
      'prévu, avec et sans l\'attendu ; un dépassement ne crée pas '
      'd\'argent', () async {
    await f.income(cash, 100000, '2026-10-10');
    final s = await source('Salaire');
    await expectIncome(s, 60000, '2026-10-25');
    await expectIncome(s, 60000, '2026-11-25'); // Cycle suivant.
    var forecast = (await report()).forecast;
    expect(forecast.withoutExpected, isNull);
    expect(forecast.withExpected, isNull);

    await plans.savePlan(
      ownerId: f.owner,
      idempotencyKey: f.key(),
      cycleStart: CivilDay(2026, 10, 9),
      expectedVersion: 0,
      lines: [
        PlanLine(
          envelopeId: f.main[EnvelopeCode.personalUsage]!,
          plannedMinor: 30000,
        ),
        PlanLine(envelopeId: f.main[EnvelopeCode.help]!, plannedMinor: 5000),
      ],
    );
    await f.expense(cash, 10000, '2026-10-10');
    await f.expense(cash, 8000, '2026-10-10', envelope: EnvelopeCode.help);
    forecast = (await report()).forecast;
    expect(forecast.treasury, BigInt.from(82000));
    expect(forecast.plannedRemaining, BigInt.from(20000));
    expect(forecast.withoutExpected, BigInt.from(62000));
    expect(forecast.withExpected, BigInt.from(122000));
  });

  test('rythme observé : projeté après 7 jours, sans effet sur '
      'l\'estimation', () async {
    await f.income(cash, 100000, '2026-10-10');
    await f.expense(cash, 10000, '2026-10-10');
    f.now = noon('2026-10-14'); // 6e jour sur 31.
    expect((await report()).forecast.atCurrentPace, isNull);
    f.now = noon('2026-10-18'); // 10e jour.
    final forecast = (await report()).forecast;
    expect(forecast.spent, BigInt.from(10000));
    expect(forecast.atCurrentPace, BigInt.from(31000));
    expect(forecast.withoutExpected, isNull);
  });

  test('rejeu d\'une commande : aucun doublon', () async {
    final s = await source('Salaire');
    Future<String> save() => incomes.saveExpected(
      ownerId: f.owner,
      idempotencyKey: 'expected-key-1',
      sourceId: s,
      amountMinor: 100,
      expectedOn: CivilDay(2026, 10, 20),
    );
    expect(await save(), await save());
    expect(await count('expected_incomes'), 1);
  });

  test('base : attente figée, aucune suppression, revenu réel exigé', () async {
    final s = await source('Salaire');
    final e = await expectIncome(s, 100, '2026-10-20');
    final expense = await f.expense(cash, 100, '2026-10-10');
    for (final sql in [
      "UPDATE expected_incomes SET amount_minor = 5 WHERE id = '$e'",
      'DELETE FROM expected_incomes',
      'DELETE FROM income_sources',
      'UPDATE expected_incomes SET received_transaction_id = '
          "'$expense' WHERE id = '$e'",
      'INSERT INTO income_transaction_sources VALUES '
          "('$expense', '${f.owner}', '$s', 0)",
    ]) {
      await expectLater(f.db.customStatement(sql), throwsA(anything));
    }
  });
}
