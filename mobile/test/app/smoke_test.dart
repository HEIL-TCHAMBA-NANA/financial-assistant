import 'package:flutter_test/flutter_test.dart';

import '../support/wallet_ui_harness.dart';

/// AC-001-01 : l'application démarre, hors ligne, sur la liste des
/// portefeuilles (vide à la première ouverture).
void main() {
  testWidgets('l\'application démarre sur les portefeuilles', (tester) async {
    WalletUiHarness.phoneSize(tester);
    final h = WalletUiHarness();
    addTearDown(h.close);
    await tester.pumpWidget(h.app());
    await h.settle(tester);

    expect(find.text('Portefeuilles'), findsWidgets);
    expect(find.text('Opérations'), findsOneWidget, reason: 'navigation');
    expect(find.textContaining('données fictives'), findsOneWidget);
    expect(find.text('Trésorerie'), findsOneWidget);
    expect(find.textContaining('Aucun portefeuille'), findsOneWidget);
  });
}
