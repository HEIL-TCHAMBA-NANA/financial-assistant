import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/app/router.dart';
import 'package:financial_assistant/core/ui/amount_mask.dart';
import 'package:financial_assistant/core/ui/app_locale.dart';

/// Couleur principale définie dans UI_UX (vert #166534).
const _brandGreen = Color(0xFF166534);

class FinancialAssistantApp extends StatefulWidget {
  const FinancialAssistantApp({super.key});

  @override
  State<FinancialAssistantApp> createState() => _FinancialAssistantAppState();
}

class _FinancialAssistantAppState extends State<FinancialAssistantApp> {
  final GoRouter _router = buildRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Financial Assistant',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: _brandGreen),
    darkTheme: ThemeData(
      colorSchemeSeed: _brandGreen,
      brightness: Brightness.dark,
    ),
    locale: appLocale,
    supportedLocales: appSupportedLocales,
    localizationsDelegates: appLocalizationsDelegates,
    routerConfig: _router,
    builder: (context, child) => AmountMaskScope(child: child!),
  );
}
