import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Barre de navigation principale : Portefeuilles et Opérations.
class AppNavigationBar extends StatelessWidget {
  const AppNavigationBar({required this.current, super.key});

  final int current;

  @override
  Widget build(BuildContext context) => NavigationBar(
    selectedIndex: current,
    onDestinationSelected: (i) {
      if (i != current) context.go(i == 0 ? '/' : '/operations');
    },
    destinations: const [
      NavigationDestination(
        icon: Icon(Icons.account_balance_wallet_outlined),
        selectedIcon: Icon(Icons.account_balance_wallet),
        label: 'Portefeuilles',
      ),
      NavigationDestination(
        icon: Icon(Icons.receipt_long_outlined),
        selectedIcon: Icon(Icons.receipt_long),
        label: 'Opérations',
      ),
    ],
  );
}
