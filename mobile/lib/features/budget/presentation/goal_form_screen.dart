import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/budget/application/goal_service.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/budget/domain/goal.dart';
import 'package:financial_assistant/features/budget/presentation/budget_providers.dart';
import 'package:financial_assistant/features/budget/presentation/cycle_screen.dart';
import 'package:financial_assistant/features/budget/presentation/goals_screen.dart';
import 'package:financial_assistant/features/budget/presentation/messages.dart';

/// Sous-enveloppe proposée d'office pour le fonds d'urgence (DM-11).

/// Création d'un objectif ou du fonds d'urgence, ou modification ([goalId]).
class GoalFormScreen extends ConsumerStatefulWidget {
  const GoalFormScreen({this.goalId, this.kind = GoalKind.goal, super.key});

  final String? goalId;

  /// Nature à créer ; ignorée en modification.
  final GoalKind kind;

  @override
  ConsumerState<GoalFormScreen> createState() => _GoalFormState();
}

class _GoalFormState extends ConsumerState<GoalFormScreen> {
  final _label = TextEditingController();
  final _target = TextEditingController();
  final _months = TextEditingController(text: '${GoalSettings.defaultMonths}');
  final _monthly = TextEditingController();
  final _key = 'ui-${const SecureUuidGenerator().newId()}';
  late GoalKind _kind = widget.kind;
  String? _envelopeId;
  CivilDay? _dueOn;
  GoalPriority _priority = GoalPriority.normal;
  bool _loaded = false;
  bool _busy = false;
  String? _error;

  bool get _editing => widget.goalId != null;
  bool get _emergency => _kind == GoalKind.emergency;

  @override
  void dispose() {
    for (final c in [_label, _target, _months, _monthly]) {
      c.dispose();
    }
    super.dispose();
  }

  void _load(GoalReport r) {
    _loaded = true;
    if (!_editing) {
      if (_emergency) {
        final e = r.freeEnvelopes
            .where((e) => e.label == emergencyEnvelopeLabel)
            .firstOrNull;
        _envelopeId = e?.id;
        _label.text = emergencyEnvelopeLabel;
      }
      return;
    }
    final g = r.goals.where((g) => g.goal.id == widget.goalId).firstOrNull;
    if (g == null) return;
    final s = g.goal.settings;
    _kind = g.goal.kind;
    _label.text = g.label;
    _target.text = '${s.targetMinor ?? ''}';
    _months.text = '${s.months ?? GoalSettings.defaultMonths}';
    _monthly.text = '${s.monthlyMinor ?? ''}';
    _dueOn = s.dueOn;
    _priority = s.priority;
  }

