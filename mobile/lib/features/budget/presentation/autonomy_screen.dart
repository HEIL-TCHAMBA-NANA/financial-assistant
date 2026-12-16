import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/budget/domain/autonomy.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/budget/domain/income_outlook.dart';
import 'package:financial_assistant/features/budget/presentation/budget_providers.dart';
import 'package:financial_assistant/features/budget/presentation/cycle_screen.dart';
import 'package:financial_assistant/features/budget/presentation/messages.dart';

/// « 4,5 mois » ; « Indéterminée » sans données (AC-087-01).
String autonomyText(BigInt? tenths) {
  if (tenths == null) return 'Indéterminée';
  final rest = tenths % BigInt.from(10);
  return '${tenths ~/ BigInt.from(10)}'
      '${rest == BigInt.zero ? '' : ',$rest'} mois';
}

/// Autonomie, période sans revenu, scénarios et patrimoine net (ADR-096).
/// Lecture seule : les choix de simulation ne sont pas enregistrés.
class AutonomyScreen extends ConsumerStatefulWidget {
  const AutonomyScreen({super.key});

  @override
  ConsumerState<AutonomyScreen> createState() => _AutonomyState();
}

class _AutonomyState extends ConsumerState<AutonomyScreen> {
  /// Durée simulée ; `null` : celle calculée depuis les saisons.
  int? _months;
  int _delay = 1;

