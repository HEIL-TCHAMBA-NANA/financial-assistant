import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/features/accounting/infrastructure/sqlite_accounting_ledger.dart';
import 'package:financial_assistant/features/budget/application/adjustment_service.dart';
import 'package:financial_assistant/features/budget/application/statistics_service.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/budget/domain/statistics.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_cycle_store.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_plan_store.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_statistics_store.dart';
import 'package:financial_assistant/features/budget/presentation/statistics_screen.dart';
import 'package:financial_assistant/features/transactions/domain/category.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

import '../../support/wallet_ui_harness.dart';
import 'cycle_test.dart' show CycleFixture, m, noon;

/// Statistiques et rapports (V0.3 lot 3, ADR-092). Données fictives.
/// Cycle : 9 octobre au 8 novembre. Politique 40/30/10/10/10.
void main() {
  late CycleFixture f;
  late StatisticsService stats;
  late Wallet cash;

  setUp(() async {
    f = CycleFixture();
    await f.start();
    stats = StatisticsService(
      stats: SqliteStatisticsStore(f.db),
      cycles: SqliteCycleStore(f.db),
      plans: SqlitePlanStore(f.db),
      clock: () => f.now,
    );
    cash = await f.wallet('Caisse');
  });
  tearDown(() => f.db.close());

  BigInt n(int v) => BigInt.from(v);
  Future<StatisticsReport> report() => stats.report(f.owner);
  Future<CycleStats> current() async {
    final r = await report();
    return r.cycles[r.indexOf(r.current)];
  }

  Future<void> reverse(String tx) => f.ops.cancel(
    ownerId: f.owner,
    idempotencyKey: f.key(),
    transactionId: tx,
  );

  Future<String> spend(int v, {String? category, String on = '2026-10-10'}) =>
      f.ops.recordExpense(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        walletId: cash.id,
        amount: m(v),
        occurredAt: noon(on),
        categoryId: category,
        confirmNegativeBalance: true,
      );

  Future<Map<String, String>> categories() async {
    await f.ops.ensureDefaultCategories(f.owner);
    return {
      for (final c in await f.ops.categories(f.owner))
        if (c.kind == CategoryKind.expense) c.label: c.id,
    };
  }

  test('AC-083-01 : catégories nettes des remboursements et annulations ; '
      'leur somme est la dépense nette', () async {
    final c = await categories();
    await f.income(cash, 100000, '2026-10-10');
    final food = await spend(10000, category: c['Alimentation']);
    await spend(3000, category: c['Loisirs']);
    await spend(500);
    await reverse(await spend(7000, category: c['Loisirs']));
    await f.ops.recordRefund(
      ownerId: f.owner,
      idempotencyKey: f.key(),
      expenseTransactionId: food,
      walletId: cash.id,
      amount: m(4000),
      occurredAt: noon('2026-10-10'),
    );
    await f.wallets.recordFee(
      ownerId: f.owner,
      idempotencyKey: f.key(),
      walletId: cash.id,
      fee: m(100),
      occurredAt: noon('2026-10-10'),
    );
    final s = await current();
    expect(s.byCategory[CategorySpending(c['Alimentation']!)], n(6000));
    expect(s.byCategory[CategorySpending(c['Loisirs']!)], n(3000));
    expect(s.byCategory[const UnclassifiedSpending()], n(500));
    expect(s.byCategory[const FeeSpending()], n(100));
    expect(s.expenses, n(9600));
    expect(s.essential, n(6000));
    expect(s.result, n(90400));
  });

  test('AC-084-01 : ni transfert, ni ouverture dans les revenus', () async {
    final bank = await f.wallets.createWallet(
      ownerId: f.owner,
      idempotencyKey: f.key(),
      label: 'Banque',
      type: WalletType.cash,
      opening: m(50000),
      occurredAt: noon('2026-10-10'),
    );
    await f.income(cash, 1000, '2026-10-10');
    await f.wallets.transfer(
      ownerId: f.owner,
      idempotencyKey: f.key(),
      sourceWalletId: bank.id,
      destinationWalletId: cash.id,
      amount: m(20000),
      fee: m(200),
      occurredAt: noon('2026-10-10'),
    );
    final s = await current();
    expect(s.income, n(1000));
    expect(s.openings, n(50000));
    expect(s.expenses, n(200));
    expect(s.treasuryChange, n(50800));
  });

  test('AC-085-01 : indéterminé sans revenu ; affectation, net et épargne '
      'économique distincts', () async {
    await spend(1000);
    var s = await current();
    expect(s.savingsAllocationRate, isNull);
    expect(s.savingsNetRate, isNull);
    expect(s.economicRate, isNull);
    expect(formatRate(null), 'Indéterminé');

    await f.income(cash, 10000, '2026-10-10');
    await f.expense(
      cash,
      1500,
      '2026-10-10',
      envelope: EnvelopeCode.savings,
      reason: 'Urgence fictive',
    );
    s = await current();
    expect(formatRate(s.savingsAllocationRate), '40 %');
    expect(formatRate(s.savingsNetRate), '25 %');
    expect(formatRate(s.economicRate), '75 %');
    expect(formatRate(Rate.of(n(-125), n(1000))), '−12,5 %');
    expect(Rate.of(n(1), BigInt.zero), isNull);
  });

  test('répartition alternative comptée, réaffectation interne non ; '
      'annuler le revenu remet tout à zéro', () async {
    final tx = await f.income(cash, 10000, '2026-10-10');
    final adjust = AdjustmentService(
      repo: f.store,
      ledger: SqliteAccountingLedger(f.db),
      wallets: f.wallets,
      unitOfWork: DriftUnitOfWork(f.db),
      clock: () => f.now,
    );
    await adjust.applyAlternative(
      ownerId: f.owner,
      idempotencyKey: f.key(),
      transactionId: tx,
      basisPoints: {
        f.main[EnvelopeCode.savings]!: 6000,
        f.main[EnvelopeCode.personalUsage]!: 1000,
        f.main[EnvelopeCode.personalHelp]!: 1000,
        f.main[EnvelopeCode.help]!: 1000,
        f.main[EnvelopeCode.tithe]!: 1000,
      },
    );
    await f.budget.reallocate(
      ownerId: f.owner,
      idempotencyKey: f.key(),
      walletId: cash.id,
      fromEnvelopeId: f.main[EnvelopeCode.help],
      toEnvelopeId: f.main[EnvelopeCode.savings],
      amount: m(500),
    );
    var s = await current();
    expect(formatRate(s.savingsAllocationRate), '60 %');
    expect(formatRate(s.savingsNetRate), '60 %');
    expect(s.policyVersions, [1]);
    await reverse(tx);
    s = await current();
    expect(s.income, BigInt.zero);
    expect(s.savingsFromIncome, BigInt.zero);
  });

  test('AC-088-01 : opération tardive dans le cycle suivant, cycle clôturé '
      'inchangé, report hors taux, cycle vide présent', () async {
    await f.income(cash, 10000, '2026-10-10');
    f.now = noon('2026-11-10');
    final before = (await report()).cycles;
    expect(before.map((s) => s.complete), [true, false]);
    final proposal = (await f.cycles.proposal(f.owner))!;
    await f.cycles.close(
      ownerId: f.owner,
      idempotencyKey: f.key(),
      cycleStart: proposal.cycle.start,
      sweeps: proposal.sweeps,
    );
    await spend(700, on: '2026-10-12');
    final r = await report();
    final [october, november] = r.cycles;
    expect(october.closed, isTrue);
    expect(october.expenses, BigInt.zero);
    expect(november.expenses, n(700));
    expect(november.savingsCarry > BigInt.zero, isTrue);
    expect(november.savingsAllocationRate, isNull);

    f.now = noon('2027-01-10');
    final later = await report();
    expect(later.cycles.map((s) => '${s.cycle.start}'), [
      '2026-10-09',
      '2026-11-09',
      '2026-12-09',
      '2027-01-09',
    ]);
    expect(later.cycles[2].expenses, BigInt.zero);
  });

  test('propriété AC-089-01 : sans double comptage, la somme des cycles '
      'égale la trésorerie (200 opérations aléatoires)', () async {
    final random = Random(20261215);
    final bank = await f.wallet('Banque');
    f.now = noon('2026-12-10');
    final active = <String>[];
    for (var i = 0; i < 200; i++) {
      final on = CivilDay(2026, 6, 10).addDays(random.nextInt(180));
      final v = 1 + random.nextInt(50000);
      switch (random.nextInt(5)) {
        case 0 || 1:
          active.add(await f.income(cash, v, '$on'));
        case 2:
          active.add(await spend(v, on: '$on'));
        case 3:
          await f.wallets.transfer(
            ownerId: f.owner,
            idempotencyKey: f.key(),
            sourceWalletId: cash.id,
            destinationWalletId: bank.id,
            amount: m(v),
            fee: m(1 + random.nextInt(200)),
            occurredAt: noon('$on'),
            confirmNegativeBalance: true,
          );
        case 4 when active.isNotEmpty:
          await reverse(active.removeAt(random.nextInt(active.length)));
      }
    }
    final overview = await f.budget.overview(f.owner);
    final r = await report();
    expect(
      r.cycles.fold(BigInt.zero, (t, s) => t + s.treasuryChange),
      overview.treasury.minor,
    );
    expect(r.cycles.length, greaterThan(3));
  });

  testWidgets('écran : rapport, barres, comparaison ; étroit et grands '
      'caractères sans débordement', (tester) async {
    final now = DateTime.now().toUtc();
    final h = WalletUiHarness();
    addTearDown(h.close);
    final owner = await h.service.bootstrap();
    final w = await h.service.createWallet(
      ownerId: owner,
      idempotencyKey: 'ui-stats-wallet',
      label: 'Caisse',
      type: WalletType.cash,
      occurredAt: now,
    );
    for (final (i, age) in [0, 40].indexed) {
      await h.operations.recordIncome(
        ownerId: owner,
        idempotencyKey: 'ui-stats-income-$i',
        walletId: w.id,
        amount: m(10000 * (i + 1)),
        occurredAt: now.subtract(Duration(days: age)),
      );
    }
    await h.operations.recordExpense(
      ownerId: owner,
      idempotencyKey: 'ui-stats-expense',
      walletId: w.id,
      amount: m(2500),
      occurredAt: now,
    );
    tester.view
      ..physicalSize = const Size(720, 1280)
      ..devicePixelRatio = 2;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(h.app(home: const StatisticsScreen()));
    await h.settle(tester);
    expect(find.text('Rapport du cycle'), findsOneWidget);
    expect(find.textContaining('chiffres provisoires'), findsOneWidget);
    final list = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Non classée'),
      200,
      scrollable: list,
    );
    await tester.scrollUntilVisible(
      find.textContaining('comparaison est provisoire'),
      200,
      scrollable: list,
    );
    await tester.drag(list, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