  Future<void> _submit() async {
    // Champ vide : inconnu, ce qui est permis ; zéro ou texte : refusé.
    (bool, int?) optional(TextEditingController c) {
      if (c.text.trim().isEmpty) return (true, null);
      final m = parseXafInput(c.text);
      return (m != null && !m.isZero, m?.minor);
    }

    final (targetOk, target) = optional(_target);
    final (monthlyOk, monthly) = optional(_monthly);
    if ((_emergency && !monthlyOk) || (!_emergency && !targetOk)) {
      setState(
        () => _error =
            'Saisissez un montant entier de FCFA supérieur à 0, ou laissez '
            'vide.',
      );
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final settings = GoalSettings(
      label: _label.text,
      targetMinor: _emergency ? null : target,
      months: _emergency ? int.tryParse(_months.text.trim()) ?? 0 : null,
      monthlyMinor: _emergency ? monthly : null,
      dueOn: _dueOn,
      priority: _priority,
    );
    try {
      final owner = await ref.read(ownerProvider.future);
      final service = ref.read(goalServiceProvider);
      if (_editing) {
        await service.update(
          ownerId: owner,
          idempotencyKey: _key,
          goalId: widget.goalId!,
          settings: settings,
        );
      } else {
        await service.create(
          ownerId: owner,
          idempotencyKey: _key,
          kind: _kind,
          settings: settings,
          envelopeId: _envelopeId,
        );
      }
      refreshBudget(ref);
      if (mounted) popWithMessage(context, 'Objectif enregistré.');
    } on Exception catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = budgetErrorMessage(e);
        });
      }
    }
  }

  Future<void> _pickDue(CivilDay today) async {
    DateTime date(CivilDay d) => DateTime(d.year, d.month, d.day);
    final current = _dueOn ?? today;
    final picked = await showDatePicker(
      context: context,
      initialDate: date(current),
      firstDate: date(current < today ? current : today),
      lastDate: DateTime(today.year + GoalService.maxYearsAhead, 12, 31),
      helpText: 'Échéance',
    );
    if (picked != null) {
      setState(() => _dueOn = CivilDay(picked.year, picked.month, picked.day));
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ref.watch(goalReportProvider).value;
    if (r != null && !_loaded) _load(r);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _editing
              ? 'Modifier l\'objectif'
              : _emergency
              ? 'Fonds d\'urgence'
              : 'Nouvel objectif',
        ),
      ),
      body: r == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(padding: const EdgeInsets.all(16), children: _fields(r)),
    );
  }

  List<Widget> _fields(GoalReport r) => [
    if (!_editing)
      DropdownButtonFormField<String?>(
        key: const Key('goal-envelope'),
        isExpanded: true,
        initialValue: _envelopeId,
        decoration: const InputDecoration(labelText: 'Sous-enveloppe'),
        items: [
          const DropdownMenuItem(child: Text('Nouvelle sous-enveloppe')),
          for (final e in r.freeEnvelopes)
            DropdownMenuItem(value: e.id, child: Text('Savings › ${e.label}')),
        ],
        onChanged: (v) => setState(() {
          _envelopeId = v;
          final e = r.freeEnvelopes.where((e) => e.id == v).firstOrNull;
          if (e != null) _label.text = e.label;
        }),
      ),
    TextField(
      key: const Key('goal-label'),
      controller: _label,
      maxLength: 60,
      decoration: const InputDecoration(
        labelText: 'Nom',
        helperText: 'C\'est aussi le nom de la sous-enveloppe.',
      ),
    ),
    if (_emergency) ...[
      TextField(
        key: const Key('goal-months'),
        controller: _months,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(
          labelText: 'Nombre de mois à couvrir',
        ),
      ),
      TextField(
        key: const Key('goal-monthly'),
        controller: _monthly,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: 'Dépenses essentielles par mois (facultatif)',
          suffixText: 'FCFA',
          helperText: r.observedNeeds == null
              ? 'Pas encore assez de cycles terminés pour le calculer.'
              : 'Vide : ${formatXaf(r.observedNeeds!.minor)}, calculé depuis '
                    'vos cycles terminés.',
          helperMaxLines: 3,
        ),
      ),
    ] else
      TextField(
        key: const Key('goal-target'),
        controller: _target,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(
          labelText: 'Cible (facultative)',
          suffixText: 'FCFA',
          helperText: 'Laissez vide si vous ne connaissez pas le coût.',
          helperMaxLines: 2,
        ),
      ),
    ListTile(
      key: const Key('goal-due'),
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.event),
      title: const Text('Échéance (facultative)'),
      subtitle: Text(_dueOn == null ? 'Aucune' : formatDay(_dueOn!)),
      trailing: _dueOn == null
          ? const Icon(Icons.edit_calendar)
          : IconButton(
              tooltip: 'Retirer l\'échéance',
              icon: const Icon(Icons.clear),
              onPressed: () => setState(() => _dueOn = null),
            ),
      onTap: () => _pickDue(r.today),
    ),
    DropdownButtonFormField<GoalPriority>(
      key: const Key('goal-priority'),
      isExpanded: true,
      initialValue: _priority,
      decoration: const InputDecoration(labelText: 'Priorité'),
      items: [
        for (final p in GoalPriority.values)
          DropdownMenuItem(value: p, child: Text(priorityText(p))),
      ],
      onChanged: (v) => setState(() => _priority = v!),
    ),
    const SizedBox(height: 12),
    if (_error != null)
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          _error!,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      ),
    FilledButton(
      key: const Key('goal-submit'),
      onPressed: _busy ? null : _submit,
      child: const Text('Enregistrer'),
    ),
  ];
}
