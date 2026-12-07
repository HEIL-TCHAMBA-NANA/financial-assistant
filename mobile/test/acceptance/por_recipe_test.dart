import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/cycle_ledger.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

import '../support/wallet_ui_harness.dart';

/// Rejoue les parties H, F et E de la recette générale
/// (`docs/MANUAL_TESTS_V0.2.1.md`) par les services, pour garantir que les
/// valeurs attendues données au propriétaire sont exactes. Le test sur
/// téléphone reste à faire : ce test ne le remplace pas.
void main() {
  test('recette V0.2.1, parties H, F et E : valeurs attendues', () async {
    // Jour de la recette : aujourd'hui (le registre refuse les dates
    // futures) ; P : trois jours après le début du cycle précédent.
    // Horloge réelle, comme dans l'application : le registre comptable
    // horodate avec elle, et une horloge figée ferait paraître « tardives »
    // des lignes saisies avant la clôture.
    final now = DateTime.now().toUtc();
    final h = WalletUiHarness(clock: () => DateTime.now().toUtc());
    addTearDown(h.close);
    Money m(int v) => Money(v, Currency.xaf);
    final calendar = CycleCalendar([CycleCalendar.defaultSetting]);
    final currentCycle = calendar.cycleOf(h.cycles.today());
    final previousCycle = calendar.previous(currentCycle);
    DateTime p(int plusDays) {
      final d = previousCycle.start.addDays(3 + plusDays);
      return DateTime.utc(d.year, d.month, d.day, 11);
    }

    var n = 0;
    String k() => 'recipe-key-${(n++).toString().padLeft(4, '0')}';

    final o = await h.service.bootstrap();
    Future<Wallet> wallet(String label, WalletType t, int opening) =>
        h.service.createWallet(
          ownerId: o,
          idempotencyKey: k(),
          label: label,
          type: t,
          occurredAt: now,
          opening: opening == 0 ? null : m(opening),
        );
    final caisse = await wallet('Caisse test', WalletType.cash, 50000);
    final momo = await wallet('MoMo test', WalletType.mobileMoney, 0);
    final banque = await wallet('Banque test', WalletType.bankAccount, 200000);
    final all = await h.budget.envelopes(o);
    final e = {
      for (final x in all)
        if (x.isMain) x.code: x.id,
    };
    final urgence = all.firstWhere((x) => x.label == 'Urgence').id;

    Future<void> dashboard(
      int available,
      int savings,
      int tithe,
      int unassigned,
      int treasury,
    ) async {
      final v = await h.budget.overview(o);
      expect(
        [
          v.available.minor,
          v.savingsTotal.minor,
          v.tithe.minor,
          v.unassignedTotal.minor,
          v.treasury.minor,
        ],
        [
          for (final x in [available, savings, tithe, unassigned, treasury])
            BigInt.from(x),
        ],
      );
      expect(v.inconsistentWallets, isEmpty);
    }

    Future<int> total(EnvelopeCode c) async =>
        (await h.budget.overview(o)).envelopes
            .firstWhere((b) => b.envelope.code == c)
            .total
            .minor
            .toInt();

    // H1
    await dashboard(0, 0, 0, 250000, 250000);
    // F1 à F4
    await h.operations.recordIncome(
      ownerId: o,
      idempotencyKey: k(),
      walletId: momo.id,
      amount: m(100000),
      occurredAt: p(0),
    );
    await h.operations.recordExpense(
      ownerId: o,
      idempotencyKey: k(),
      walletId: momo.id,
      amount: m(5000),
      occurredAt: p(1),
    );
    await h.operations.recordExpense(
      ownerId: o,
      idempotencyKey: k(),
      walletId: momo.id,
      amount: m(12000),
      occurredAt: p(1),
      envelopeId: e[EnvelopeCode.help],
    );
    expect(await total(EnvelopeCode.help), -2000);
    await dashboard(33000, 40000, 10000, 250000, 333000);
    // F5 à F8
    final proposal = (await h.cycles.proposal(o))!;
    expect(proposal.cycle, previousCycle);
    expect(
      {for (final s in proposal.sweeps) s.envelopeId: s.amountMinor},
      {
        e[EnvelopeCode.personalUsage]: 25000,
        e[EnvelopeCode.personalHelp]: 10000,
      },
    );
    expect(proposal.deficits, [e[EnvelopeCode.help]]);
    await expectLater(
      h.cycles.close(
        ownerId: o,
        idempotencyKey: k(),
        cycleStart: proposal.cycle.start,
        sweeps: [
          (
            walletId: momo.id,
            envelopeId: e[EnvelopeCode.personalUsage]!,
            amountMinor: 30000,
          ),
        ],
      ),
      throwsA(isA<BudgetException>()),
    );
    await h.cycles.close(
      ownerId: o,
      idempotencyKey: k(),
      cycleStart: proposal.cycle.start,
      sweeps: [
        (
          walletId: momo.id,
          envelopeId: e[EnvelopeCode.personalUsage]!,
          amountMinor: 20000,
        ),
        (
          walletId: momo.id,
          envelopeId: e[EnvelopeCode.personalHelp]!,
          amountMinor: 10000,
        ),
      ],
      overrunCauses: {e[EnvelopeCode.help]!: OverrunCause.urgency},
    );
    await dashboard(3000, 70000, 10000, 250000, 333000);
    // F9
    final closure = (await h.cycles.closures(o)).single;
    final pu = closure.lines.firstWhere(
      (l) => l.envelopeId == e[EnvelopeCode.personalUsage],
    );
    expect([
      pu.opening,
      pu.inflows,
      pu.outflows,
      pu.toSavings,
      pu.retained,
    ], [0, 30000, 5000, 20000, 5000].map(BigInt.from).toList());
    // F10 : opération tardive
    await h.operations.recordExpense(
      ownerId: o,
      idempotencyKey: k(),
      walletId: momo.id,
      amount: m(1000),
      occurredAt: p(3),
    );
    final current = await h.cycles.report(o);
    expect({for (final f in current.late) f.movementId}, hasLength(1));
    final closed = await h.cycles.report(o, cycle: closure.cycle);
    expect(
      closed.closure!.lines
          .firstWhere((l) => l.envelopeId == e[EnvelopeCode.personalUsage])
          .outflows,
      BigInt.from(5000),
    );
    expect(
      closed.revised![e[EnvelopeCode.personalUsage]]!.outflows,
      BigInt.from(6000),
    );
    // F11, F12 : dîme
    expect(current.titheReminder, isTrue);
    await h.operations.recordExpense(
      ownerId: o,
      idempotencyKey: k(),
      walletId: momo.id,
      amount: m(10000),
      occurredAt: now,
      envelopeId: e[EnvelopeCode.tithe],
    );
    expect((await h.cycles.report(o)).titheReminder, isFalse);
    // F13, F14 : dérogation
    Future<void> outOfSavings({String? reason}) => h.budget.reallocate(
      ownerId: o,
      idempotencyKey: k(),
      walletId: momo.id,
      fromEnvelopeId: e[EnvelopeCode.savings],
      toEnvelopeId: e[EnvelopeCode.personalUsage],
      amount: m(3000),
      derogationReason: reason,
    );
    await expectLater(outOfSavings(), throwsA(isA<BudgetException>()));
    await outOfSavings(reason: 'Test dérogation');
    // F15 : transfert dans Savings, sans dérogation
    await h.service.transfer(
      ownerId: o,
      idempotencyKey: k(),
      sourceWalletId: momo.id,
      destinationWalletId: caisse.id,
      amount: m(1000),
      occurredAt: now,
      envelopeId: e[EnvelopeCode.savings],
    );
    // F16 : dépense sur Savings, justifiée
    await h.operations.recordExpense(
      ownerId: o,
      idempotencyKey: k(),
      walletId: caisse.id,
      amount: m(500),
      occurredAt: now,
      envelopeId: e[EnvelopeCode.savings],
      derogationReason: 'Test dépense Savings',
    );
    expect(await h.cycles.derogations(o), hasLength(2));
    // F17
    await expectLater(
      h.cycles.changeStartDay(ownerId: o, idempotencyKey: k(), startDay: 29),
      throwsA(isA<BudgetException>()),
    );
    expect(
      await h.cycles.changeStartDay(
        ownerId: o,
        idempotencyKey: k(),
        startDay: 15,
      ),
      calendar.next(currentCycle).start,
    );
    await expectLater(
      h.cycles.changeStartDay(ownerId: o, idempotencyKey: k(), startDay: 20),
      throwsA(isA<BudgetException>()),
    );
    // F18
    await dashboard(5000, 66500, 0, 250000, 321500);

    // E1
    expect(await total(EnvelopeCode.personalUsage), 7000);
    expect(await total(EnvelopeCode.help), -2000);
    // E2, E3
    Map<String, int> policy(int savings, int pu) => {
      e[EnvelopeCode.savings]!: savings,
      e[EnvelopeCode.personalUsage]!: pu,
      e[EnvelopeCode.personalHelp]!: 1000,
      e[EnvelopeCode.help]!: 1000,
      e[EnvelopeCode.tithe]!: 1000,
    };
    await expectLater(
      h.budget.changePolicy(
        ownerId: o,
        idempotencyKey: k(),
        basisPoints: policy(5000, 3000),
      ),
      throwsA(isA<BudgetException>()),
    );
    await h.budget.changePolicy(
      ownerId: o,
      idempotencyKey: k(),
      basisPoints: policy(5000, 2000),
    );
    // E4, E5
    await h.operations.recordIncome(
      ownerId: o,
      idempotencyKey: k(),
      walletId: banque.id,
      amount: m(10000),
      occurredAt: now,
    );
    await h.operations.recordIncome(
      ownerId: o,
      idempotencyKey: k(),
      walletId: caisse.id,
      amount: m(3000),
      occurredAt: now,
      earmarkedEnvelopeId: e[EnvelopeCode.help],
    );
    // E6, E7
    await h.budget.reallocate(
      ownerId: o,
      idempotencyKey: k(),
      walletId: banque.id,
      fromEnvelopeId: null,
      toEnvelopeId: urgence,
      amount: m(50000),
    );
    expect(
      (await h.budget.overview(o)).savingsTotal.minor,
      BigInt.from(121500),
    );
    await h.budget.reallocate(
      ownerId: o,
      idempotencyKey: k(),
      walletId: banque.id,
      fromEnvelopeId: urgence,
      toEnvelopeId: e[EnvelopeCode.savings],
      amount: m(10000),
    );
    expect(await h.cycles.derogations(o), hasLength(2));
    // E9
    await dashboard(12000, 121500, 1000, 200000, 334500);
  });
}
