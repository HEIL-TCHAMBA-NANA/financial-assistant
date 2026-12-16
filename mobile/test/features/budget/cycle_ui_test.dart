import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

import '../../support/wallet_ui_harness.dart';

/// Parcours d'interface de V0.2 lot 2 (cycle, clôture, dérogation Savings)
/// sur l'application complète et une base réelle en mémoire. Horloge fixée,
/// données fictives uniquement.
void main() {
  late WalletUiHarness h;
  late String owner;
  late Wallet cash;
  late Map<EnvelopeCode, String> ids;
  var now = DateTime.utc(2026, 11, 20, 10);
  var seq = 0;
  String key() => 'ui-cycle-${seq++}-key';

  setUp(() async {
    now = DateTime.utc(2026, 11, 20, 10);
    h = WalletUiHarness(clock: () => now);
    owner = await h.service.bootstrap();
    cash = await h.service.createWallet(
      ownerId: owner,
      idempotencyKey: key(),
      label: 'Caisse',
      type: WalletType.cash,
      occurredAt: DateTime.utc(2026, 11, 15, 10),
      opening: Money(20000, Currency.xaf),
    );
    ids = {
      for (final e in await h.budget.envelopes(owner))
        if (e.isMain) e.code: e.id,
    };
  });
  tearDown(() => h.close());

  Future<Map<EnvelopeCode, int>> totals() async {
    final o = await h.budget.overview(owner);
    return {
      for (final b in o.envelopes)
        if (b.envelope.isMain) b.envelope.code: b.total.minor.toInt(),
    };
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await h.settle(tester);
  }

  Future<void> openTab(WidgetTester tester, String tab) async {
    WalletUiHarness.phoneSize(tester);
    await tester.pumpWidget(h.app());
    await h.settle(tester);
    if (tab == 'Enveloppes') {
      await tester.tap(find.byKey(const Key('tab-planning')));
      await h.settle(tester);
    }
    await tester.tap(find.text(tab).last);
    await h.settle(tester);
  }

  testWidgets('clôture : reste proposé vers Savings, part conservée, déficit '
      'qualifié, bilan figé', (tester) async {
    // Cycle du 9 nov. au 8 déc. 2026 : Personal Usage reçoit 8 000,
    // Help dépense 3 000 sans fonds (déficit).
    await tester.runAsync(() async {
      await h.budget.reallocate(
        ownerId: owner,
        idempotencyKey: key(),
        walletId: cash.id,
        fromEnvelopeId: null,
        toEnvelopeId: ids[EnvelopeCode.personalUsage],
        amount: Money(8000, Currency.xaf),
      );
      await h.operations.recordExpense(
        ownerId: owner,
        idempotencyKey: key(),
        walletId: cash.id,
        amount: Money(3000, Currency.xaf),
        occurredAt: DateTime.utc(2026, 11, 25, 10),
        envelopeId: ids[EnvelopeCode.help],
      );
    });
    now = DateTime.utc(2026, 12, 20, 10);

    await openTab(tester, 'Enveloppes');
    expect(find.textContaining('est à clôturer'), findsOneWidget);
    await tap(tester, find.byKey(const Key('open-cycle')));
    expect(find.byKey(const Key('cycle-closable')), findsOneWidget);
    await tap(tester, find.byKey(const Key('open-close-cycle')));

    final sweep = find.byKey(
      Key('sweep-${cash.id}/${ids[EnvelopeCode.personalUsage]}'),
    );
    expect(sweep, findsOneWidget);
    expect(
      tester.widget<TextField>(sweep).controller!.text,
      '8000',
      reason: 'D-1 : tout le reste est proposé par défaut',
    );
    await tester.enterText(sweep, '9000');
    await tap(tester, find.byKey(const Key('close-cycle-submit')));
    expect(find.textContaining('au plus égal'), findsOneWidget);

    await tester.enterText(sweep, '5000');
    await tap(tester, find.byKey(Key('cause-${ids[EnvelopeCode.help]}')));
    await tap(tester, find.text('Urgence').last);
    await tap(tester, find.byKey(const Key('close-cycle-submit')));
    await tap(tester, find.text('Clôturer').last);
    expect(find.text('Cycle clôturé.'), findsOneWidget);

    final t = await tester.runAsync(totals);
    expect(t![EnvelopeCode.savings], 5000);
    expect(t[EnvelopeCode.personalUsage], 3000, reason: 'part conservée');
    expect(t[EnvelopeCode.help], -3000, reason: 'D-2 : déficit reporté');
    final closures = await tester.runAsync(() => h.cycles.closures(owner));
    expect(closures, hasLength(1));
    final help = closures!.single.lines.firstWhere(
      (l) => l.envelopeId == ids[EnvelopeCode.help],
    );
    expect(help.overrunCause, isNotNull);
    expect(find.byKey(const Key('cycle-closable')), findsNothing);
  });

  testWidgets('dérogation : une sortie de Savings demande une justification '
      'tracée', (tester) async {
    await tester.runAsync(
      () => h.budget.reallocate(
        ownerId: owner,
        idempotencyKey: key(),
        walletId: cash.id,
        fromEnvelopeId: null,
        toEnvelopeId: ids[EnvelopeCode.savings],
        amount: Money(6000, Currency.xaf),
      ),
    );

    await openTab(tester, 'Enveloppes');
    await tap(tester, find.byKey(const Key('open-reallocate')));
    await tap(tester, find.byKey(const Key('realloc-wallet')));
    await tap(tester, find.text('Caisse').last);
    await tap(tester, find.byKey(ValueKey('realloc-from-${cash.id}')));
    await tap(tester, find.textContaining('Savings (').last);
    await tap(tester, find.byKey(ValueKey('realloc-to-${cash.id}')));
    await tap(tester, find.textContaining('Personal Usage (').last);
    await tester.enterText(find.byKey(const Key('realloc-amount')), '2000');
    await tap(tester, find.byKey(const Key('realloc-submit')));

    expect(find.text('Sortie de Savings'), findsOneWidget);
    await tap(tester, find.text('Annuler').last);
    var t = await tester.runAsync(totals);
    expect(t![EnvelopeCode.savings], 6000, reason: 'rien sans justification');

    await tap(tester, find.byKey(const Key('realloc-submit')));
    await tester.enterText(
      find.byKey(const Key('prompt-text')),
      'Frais médicaux imprévus',
    );
    await tap(tester, find.text('Confirmer la sortie').last);
    expect(find.text('Réaffectation enregistrée.'), findsOneWidget);

    t = await tester.runAsync(totals);
    expect(t![EnvelopeCode.savings], 4000);
    final d = await tester.runAsync(() => h.cycles.derogations(owner));
    expect(d, hasLength(1));
    expect(d!.single.reason, 'Frais médicaux imprévus');
    expect(d.single.amountMinor, 2000);
  });
}
