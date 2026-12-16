import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/budget/presentation/alternative_screen.dart';
import 'package:financial_assistant/features/profile/application/profile_service.dart';
import 'package:financial_assistant/features/profile/domain/profile.dart';
import 'package:financial_assistant/features/profile/infrastructure/sqlite_profile_repository.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

import '../../support/wallet_ui_harness.dart';

/// Profil, rééquilibrage et répartition alternative (V0.3 lot 1) : écrans
/// réels sur une base en mémoire. Données fictives.
void main() {
  late WalletUiHarness h;
  late String owner;
  late Wallet cash;
  late String income;

  setUp(() async {
    h = WalletUiHarness();
    owner = await h.service.bootstrap();
    cash = await h.service.createWallet(
      ownerId: owner,
      idempotencyKey: 'ui-adjust-wallet',
      label: 'Caisse',
      type: WalletType.cash,
      occurredAt: DateTime.now().toUtc(),
    );
    income = await h.operations.recordIncome(
      ownerId: owner,
      idempotencyKey: 'ui-adjust-income',
      walletId: cash.id,
      amount: Money(10000, Currency.xaf),
      occurredAt: DateTime.now().toUtc(),
    );
  });
  tearDown(() => h.close());

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await h.settle(tester);
  }

  Future<int> total(WidgetTester tester, EnvelopeCode code) async =>
      (await tester.runAsync(() => h.budget.overview(owner)))!.envelopes
          .firstWhere((b) => b.envelope.code == code)
          .total
          .minor
          .toInt();

  Future<void> open(WidgetTester tester, String tab) async {
    WalletUiHarness.phoneSize(tester);
    await tester.pumpWidget(h.app());
    await h.settle(tester);
    if (tab == 'Enveloppes') {
      await tester.tap(find.byKey(const Key('tab-planning')));
      await h.settle(tester);
    }
    await tester.tap(
      tab == 'Réglages' ? find.byTooltip(tab) : find.text(tab).last,
    );
    await h.settle(tester);
  }

  testWidgets('déficit : proposition, conséquences, refus puis accord', (
    tester,
  ) async {
    await tester.runAsync(
      () => h.operations.recordExpense(
        ownerId: owner,
        idempotencyKey: 'ui-adjust-expense',
        walletId: cash.id,
        amount: Money(4000, Currency.xaf),
        occurredAt: DateTime.now().toUtc(),
      ),
    );
    await open(tester, 'Enveloppes');
    await tap(tester, find.textContaining('est en déficit'));
    expect(find.text('Conséquences'), findsOneWidget);
    expect(find.byKey(const Key('after-Personal Usage')), findsOneWidget);
    await tap(tester, find.byKey(const Key('rebalance-apply')));
    await tap(tester, find.text('Annuler'));
    expect(await total(tester, EnvelopeCode.personalUsage), -1000);
    await tap(tester, find.byKey(const Key('rebalance-apply')));
    await tap(tester, find.text('Appliquer').last);
    expect(await total(tester, EnvelopeCode.personalUsage), 0);
    expect(find.textContaining('est en déficit'), findsNothing);
  });

  testWidgets('répartir autrement : total exigé, justification si Savings '
      'baisse', (tester) async {
    WalletUiHarness.phoneSize(tester);
    await tester.pumpWidget(
      h.app(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AlternativeScreen(transactionId: income),
              ),
            ),
            child: const Text('ouvrir'),
          ),
        ),
      ),
    );
    await tap(tester, find.text('ouvrir'));
    await tester.enterText(find.byKey(const Key('alt-Savings')), '20');
    await tester.pump();
    expect(find.textContaining('il doit faire 100 %'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byKey(const Key('alt-apply'))).onPressed,
      isNull,
    );
    await tester.enterText(find.byKey(const Key('alt-Personal Usage')), '50');
    await tester.pump();
    await tap(tester, find.byKey(const Key('alt-apply')));
    await tap(tester, find.text('Appliquer'));
    expect(await total(tester, EnvelopeCode.savings), 4000);
    await tester.enterText(
      find.byKey(const Key('prompt-text')),
      'Besoin fictif',
    );
    await tap(tester, find.text('Confirmer la sortie'));
    expect(await total(tester, EnvelopeCode.savings), 2000);
    expect(await total(tester, EnvelopeCode.personalUsage), 5000);
  });

  testWidgets('profil : nom enregistré et modifiable ; autre devise signalée', (
    tester,
  ) async {
    await open(tester, 'Réglages');
    await tap(tester, find.byKey(const Key('open-profile')));
    expect(find.text('Non renseigné'), findsOneWidget);
    for (final name in ['Nom fictif', 'Autre nom']) {
      await tap(tester, find.byKey(const Key('profile-name')));
      await tester.enterText(find.byKey(const Key('prompt-text')), name);
      await tap(tester, find.text('Enregistrer'));
      expect(find.text(name), findsOneWidget);
    }
    await tap(tester, find.byKey(const Key('profile-currency')));
    await tap(tester, find.byKey(const Key('currency-EUR')));
    expect(find.textContaining('pas encore prise en charge'), findsOneWidget);
    expect(find.text('Franc CFA (XAF)'), findsOneWidget);
  });

  test(
    'profil : nom vide, trop long ou devise non prise en charge refusés',
    () async {
      final service = ProfileService(SqliteProfileRepository(h.db));
      for (final (name, currency) in [
        (' ', 'XAF'),
        ('x' * 61, 'XAF'),
        ('a\nb', 'XAF'),
        ('Nom', 'EUR'),
      ]) {
        await expectLater(
          service.save(ownerId: owner, displayName: name, currency: currency),
          throwsA(isA<ProfileException>()),
        );
      }
      expect((await service.profile(owner)).displayName, isNull);
    },
  );
}
