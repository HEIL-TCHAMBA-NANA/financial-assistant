import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/accounting/infrastructure/sqlite_accounting_ledger.dart';
import 'package:financial_assistant/features/budget/application/budget_service.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/budget/infrastructure/sqlite_budget_store.dart';
import 'package:financial_assistant/features/transactions/application/operations_service.dart';
import 'package:financial_assistant/features/transactions/infrastructure/sqlite_operations_repository.dart';
import 'package:financial_assistant/features/wallets/application/wallet_service.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';
import 'package:financial_assistant/features/wallets/infrastructure/sqlite_wallet_repository.dart';

import '../../support/gen.dart';
import '../../support/schema_downgrade.dart';

const xaf = Currency.xaf;
Money m(int v) => Money(v, xaf);
final when = DateTime.utc(2026, 12, 6, 10);

/// Registre budgétaire de bout en bout (V0.2 lot 1, ADR-083) : services
/// réels sur une base SQLite en mémoire, données fictives.
final class Fixture {
  Fixture(this.db, {BudgetRegister? register}) {
    final ledger = SqliteAccountingLedger(db);
    store = SqliteBudgetStore(db);
    final reg = register ?? store;
    wallets = WalletService(
      ledger: ledger,
      budget: reg,
      repository: SqliteWalletRepository(db),
      unitOfWork: DriftUnitOfWork(db),
    );
    ops = OperationsService(
      ledger: ledger,
      budget: reg,
      wallets: wallets,
      repository: SqliteOperationsRepository(db),
      unitOfWork: DriftUnitOfWork(db),
    );
    budget = BudgetService(
      repository: store,
      ledger: ledger,
      wallets: wallets,
      unitOfWork: DriftUnitOfWork(db),
    );
  }

  final AppDatabase db;
  late final SqliteBudgetStore store;
  late final WalletService wallets;
  late final OperationsService ops;
  late final BudgetService budget;
  late String owner;
  late Map<EnvelopeCode, String> main;
  var _seq = 0;

  String key() => 'bud-key-${(_seq++).toString().padLeft(6, '0')}';

  Future<void> start() async {
    owner = await wallets.bootstrap();
    main = {
      for (final e in await budget.envelopes(owner))
        if (e.isMain) e.code: e.id,
    };
  }

  Future<Wallet> wallet(String label, [int opening = 0]) =>
      wallets.createWallet(
        ownerId: owner,
        idempotencyKey: key(),
        label: label,
        type: WalletType.cash,
        occurredAt: when,
        opening: opening > 0 ? m(opening) : null,
      );

  /// Positions d'un portefeuille par code d'enveloppe (ou libellé de
  /// sous-enveloppe) ; « UNASSIGNED » pour la position non affectée.
  Future<Map<String, int>> positions(Wallet w) async {
    final envelopes = {
      for (final e in await budget.envelopes(owner))
        e.id: e.isMain ? e.code.code : e.label,
    };
    return {
      for (final p in await store.positions(owner))
        if (p.walletId == w.id)
          envelopes[p.envelopeId] ?? 'UNASSIGNED': p.minor.toInt(),
    };
  }

  Future<void> expectConsistent() async {
    final o = await budget.overview(owner);
    expect(o.inconsistentWallets, isEmpty);
  }

  Future<int> movementCount() async =>
      (await db
              .customSelect('SELECT count(*) AS n FROM budget_movements')
              .getSingle())
          .read<int>('n');
}

Future<Fixture> fixture() async {
  final f = Fixture(AppDatabase.inMemory());
  addTearDown(f.db.close);
  await f.start();
  return f;
}

/// Registre qui échoue sur commande, pour vérifier l'atomicité (INV-014).
final class _FailingRegister implements BudgetRegister {
  _FailingRegister(this._inner);

  final BudgetRegister _inner;
  bool fail = false;

  @override
  Future<void> ensureDefaults(String ownerId) => _inner.ensureDefaults(ownerId);

  @override
  Future<List<Envelope>> envelopes(String ownerId) => _inner.envelopes(ownerId);

