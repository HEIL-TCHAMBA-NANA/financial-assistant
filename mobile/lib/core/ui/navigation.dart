import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Nombre affiché sur l'onglet Coach, fourni par la couche `app`.
final coachBadgeProvider = Provider<int>((ref) => 0);

enum AppTab {
  home('/', 'Accueil', Icons.home_outlined, Icons.home),
  activity(
    '/operations',
    'Activité',
    Icons.receipt_long_outlined,
    Icons.receipt_long,
  ),

  /// Ouvre le formulaire par-dessus l'onglet en cours.
  add('/operations/new', 'Ajouter', Icons.add_circle_outline, Icons.add_circle),
  planning(
    '/planning',
    'Planification',
    Icons.event_note_outlined,
    Icons.event_note,
  ),
  coach('/alerts', 'Coach', Icons.insights_outlined, Icons.insights);

  const AppTab(this.route, this.label, this.icon, this.selectedIcon);

  final String route;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Barre de navigation principale (DM-12, ADR-100).
class AppNavigationBar extends ConsumerWidget {
  const AppNavigationBar({required this.current, super.key});

  final AppTab current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final badge = ref.watch(coachBadgeProvider);
    final style = Theme.of(context).textTheme.labelSmall
        ?.copyWith(fontSize: 11, letterSpacing: 0);
    // Retour Android : d'un onglet vers Accueil, puis hors de l'application.
    return PopScope(
      canPop: current == AppTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppTab.home.route);
      },
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.15,
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            labelTextStyle: WidgetStatePropertyAll(style),
          ),
          child: NavigationBar(
            selectedIndex: current.index,
            onDestinationSelected: (i) {
              final tab = AppTab.values[i];
              if (tab == AppTab.add) {
                unawaited(context.push(tab.route));
              } else if (tab != current) {
                context.go(tab.route);
              }
            },
            destinations: [
              for (final t in AppTab.values)
                NavigationDestination(
                  key: Key('tab-${t.name}'),
                  icon: _icon(t, t.icon, badge),
                  selectedIcon: _icon(t, t.selectedIcon, badge),
                  label: t.label,
                  tooltip: t == AppTab.coach && badge > 0
                      ? 'Coach : $badge alerte(s) non lue(s)'
                      : t.label,
                ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _icon(AppTab t, IconData icon, int badge) =>
      t == AppTab.coach && badge > 0
      ? Badge.count(count: badge, child: Icon(icon))
      : Icon(icon);
}
