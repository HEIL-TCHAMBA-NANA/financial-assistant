import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/config/app_environment.dart';
import 'package:financial_assistant/core/ui/widgets.dart';

/// MNT-001 (V0.2.2) : le bandeau « données fictives » n'apparaît plus en
/// production, mais reste en développement.
void main() {
  Future<void> pump(WidgetTester tester, AppEnvironment env) =>
      tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: FictitiousDataBanner(environment: env)),
        ),
      );

  const text = 'Version de développement — données fictives uniquement';

  testWidgets('MNT-001 : masqué en production', (tester) async {
    await pump(tester, AppEnvironment.prod);
    expect(find.text(text), findsNothing);
    expect(find.byKey(const Key('fictitious-data-banner')), findsNothing);
  });

  testWidgets('MNT-001 : affiché en développement', (tester) async {
    await pump(tester, AppEnvironment.dev);
    expect(find.text(text), findsOneWidget);
  });

  testWidgets(
    'MNT-001 : variante par défaut des tests = dev, bandeau visible',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: FictitiousDataBanner())),
      );
      expect(find.text(text), findsOneWidget);
    },
  );
}
