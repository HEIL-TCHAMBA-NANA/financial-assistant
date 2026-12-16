import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/budget/application/statistics_service.dart';
import 'package:financial_assistant/features/budget/domain/statistics.dart';
import 'package:financial_assistant/features/budget/presentation/budget_providers.dart';
import 'package:financial_assistant/features/budget/presentation/cycle_screen.dart';
import 'package:financial_assistant/features/budget/presentation/messages.dart';

/// « 12,5 % » ou « Indéterminé » (AC-085-01).
String formatRate(Rate? r) {
  if (r == null) return 'Indéterminé';
  final v = r.permille.abs();
  final tenth = v % BigInt.from(10);
  return '${r.permille.isNegative ? '−' : ''}${v ~/ BigInt.from(10)}'
      '${tenth == BigInt.zero ? '' : ',$tenth'} %';
}

String _spendingLabel(StatisticsReport r, SpendingKey key) => switch (key) {
  CategorySpending(:final categoryId) =>
    r.categories.where((c) => c.id == categoryId).firstOrNull?.label ??
        'Catégorie',
  UnclassifiedSpending() => 'Non classée',
  FeeSpending() => 'Frais de transfert et autres frais',
};

/// Rapport d'un cycle, dépenses par catégorie, évolution et comparaison
/// (US-083 à US-085, US-088, US-089). Lecture seule.
class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsState();
}

class _StatisticsState extends ConsumerState<StatisticsScreen> {
  /// Cycle affiché et cycle comparé, en décalage depuis le cycle en cours :
  /// `null` pour les choix par défaut.
  int? _selected;
  int? _other;

  @override
  Widget build(BuildContext context) {
    final report = ref.watch(statisticsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Statistiques')),
      body: report.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(budgetErrorMessage(e))),
        data: _body,
      ),
    );
  }

  Widget _title(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );

  Widget _picker(
    StatisticsReport r,
    String label,
    int value,
    ValueChanged<int> set, {
    int? except,
  }) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: DropdownButtonFormField<int>(
      // Recréé quand les choix changent.
      key: ValueKey('$label-$value-$except'),
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        for (var i = r.cycles.length - 1; i >= 0; i--)
          if (i != except)
            DropdownMenuItem(
              value: i,
              child: Text(
                '${formatCycle(r.cycles[i].cycle)}'
                '${r.cycles[i].complete ? '' : ' (en cours)'}',
                overflow: TextOverflow.ellipsis,
              ),
            ),
      ],
      onChanged: (v) => setState(() => set(v!)),
    ),
  );

  Widget _body(StatisticsReport r) {
    final last = r.cycles.length - 1;
    final index = (_selected ?? r.indexOf(r.current)).clamp(0, last);
    final s = r.cycles[index];
    final other = _other != null && _other != index && _other! <= last
        ? _other!
        : index > 0
        ? index - 1
        : last > index
        ? index + 1
        : null;
    final spending = s.byCategory.entries.toList()
      ..sort((a, b) {
        final byAmount = b.value.compareTo(a.value);
        return byAmount != 0
            ? byAmount
            : _spendingLabel(r, a.key).compareTo(_spendingLabel(r, b.key));
      });
    // Douze cycles lisibles ; les autres restent dans le sélecteur.
    final recent = r.cycles.sublist(last < 12 ? 0 : last - 11);
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        const SizedBox(height: 12),
        _picker(r, 'Cycle', index, (v) => _selected = v),
        _ReportCard(s),
        _title('Dépenses par catégorie'),
        if (spending.isEmpty)
          const ListTile(title: Text('Aucune dépense dans ce cycle.'))
        else
          _Bars(
            rows: [
              for (final e in spending)
                (label: _spendingLabel(r, e.key), value: e.value),
            ],
          ),
        _title('Revenus par cycle'),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Sans les transferts, les soldes d\'ouverture ni les ajustements.',
          ),
        ),
        _Bars(
          rows: [
            for (final c in recent)
              (
                label:
                    '${formatCycle(c.cycle)}'
                    '${c.complete ? '' : ' (en cours)'}',
                value: c.income,
              ),
          ],
        ),
        if (other != null) ...[
          _title('Comparer'),
          _picker(r, 'Avec le cycle', other, (v) => _other = v, except: index),
          _Comparison(s, r.cycles[other]),
        ],
      ],
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard(this.s);

  final CycleStats s;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget row(String label, Widget value, {Key? key}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        key: key,
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: 8),
          value,
        ],
      ),
    );
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Rapport du cycle', style: theme.textTheme.titleMedium),
            Text(
              s.closed
                  ? 'Cycle clôturé.'
                  : s.complete
                  ? 'Cycle terminé, pas encore clôturé.'
                  : 'Cycle en cours : chiffres provisoires.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            row('Revenus', AmountText(s.income), key: const Key('st-income')),
            row(
              'Dépenses nettes',
              AmountText(s.expenses),
              key: const Key('st-expenses'),
            ),
            row('dont essentielles', AmountText(s.essential)),
            row('Revenus − dépenses', AmountText(s.result)),
            if (s.openings != BigInt.zero)
              row('Soldes d\'ouverture', AmountText(s.openings)),
            if (s.adjustments != BigInt.zero)
              row('Ajustements', AmountText(s.adjustments)),
            if (s.obligations != BigInt.zero)
              row('Dettes et prêts', AmountText(s.obligations)),
            row('Variation de l\'argent réel', AmountText(s.treasuryChange)),
            const Divider(),
            Text('Épargne', style: theme.textTheme.titleSmall),
            row(
              'Part des revenus mise dans Savings',
              Text(formatRate(s.savingsAllocationRate)),
              key: const Key('st-allocation'),
            ),
            row(
              'Après ce que Savings a payé',
              Text(formatRate(s.savingsNetRate)),
              key: const Key('st-net'),
            ),
            row(
              'Revenus non dépensés',
              Text(formatRate(s.economicRate)),
              key: const Key('st-economic'),
            ),
            if (s.savingsCarry != BigInt.zero)
              row(
                'Reports d\'anciens cycles (hors taux)',
                AmountText(s.savingsCarry),
              ),
            const Divider(),
            Text(
              '${switch (s.policyVersions) {
                [] => 'Aucune répartition appliquée',
                [final v] => 'Répartition version $v',
                final l => 'Répartitions versions ${l.join(', ')}',
              }}'
              ' · ${s.planVersion == null ? 'sans budget' : 'budget version ${s.planVersion}'}',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

