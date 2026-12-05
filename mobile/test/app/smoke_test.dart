import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/app/app.dart';

/// AC-001-01 : test smoke de démarrage.
void main() {
  testWidgets("l'application démarre sur l'écran des fondations", (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: FinancialAssistantApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Financial Assistant'), findsOneWidget);
    expect(find.textContaining('aucune donnée financière'), findsOneWidget);
  });
}
