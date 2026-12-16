import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/ui/navigation.dart';
import 'package:financial_assistant/core/ui/widgets.dart';

typedef _Link = ({
  String key,
  String route,
  IconData icon,
  String title,
  String detail,
});

/// Onglet Planification (ADR-100) : des liens seulement, aucun calcul.
class PlanningScreen extends StatelessWidget {
  const PlanningScreen({super.key});

  static const _sections = <(String, List<_Link>)>[
    (
      'Ce cycle',
      [
        (
          key: 'open-cycle',
          route: '/cycle',
          icon: Icons.date_range,
          title: 'Cycle en cours',
          detail: 'Entrées, sorties et clôture',
        ),
        (
          key: 'open-plan',
          route: '/cycle/plan',
          icon: Icons.fact_check_outlined,
          title: 'Budget du cycle',
          detail: 'Montants prévus et plafonds',
        ),
        (
          key: 'open-income',
          route: '/cycle/income',
          icon: Icons.south_west,
          title: 'Revenus attendus',
          detail: 'Ce que vous pensez recevoir',
        ),
      ],
    ),
    (
      'Votre argent',
      [
        (
          key: 'open-envelopes',
          route: '/envelopes',
          icon: Icons.pie_chart_outline,
          title: 'Enveloppes',
          detail: 'Répartition et réaffectation',
        ),
        (
          key: 'plan-goals',
          route: '/goals',
          icon: Icons.flag_outlined,
          title: 'Objectifs et fonds d\'urgence',
          detail: 'Ce que vous mettez de côté',
        ),
        (
          key: 'open-obligations',
          route: '/obligations',
          icon: Icons.handshake_outlined,
          title: 'Dettes et prêts',
          detail: 'Ce que vous devez, ce qu\'on vous doit',
        ),
      ],
    ),
    (
      'À venir',
      [
        (
          key: 'open-schedule',
          route: '/schedule',
          icon: Icons.event_note_outlined,
          title: 'Échéancier',
          detail: 'Attendu, réalisé et récurrences',
        ),
        (
          key: 'open-purchases',
          route: '/purchases',
          icon: Icons.shopping_bag_outlined,
          title: 'Achats envisagés',
          detail: 'Réfléchir avant d\'acheter',
        ),
      ],
    ),
    (
      'Analyser',
      [
        (
          key: 'plan-statistics',
          route: '/cycle/statistics',
          icon: Icons.bar_chart,
          title: 'Statistiques',
          detail: 'Comparer vos cycles',
        ),
        (
          key: 'plan-autonomy',
          route: '/cycle/autonomy',
          icon: Icons.hourglass_bottom,
          title: 'Périodes sans revenu',
          detail: 'Combien de temps vous pouvez tenir',
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Planification')),
    bottomNavigationBar: const AppNavigationBar(current: AppTab.planning),
    body: Column(
      children: [
        const FictitiousDataBanner(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              for (final (title, links) in _sections) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                for (final l in links)
                  ListTile(
                    key: Key(l.key),
                    leading: Icon(l.icon),
                    title: Text(l.title),
                    subtitle: Text(l.detail),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(l.route),
                  ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}
