import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Routes de l'application. V0.0 : un seul écran d'accueil technique.
GoRouter buildRouter() => GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const FoundationScreen()),
  ],
);

/// Écran provisoire : confirme que l'application démarre, sans aucune
/// donnée financière (V0.0).
class FoundationScreen extends StatelessWidget {
  const FoundationScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Financial Assistant')),
    body: const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Fondations V0.0 — aucune donnée financière.\n'
          'Données fictives uniquement.',
          textAlign: TextAlign.center,
        ),
      ),
    ),
  );
}