/// Barres horizontales d'une seule série : le montant est toujours écrit,
/// la longueur n'est qu'un repère (DM-09, sans dépendance).
class _Bars extends StatelessWidget {
  const _Bars({required this.rows});

  final List<({String label, BigInt value})> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final max = rows.fold(BigInt.zero, (m, r) => r.value > m ? r.value : m);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          for (final r in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(r.label)),
                      const SizedBox(width: 8),
                      AmountText(r.value),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // Négatif (remboursement d'un cycle précédent) : pas de
                  // barre, le montant écrit suffit.
                  FractionallySizedBox(
                    widthFactor: max == BigInt.zero || r.value <= BigInt.zero
                        ? 0
                        : (r.value * BigInt.from(1000) ~/ max).toInt() / 1000,
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        borderRadius: const BorderRadius.horizontal(
                          right: Radius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Comparison extends StatelessWidget {
  const _Comparison(this.a, this.b);

  final CycleStats a;
  final CycleStats b;

  static int _days(CycleStats s) =>
      DateTime.utc(s.cycle.end.year, s.cycle.end.month, s.cycle.end.day)
          .difference(
            DateTime.utc(
              s.cycle.start.year,
              s.cycle.start.month,
              s.cycle.start.day,
            ),
          )
          .inDays +
      1;

  @override
  Widget build(BuildContext context) {
    final notes = [
      if (!a.complete || !b.complete)
        'Un des deux cycles n\'est pas terminé : la comparaison est '
            'provisoire.',
      // Un mois compte 28 à 31 jours : au-delà, le jour de début a changé.
      if ((_days(a) - _days(b)).abs() > 3)
        'Les deux cycles n\'ont pas la même durée (${_days(a)} et '
            '${_days(b)} jours).',
      if (a.policyVersions.isNotEmpty &&
          b.policyVersions.isNotEmpty &&
          a.policyVersions.join() != b.policyVersions.join())
        'La répartition a changé entre ces deux cycles.',
    ];
    Widget amount(String label, BigInt x, BigInt y) => ListTile(
      dense: true,
      title: Text(label),
      subtitle: Text('${formatXaf(x)} contre ${formatXaf(y)}'),
      // Un écart n'est ni bon ni mauvais en soi : pas de couleur d'alerte.
      trailing: AmountText(x - y, isMovement: true),
    );
    Widget rate(String label, Rate? x, Rate? y) => ListTile(
      dense: true,
      title: Text(label),
      subtitle: Text('${formatRate(x)} contre ${formatRate(y)}'),
    );
    return Column(
      key: const Key('comparison'),
      children: [
        for (final n in notes)
          ListTile(
            dense: true,
            leading: const Icon(Icons.info_outline),
            title: Text(n),
          ),
        amount('Revenus', a.income, b.income),
        amount('Dépenses nettes', a.expenses, b.expenses),
        amount('dont essentielles', a.essential, b.essential),
        amount('Revenus − dépenses', a.result, b.result),
        rate(
          'Part des revenus mise dans Savings',
          a.savingsAllocationRate,
          b.savingsAllocationRate,
        ),
        rate('Après ce que Savings a payé', a.savingsNetRate, b.savingsNetRate),
      ],
    );
  }
}
