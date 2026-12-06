import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/app/app.dart';
import 'package:financial_assistant/app/dependencies.dart';

void main() {
  runApp(
    ProviderScope(
      overrides: appOverrides,
      child: const FinancialAssistantApp(),
    ),
  );
}
