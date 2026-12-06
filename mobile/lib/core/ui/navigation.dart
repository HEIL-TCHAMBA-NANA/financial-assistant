import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Barre de navigation principale.
class AppNavigationBar extends StatelessWidget {
  const AppNavigationBar({required this.current, super.key});

  final int current;

  static const routes = ['/', '/envelopes', '/operations', '/settings'];

  @override
  Widget build(BuildContext context) => NavigationBar(
    selectedIndex: current,
    onDestinationSelected: (i) {
      if (i != current) context.go(routes[i]);
    },
    destinations: const [
      NavigationDestination(
        icon: Icon(Icons.account_balance_wallet_outlined),
        selectedIcon: Icon(Icons.account_balance_wallet),
        label: 'Portefeuilles',
      ),
      NavigationDestination(
        icon: Icon(Icons.pie_chart_outline),
        selectedIcon: Icon(Icons.pie_chart),
        label: 'Enveloppes',
      ),
      NavigationDestination(
        icon: Icon(Icons.receipt_long_outlined),
        selectedIcon: Icon(Icons.receipt_long),
        label: 'Opérations',
      ),
      NavigationDestination(
        icon: Icon(Icons.settings_outlined),
        selectedIcon: Icon(Icons.settings),
        label: 'Réglages',
      ),
    ],
  );
}