  @override
  Widget build(BuildContext context) {
    final report = ref.watch(autonomyReportProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Autonomie et patrimoine')),
      body: report.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(budgetErrorMessage(e))),
        data: (r) => ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            ..._autonomy(r),
            ..._transition(r),
            ..._scenarios(r),
            ..._netWorth(r.netWorth),
          ],
        ),
      ),
    );
  }

  Widget _title(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );

  Widget _note(String text, {Key? key}) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: Text(text, key: key),
  );

  Widget _amount(String label, BigInt? v, {Key? key}) => ListTile(
    dense: true,
    title: Text(label),
    subtitle: v == null
        ? Text('Introuvable', key: key)
        : FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: AmountText(v, key: key),
          ),
  );

  List<Widget> _autonomy(AutonomyReport r) {
    final s = r.reserves;
    final needs = r.needs;
    return [
      ListTile(
        title: const Text('Sans aucun revenu, je peux tenir'),
        subtitle: Text(
          autonomyText(r.tenthsOfMonth),
          key: const Key('autonomy'),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      _note(
        needs == null
            ? 'Dépenses essentielles inconnues : il faut un cycle complet '
                  'terminé, après le premier, ou un montant choisi dans le '
                  'fonds d\'urgence.'
            : '${formatXaf(s.mobilizable)} utilisables, pour '
                  '${formatXaf(needs.minor)} de dépenses essentielles par '
                  'mois (${switch (needs.cycles) {
                    0 => 'montant choisi par vous',
                    1 => 'dernier cycle terminé',
                    final c => 'moyenne de $c cycles terminés',
                  }}).',
      ),
      ExpansionTile(
        key: const Key('reserves'),
        title: const Text('Argent compté et non compté'),
        children: [
          _amount('Compté : disponible courant', s.available),
          _amount(
            'Compté : $transitionEnvelopeLabel',
            s.transition,
            key: const Key('reserve-transition'),
          ),
          _amount('Compté : fonds d\'urgence', s.emergency),
          if (s.transition == null || s.emergency == null)
            _note(
              'Une réserve introuvable n\'est pas comptée. Elle doit être une '
              'sous-enveloppe de Savings nommée « $transitionEnvelopeLabel » '
              'ou « $emergencyEnvelopeLabel ».',
            ),
          _amount('Non compté : reste de Savings', s.otherSavings),
          _amount('Non compté : dîme réservée', s.tithe),
          _amount('Non compté : non affecté', s.unassigned),
        ],
      ),
    ];
  }

  Widget _picker<T>({
    required Key key,
    required String label,
    required T value,
    required Map<T, String> items,
    required ValueChanged<T> onChanged,
  }) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: DropdownButtonFormField<T>(
      key: key,
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final MapEntry(:key, :value) in items.entries)
          DropdownMenuItem(
            value: key,
            child: Text(value, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (v) => setState(() => onChanged(v as T)),
    ),
  );

  List<Widget> _transition(AutonomyReport r) {
    final gap = r.gap;
    final t = r.transition(months: _months);
    final known = r.outlook.any((c) => c.signal != IncomeSignal.unknown);
    return [
      _title('Prochaine période sans revenu'),
      _note(
        gap == null
            ? known
                  ? 'Aucune période sans revenu connue dans les '
                        '${AutonomyReport.horizon} prochains cycles.'
                  : 'Inconnue : ajoutez vos sources de revenus et leurs '
                        'saisons dans « Revenus et prévisions ».'
            : '${gap.length} cycle(s), du '
                  '${formatDay(r.outlook[gap.start].cycle.start)} au '
                  '${formatDay(r.outlook[gap.start + gap.length - 1].cycle.end)}',
        key: const Key('gap'),
      ),
      _picker<int?>(
        key: const Key('months'),
        label: 'Durée à préparer',
        value: _months,
        items: {
          null: gap == null
              ? 'Durée connue : aucune'
              : 'Durée connue : ${gap.length} cycle(s)',
          for (var i = 1; i <= AutonomyReport.maxMonths; i++) i: '$i cycle(s)',
        },
        onChanged: (v) => _months = v,
      ),
      if (t.target case final target?) ...[
        _amount('À avoir de côté', target, key: const Key('transition-target')),
        _amount('Déjà dans $transitionEnvelopeLabel', r.reserves.transition),
        _amount('Il manque', t.missing, key: const Key('transition-missing')),
        if (t.alert)
          ListTile(
            key: const Key('transition-alert'),
            leading: Icon(
              Icons.warning_amber_rounded,
              color: Theme.of(context).colorScheme.error,
            ),
            title: const Text(
              'Aucun revenu prévu avant cette période pour combler le manque.',
            ),
          )
        else if (t.missing! > BigInt.zero)
          _note(
            t.perCycle == null
                ? 'Montant par cycle indéterminé : le début de la période '
                      'n\'est pas connu.'
                : 'Soit ${formatXaf(t.perCycle!)} par cycle, pendant '
                      '${t.fundingCycles} cycle(s) avec revenu.',
            key: const Key('transition-per-cycle'),
          ),
      ] else if (r.needs == null)
        _note('Montant indéterminé : dépenses essentielles inconnues.'),
    ];
  }

  List<Widget> _scenarios(AutonomyReport r) {
    Widget tile(ScenarioKind kind, String label) {
      final s = r.scenario(kind, delay: _delay);
      final end = s?.runsOutIn;
      return ListTile(
        key: Key('scenario-${kind.name}'),
        leading: Icon(
          s == null
              ? Icons.help_outline
              : end == null
              ? Icons.check_circle_outline
              : Icons.warning_amber_outlined,
        ),
        title: Text(label),
        subtitle: Text(
          s == null
              ? 'Indéterminé'
              : end == null
              ? 'L\'argent suffit pour ${AutonomyReport.horizon} cycles au '
                    'moins.'
              : 'L\'argent manque pendant le cycle ${formatCycle(end)} : '
                    '${formatXaf(s.missing)}.',
        ),
      );
    }

    return [
      _title('Et si…'),
      tile(ScenarioKind.normal, 'Les revenus arrivent comme prévu'),
      tile(
        ScenarioKind.late,
        'Les revenus reprennent avec $_delay cycle(s) de retard',
      ),
      tile(ScenarioKind.stop, 'Les revenus s\'arrêtent'),
      _picker<int>(
        key: const Key('delay'),
        label: 'Retard à simuler',
        value: _delay,
        items: {
          for (var i = 1; i <= AutonomyReport.maxDelay; i++) i: '$i cycle(s)',
        },
        onChanged: (v) => _delay = v,
      ),
      _note(
        'Ce sont des estimations, pas de l\'argent disponible. Elles ne '
        'comptent que les dépenses essentielles, sans les dettes à '
        'rembourser, et ${r.incomeBasisPoints ~/ 100} % de chaque revenu '
        'enregistré, la part de votre disponible courant. Rien n\'est modifié.',
      ),
      if (r.hasUnknownIncome)
        _note(
          'Les revenus sans montant enregistré comptent pour zéro.',
          key: const Key('unknown-income'),
        ),
    ];
  }

  List<Widget> _netWorth(NetWorth n) {
    final o = n.obligations;
    return [
      _title('Patrimoine net'),
      ListTile(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: AmountText(
            n.total,
            key: const Key('net-worth'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        subtitle: const Text(
          'Argent dans mes portefeuilles + ce qu\'on me doit − ce que je dois',
        ),
      ),
      _amount('Argent dans mes portefeuilles', n.treasury),
      _amount('On me doit', o.receivables),
      _amount('Je dois', o.debts),
      if (o.receivables > BigInt.zero)
        _note(
          'L\'argent prêté n\'est pas sûr de revenir.'
          '${o.lateReceivables > BigInt.zero ? ' ${formatXaf(o.lateReceivables)} '
                    'sont en retard.' : ''}',
          key: const Key('receivable-risk'),
        ),
      _note('Les biens et les investissements ne sont pas comptés.'),
    ];
  }
}