  @override
  Future<BudgetRule?> ruleOf(String ownerId, String transactionId) =>
      _inner.ruleOf(ownerId, transactionId);

  @override
  Future<void> recordTransaction({
    required String ownerId,
    required String transactionId,
    required BudgetRule rule,
    String? derogationReason,
  }) async {
    await _inner.recordTransaction(
      ownerId: ownerId,
      transactionId: transactionId,
      rule: rule,
      derogationReason: derogationReason,
    );
    if (fail) throw StateError('échec simulé du registre budgétaire');
  }

  @override
  Future<void> recordReversal({
    required String ownerId,
    required String reversalTransactionId,
    required String originalTransactionId,
  }) async {
    await _inner.recordReversal(
      ownerId: ownerId,
      reversalTransactionId: reversalTransactionId,
      originalTransactionId: originalTransactionId,
    );
    if (fail) throw StateError('échec simulé du registre budgétaire');
  }
}

void main() {
  group('valeurs par défaut', () {
    test('5 enveloppes, 5 sous-enveloppes de Savings, politique v1 '
        '4000/3000/1000/1000/1000 au plus forts restes', () async {
      final f = await fixture();
      final envelopes = await f.budget.envelopes(f.owner);
      expect(
        envelopes.where((e) => e.isMain).map((e) => e.code),
        EnvelopeCode.main,
      );
      // Ordre d'affichage : sous-enveloppes juste après Savings.
      expect(envelopes[0].code, EnvelopeCode.savings);
      expect(envelopes.skip(1).take(5).every((e) => !e.isMain), isTrue);
      expect(
        envelopes.where((e) => !e.isMain).map((e) => e.label),
        defaultSavingsSubEnvelopes,
      );
      final savings = f.main[EnvelopeCode.savings];
      expect(
        envelopes.where((e) => !e.isMain).every((e) => e.parentId == savings),
        isTrue,
      );
      final p = (await f.budget.activePolicy(f.owner))!;
      expect(p.version, 1);
      expect(p.rounding, RoundingMode.largestRemainder);
      expect(p.rules.map((r) => r.basisPoints), [4000, 3000, 1000, 1000, 1000]);
      // Idempotent.
      await f.wallets.bootstrap();
      expect(await f.budget.envelopes(f.owner), hasLength(10));
    });
  });

  group('affectation des opérations', () {
    test('ouverture → position non affectée (ADR-027)', () async {
      final f = await fixture();
      final cash = await f.wallet('Espèces', 50000);
      expect(await f.positions(cash), {'UNASSIGNED': 50000});
      await f.expectConsistent();
    });

    test('revenu libre 60 000 → 24 000 / 18 000 / 6 000 / 6 000 / 6 000 '
        '(AC-044-01)', () async {
      final f = await fixture();
      final cash = await f.wallet('Espèces');
      await f.ops.recordIncome(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        walletId: cash.id,
        amount: m(60000),
        occurredAt: when,
      );
      expect(await f.positions(cash), {
        'SAVINGS': 24000,
        'PERSONAL_USAGE': 18000,
        'PERSONAL_HELP': 6000,
        'HELP': 6000,
        'TITHE': 6000,
      });
      await f.expectConsistent();
    });

    test(
      'revenu 537 : plus forts restes, ordre stable, somme exacte',
      () async {
        final f = await fixture();
        final cash = await f.wallet('Espèces');
        await f.ops.recordIncome(
          ownerId: f.owner,
          idempotencyKey: f.key(),
          walletId: cash.id,
          amount: m(537),
          occurredAt: when,
        );
        expect(await f.positions(cash), {
          'SAVINGS': 215,
          'PERSONAL_USAGE': 161,
          'PERSONAL_HELP': 54,
          'HELP': 54,
          'TITHE': 53,
        });
      },
    );

    test(
      'revenu affecté → entièrement à l\'enveloppe désignée (RM-012)',
      () async {
        final f = await fixture();
        final cash = await f.wallet('Espèces');
        await f.ops.recordIncome(
          ownerId: f.owner,
          idempotencyKey: f.key(),
          walletId: cash.id,
          amount: m(10000),
          occurredAt: when,
          earmarkedEnvelopeId: f.main[EnvelopeCode.help],
        );
        expect(await f.positions(cash), {'HELP': 10000});
      },
    );

    test('dépense : Personal Usage par défaut, frais sur la même enveloppe ; '
        'remboursement → enveloppe d\'origine', () async {
      final f = await fixture();
      final cash = await f.wallet('Espèces', 20000);
      final expense = await f.ops.recordExpense(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        walletId: cash.id,
        amount: m(3000),
        fee: m(100),
        occurredAt: when,
      );
      expect(await f.positions(cash), {
        'UNASSIGNED': 20000,
        'PERSONAL_USAGE': -3100,
      });
      await f.ops.recordExpense(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        walletId: cash.id,
        amount: m(500),
        occurredAt: when,
        envelopeId: f.main[EnvelopeCode.tithe],
      );
      await f.ops.recordRefund(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        expenseTransactionId: expense,
        walletId: cash.id,
        amount: m(1000),
        occurredAt: when,
      );
      expect(await f.positions(cash), {
        'UNASSIGNED': 20000,
        'PERSONAL_USAGE': -2100,
        'TITHE': -500,
      });
      await f.expectConsistent();
    });

    test('transfert avec frais : même enveloppe des deux côtés, frais à la '
        'source', () async {
      final f = await fixture();
      final cash = await f.wallet('Espèces');
      final momo = await f.wallet('Mobile Money');
      await f.ops.recordIncome(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        walletId: cash.id,
        amount: m(10000),
        occurredAt: when,
      );
      await f.wallets.transfer(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        sourceWalletId: cash.id,
        destinationWalletId: momo.id,
        amount: m(2000),
        fee: m(50),
        occurredAt: when,
        envelopeId: f.main[EnvelopeCode.savings],
        feeEnvelopeId: f.main[EnvelopeCode.personalUsage],
      );
      expect(await f.positions(cash), {
        'SAVINGS': 2000,
        'PERSONAL_USAGE': 2950,
        'PERSONAL_HELP': 1000,
        'HELP': 1000,
        'TITHE': 1000,
      });
      expect(await f.positions(momo), {'SAVINGS': 2000});
      // Frais déduits à la destination : la source perd le montant, la
      // destination reçoit montant − frais ; les frais sont imputés à la
      // source (enveloppe des frais).
      await f.wallets.transfer(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        sourceWalletId: momo.id,
        destinationWalletId: cash.id,
        amount: m(1000),
        fee: m(100),
        feeMode: TransferFeeMode.deductedAtDestination,
        occurredAt: when,
        envelopeId: f.main[EnvelopeCode.savings],
        // Frais pris sur Savings : sortie de Savings (D-4).
        derogationReason: 'Frais de transfert',
      );
      expect(await f.positions(momo), {'SAVINGS': 1000});
      expect((await f.positions(cash))['SAVINGS'], 2900);
      await f.expectConsistent();
    });

    test('frais isolés et ajustement de rapprochement (H-2, H-5)', () async {
      final f = await fixture();
      final cash = await f.wallet('Espèces', 1000);
      await f.wallets.recordFee(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        walletId: cash.id,
        fee: m(100),
        occurredAt: when,
      );
      final r = await f.wallets.checkBalance(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        walletId: cash.id,
        observed: m(850),
      );
      await f.wallets.adjustBalance(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        reconciliationId: r.id,
        reason: AdjustmentReason.countingError,
        causeReviewed: true,
        confirmed: true,
      );
      expect(await f.positions(cash), {
        'UNASSIGNED': 950,
        'PERSONAL_USAGE': -100,
      });
      await f.expectConsistent();
    });

    test('annulation : lignes exactement inverses (INV-031)', () async {
      final f = await fixture();
      final cash = await f.wallet('Espèces');
      final income = await f.ops.recordIncome(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        walletId: cash.id,
        amount: m(537),
        occurredAt: when,
      );
      await f.ops.cancel(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        transactionId: income,
      );
      expect(await f.positions(cash), isEmpty);
      await f.expectConsistent();
    });

    test('correction d\'une dépense : enveloppe d\'origine conservée, ou '
        'nouvelle enveloppe choisie', () async {
      final f = await fixture();
      final cash = await f.wallet('Espèces', 10000);
      final e = await f.ops.recordExpense(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        walletId: cash.id,
        amount: m(1000),
        occurredAt: when,
        envelopeId: f.main[EnvelopeCode.help],
      );
      final corrected = await f.ops.correct(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        transactionId: e,
        walletId: cash.id,
        amount: m(1200),
        occurredAt: when,
      );
      expect(await f.positions(cash), {'UNASSIGNED': 10000, 'HELP': -1200});
      await f.ops.correct(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        transactionId: corrected,
        walletId: cash.id,
        amount: m(1200),
        occurredAt: when,
        envelopeId: f.main[EnvelopeCode.tithe],
      );
      expect(await f.positions(cash), {'UNASSIGNED': 10000, 'TITHE': -1200});
      await f.expectConsistent();
    });

    test(
      'contre-passation d\'une ouverture : position non affectée annulée',
      () async {
        final f = await fixture();
        final cash = await f.wallet('Espèces', 7000);
        await f.wallets.reverseOpening(
          ownerId: f.owner,
          idempotencyKey: f.key(),
          walletId: cash.id,
          occurredAt: when,
        );
        expect(await f.positions(cash), isEmpty);
      },
    );
  });

  group('atomicité et idempotence', () {
    test(
      'échec du registre budgétaire → aucune écriture comptable (INV-014)',
      () async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        final failing = _FailingRegister(SqliteBudgetStore(db));
        final f = Fixture(db, register: failing);
        await f.start();
        final cash = await f.wallet('Espèces', 1000);
        final before = await f.wallets.balance(cash);
        final movements = await f.movementCount();
        failing.fail = true;
        await expectLater(
          f.ops.recordIncome(
            ownerId: f.owner,
            idempotencyKey: f.key(),
            walletId: cash.id,
            amount: m(5000),
            occurredAt: when,
          ),
          throwsA(isA<StateError>()),
        );
        await expectLater(
          f.wallets.recordFee(
            ownerId: f.owner,
            idempotencyKey: f.key(),
            walletId: cash.id,
            fee: m(10),
            occurredAt: when,
          ),
          throwsA(isA<StateError>()),
        );
        expect(await f.wallets.balance(cash), before);
        expect(await f.movementCount(), movements);
        final tx = await db
            .customSelect(
              "SELECT count(*) AS n FROM transactions "
              "WHERE kind IN ('INCOME', 'FEE')",
            )
            .getSingle();
        expect(tx.read<int>('n'), 0);
      },
    );

    test('enveloppe inconnue ou archivée → refus, rien n\'est écrit', () async {
      final f = await fixture();
      final cash = await f.wallet('Espèces', 1000);
      final sub = (await f.budget.envelopes(f.owner))
          .firstWhere((e) => !e.isMain);
      await f.budget.archiveSubEnvelope(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        envelopeId: sub.id,
      );
      for (final id in [sub.id, '00000000-0000-4000-8000-000000000000']) {
        await expectLater(
          f.ops.recordExpense(
            ownerId: f.owner,
            idempotencyKey: f.key(),
            walletId: cash.id,
            amount: m(10),
            occurredAt: when,
            envelopeId: id,
          ),
          throwsA(isA<BudgetException>()),
        );
      }
      expect(await f.wallets.balance(cash), m(1000));
      await f.expectConsistent();
    });

    test('rejeu : aucun mouvement supplémentaire ; autre enveloppe pour la '
        'même clé → conflit', () async {
      final f = await fixture();
      final a = await f.wallet('A', 5000);
      final b = await f.wallet('B');
      final k = f.key();
      Future<void> send(String? envelope) => f.wallets.transfer(
        ownerId: f.owner,
        idempotencyKey: k,
        sourceWalletId: a.id,
        destinationWalletId: b.id,
        amount: m(1000),
        occurredAt: when,
        envelopeId: envelope,
        confirmNegativeBalance: true,
      );
      await send(null);
      final n = await f.movementCount();
      await send(null);
      expect(await f.movementCount(), n);
      await expectLater(
        send(f.main[EnvelopeCode.savings]),
        throwsA(
          isA<BudgetException>().having(
            (e) => e.code,
            'code',
            BudgetErrorCode.ruleMismatch,
          ),
        ),
      );
      expect(await f.movementCount(), n);
    });

    test('historique en ajout seul : lignes et mouvements immuables', () async {
      final f = await fixture();
      await f.wallet('Espèces', 1000);
      await expectLater(
        f.db.customStatement('UPDATE budget_lines SET amount_minor = 1'),
        throwsA(anything),
      );
      await expectLater(
        f.db.customStatement('DELETE FROM budget_movements'),
        throwsA(anything),
      );
    });
  });

  group('réaffectation et politique', () {
    test('initialisation des affectations depuis la position non affectée '
        '(US-148) ; déficit affiché, jamais compensé', () async {
      final f = await fixture();
      final cash = await f.wallet('Espèces', 50000);
      await f.budget.reallocate(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        walletId: cash.id,
        fromEnvelopeId: null,
        toEnvelopeId: f.main[EnvelopeCode.savings],
        amount: m(30000),
      );
      await f.budget.reallocate(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        walletId: cash.id,
        fromEnvelopeId: f.main[EnvelopeCode.help],
        toEnvelopeId: f.main[EnvelopeCode.tithe],
        amount: m(500),
      );
      expect(await f.positions(cash), {
        'UNASSIGNED': 20000,
        'SAVINGS': 30000,
        'HELP': -500,
        'TITHE': 500,
      });
      final o = await f.budget.overview(f.owner);
      expect(
        o.envelopes
            .firstWhere((b) => b.envelope.code == EnvelopeCode.help)
            .isDeficit,
        isTrue,
      );
      await f.expectConsistent();
    });

    test('Savings = position propre + sous-enveloppes (RM-018)', () async {
      final f = await fixture();
      final cash = await f.wallet('Espèces', 10000);
      final urgence = (await f.budget.envelopes(f.owner))
          .firstWhere((e) => e.label == 'Urgence');
      await f.budget.reallocate(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        walletId: cash.id,
        fromEnvelopeId: null,
        toEnvelopeId: f.main[EnvelopeCode.savings],
        amount: m(4000),
      );
      await f.budget.reallocate(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        walletId: cash.id,
        fromEnvelopeId: f.main[EnvelopeCode.savings],
        toEnvelopeId: urgence.id,
        amount: m(1500),
      );
      final o = await f.budget.overview(f.owner);
      expect(o.savingsTotal.minor, BigInt.from(4000));
      // Archivage refusé tant que la position n'est pas nulle.
      await expectLater(
        f.budget.archiveSubEnvelope(
          ownerId: f.owner,
          idempotencyKey: f.key(),
          envelopeId: urgence.id,
        ),
        throwsA(
          isA<BudgetException>().having(
            (e) => e.code,
            'code',
            BudgetErrorCode.envelopeNotEmpty,
          ),
        ),
      );
    });

    test(
      'nouvelle version de politique : non rétroactive (RM-020, INV-019)',
      () async {
        final f = await fixture();
        final cash = await f.wallet('Espèces');
        await f.ops.recordIncome(
          ownerId: f.owner,
          idempotencyKey: f.key(),
          walletId: cash.id,
          amount: m(10000),
          occurredAt: when,
        );
        await f.budget.changePolicy(
          ownerId: f.owner,
          idempotencyKey: f.key(),
          basisPoints: {
            f.main[EnvelopeCode.savings]!: 5000,
            f.main[EnvelopeCode.personalUsage]!: 2000,
            f.main[EnvelopeCode.personalHelp]!: 1000,
            f.main[EnvelopeCode.help]!: 1000,
            f.main[EnvelopeCode.tithe]!: 1000,
          },
        );
        await f.ops.recordIncome(
          ownerId: f.owner,
          idempotencyKey: f.key(),
          walletId: cash.id,
          amount: m(10000),
          occurredAt: when,
        );
        expect(await f.positions(cash), {
          'SAVINGS': 4000 + 5000,
          'PERSONAL_USAGE': 3000 + 2000,
          'PERSONAL_HELP': 2000,
          'HELP': 2000,
          'TITHE': 2000,
        });
        final versions = await f.budget.policies(f.owner);
        expect(versions.map((p) => p.version), [2, 1]);
        final used = await f.db
            .customSelect(
              'SELECT p.version FROM budget_movements m '
              'JOIN allocation_policies p ON p.id = m.policy_id '
              'ORDER BY m.rowid',
            )
            .get();
        expect(used.map((r) => r.read<int>('version')), [1, 2]);
        // Politique figée : aucune règle modifiable après coup.
        await expectLater(
          f.db.customStatement('UPDATE allocation_rules SET basis_points = 0'),
          throwsA(anything),
        );
      },
    );

    test(
      'politique invalide (total ≠ 10 000, enveloppe manquante) refusée',
      () async {
        final f = await fixture();
        for (final bps in [
          {f.main[EnvelopeCode.savings]!: 10000},
          {for (final id in f.main.values) id: 2001},
        ]) {
          await expectLater(
            f.budget.changePolicy(
              ownerId: f.owner,
              idempotencyKey: f.key(),
              basisPoints: bps,
            ),
            throwsA(isA<BudgetException>()),
          );
        }
        expect((await f.budget.activePolicy(f.owner))!.version, 1);
      },
    );

    test('compensation cumulative (expérimentale, US-144) : écart par '
        'enveloppe < 1 FCFA sur 200 revenus', () async {
      final f = await fixture();
      final cash = await f.wallet('Espèces');
      await f.budget.changePolicy(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        basisPoints: {
          for (final c in EnvelopeCode.main) f.main[c]!: c.defaultBasisPoints,
        },
        rounding: RoundingMode.carryRemainders,
      );
      final random = Random(propertySeed);
      var total = 0;
      for (var i = 0; i < 200; i++) {
        final amount = 1 + random.nextInt(999);
        total += amount;
        await f.ops.recordIncome(
          ownerId: f.owner,
          idempotencyKey: f.key(),
          walletId: cash.id,
          amount: m(amount),
          occurredAt: when,
        );
      }
      final p = await f.positions(cash);
      for (final c in EnvelopeCode.main) {
        final exact = total * c.defaultBasisPoints / 10000;
        expect((p[c.code]! - exact).abs(), lessThan(1), reason: c.code);
      }
      await f.expectConsistent();
    });
  });

  group('propriétés', () {
    test('somme des positions = solde de chaque portefeuille après toute '
        'suite d\'opérations (graine $propertySeed)', () async {
      final random = Random(propertySeed);
      for (var run = 0; run < 6; run++) {
        final f = Fixture(AppDatabase.inMemory());
        try {
          await f.start();
          final ws = [
            await f.wallet('A', random.nextInt(100000)),
            await f.wallet('B', random.nextInt(100000)),
            await f.wallet('C'),
          ];
          final envelopes = [null, ...f.main.values];
          final recorded = <String>[];
          for (var i = 0; i < 40; i++) {
            final w = ws[random.nextInt(ws.length)];
            final env = envelopes[random.nextInt(envelopes.length)];
            final amount = m(1 + random.nextInt(20000));
            switch (random.nextInt(7)) {
              case 0:
                recorded.add(
                  await f.ops.recordIncome(
                    ownerId: f.owner,
                    idempotencyKey: f.key(),
                    walletId: w.id,
                    amount: amount,
                    occurredAt: when,
                    earmarkedEnvelopeId: random.nextBool() ? null : env,
                  ),
                );
              case 1:
                recorded.add(
                  await f.ops.recordExpense(
                    ownerId: f.owner,
                    idempotencyKey: f.key(),
                    walletId: w.id,
                    amount: amount,
                    fee: random.nextBool() ? m(random.nextInt(200)) : null,
                    occurredAt: when,
                    envelopeId: env,
                    confirmNegativeBalance: true,
                    derogationReason: 'propriété',
                  ),
                );
              case 2:
                final other = ws.firstWhere((x) => x.id != w.id);
                await f.wallets.transfer(
                  ownerId: f.owner,
                  idempotencyKey: f.key(),
                  sourceWalletId: w.id,
                  destinationWalletId: other.id,
                  amount: amount,
                  fee: m(random.nextInt(100)),
                  feeMode: random.nextBool()
                      ? TransferFeeMode.addedAtSource
                      : TransferFeeMode.deductedAtDestination,
                  occurredAt: when,
                  envelopeId: env,
                  confirmNegativeBalance: true,
                  derogationReason: 'propriété',
                );
              case 3:
                await f.wallets.recordFee(
                  ownerId: f.owner,
                  idempotencyKey: f.key(),
                  walletId: w.id,
                  fee: m(1 + random.nextInt(500)),
                  occurredAt: when,
                  envelopeId: env,
                  confirmNegativeBalance: true,
                  derogationReason: 'propriété',
                );
              case 4:
                if (recorded.isEmpty) break;
                final tx = recorded.removeAt(random.nextInt(recorded.length));
                await f.ops.cancel(
                  ownerId: f.owner,
                  idempotencyKey: f.key(),
                  transactionId: tx,
                );
              case 5:
                await f.budget.reallocate(
                  ownerId: f.owner,
                  idempotencyKey: f.key(),
                  walletId: w.id,
                  fromEnvelopeId: null,
                  toEnvelopeId: f.main.values.first,
                  amount: amount,
                );
              case 6:
                await f.wallets.bootstrap();
            }
          }
          final o = await f.budget.overview(f.owner);
          expect(o.inconsistentWallets, isEmpty, reason: 'run $run');
          // Chaque répartition par politique conserve exactement le revenu.
          final bad = await f.db.customSelect('''
            SELECT m.id FROM budget_movements m
            JOIN budget_lines l ON l.movement_id = m.id
            WHERE m.kind = 'REALLOCATION'
            GROUP BY m.id HAVING sum(l.amount_minor) <> 0''').get();
          expect(bad, isEmpty);
        } finally {
          await f.db.close();
        }
      }
    });
  });

  group('migration v5 → v6 avec données (fictives)', () {
    test('solde existant de chaque portefeuille → position non affectée ; '
        'aucune affectation inventée', () async {
      final dir = Directory.systemTemp.createTempSync('fa_budget_v6_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/app.sqlite');
      final db = AppDatabase(NativeDatabase(file));
      final f = Fixture(db);
      await f.start();
      final cash = await f.wallet('Espèces', 12000);
      final momo = await f.wallet('Mobile Money', 3000);
      await f.ops.recordExpense(
        ownerId: f.owner,
        idempotencyKey: f.key(),
        walletId: cash.id,
        amount: m(2000),
        occurredAt: when,
      );
      final empty = await f.wallet('Vide');
      // Retour à une base v5 (registre budgétaire retiré), données
      // comptables intactes, puis migration réelle à la réouverture.
      await downgradeSchema(db, 5);
      await db.close();

      final migrated = Fixture(AppDatabase(NativeDatabase(file)));
      addTearDown(migrated.db.close);
      migrated._seq = 100000;
      await migrated.start();
      expect(await migrated.positions(cash), {'UNASSIGNED': 10000});
      expect(await migrated.positions(momo), {'UNASSIGNED': 3000});
      expect(await migrated.positions(empty), isEmpty);
      final init = await migrated.db
          .customSelect(
            "SELECT count(*) AS n FROM budget_movements "
            "WHERE kind = 'MIGRATION_INIT'",
          )
          .getSingle();
      expect(init.read<int>('n'), 2);
      await migrated.expectConsistent();
      // Les opérations suivantes s'ajoutent normalement.
      await migrated.ops.recordIncome(
        ownerId: migrated.owner,
        idempotencyKey: migrated.key(),
        walletId: momo.id,
        amount: m(1000),
        occurredAt: when,
      );
      expect((await migrated.positions(momo))['SAVINGS'], 400);
      await migrated.expectConsistent();
    });
  });
}
