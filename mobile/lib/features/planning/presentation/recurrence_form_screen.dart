import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/data_revision.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/planning/application/recurrence_service.dart';
import 'package:financial_assistant/features/planning/domain/recurrence.dart';
import 'package:financial_assistant/features/planning/presentation/messages.dart';
import 'package:financial_assistant/features/planning/presentation/planning_providers.dart';

/// Rythmes proposés ; les autres restent permis par le domaine.
const _rhythms = [
  (RecurrenceUnit.week, 1),
  (RecurrenceUnit.week, 2),
  (RecurrenceUnit.month, 1),
  (RecurrenceUnit.month, 2),
  (RecurrenceUnit.month, 3),
  (RecurrenceUnit.month, 6),
  (RecurrenceUnit.month, 12),
];

/// Création d'une récurrence, ou modification ([recurrenceId]).
class RecurrenceFormScreen extends ConsumerStatefulWidget {
  const RecurrenceFormScreen({this.recurrenceId, super.key});

  final String? recurrenceId;

  @override
  ConsumerState<RecurrenceFormScreen> createState() => _FormState();
}

class _FormState extends ConsumerState<RecurrenceFormScreen> {
  final _label = TextEditingController();
  final _amount = TextEditingController();
  final _key = 'ui-${const SecureUuidGenerator().newId()}';
  late final CivilDay _today = ref.read(recurrenceServiceProvider).today();
  late CivilDay _firstOn = _today;
  RecurrenceKind _kind = RecurrenceKind.expense;
  (RecurrenceUnit, int) _rhythm = (RecurrenceUnit.month, 1);
  CivilDay? _endsOn;
  String? _categoryId;
  String? _envelopeId;
  String? _walletId;
  String? _sourceId;
  bool _loaded = false;
  bool _busy = false;
  String? _error;

  bool get _editing => widget.recurrenceId != null;

  @override
  void dispose() {
    _label.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _load(Recurrence r) {
    _loaded = true;
    _kind = r.kind;
    _label.text = r.label;
    _amount.text = '${r.amountMinor}';
    _rhythm = (r.rule.unit, r.rule.every);
    _firstOn = r.rule.firstOn;
    _endsOn = r.rule.endsOn;
    _categoryId = r.categoryId;
    _envelopeId = r.envelopeId;
    _walletId = r.walletId;
    _sourceId = r.sourceId;
  }

  Future<void> _submit() async {
    final amount = parseXafInput(_amount.text);
    if (amount == null || amount.isZero) {
      setState(
        () => _error = 'Saisissez un montant entier de FCFA supérieur à 0.',
      );
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final owner = await ref.read(ownerProvider.future);
      final service = ref.read(recurrenceServiceProvider);
      if (_editing) {
        await service.update(
          ownerId: owner,
          idempotencyKey: _key,
          recurrenceId: widget.recurrenceId!,
          label: _label.text,
          amount: amount,
          endsOn: _endsOn,
          categoryId: _categoryId,
          envelopeId: _envelopeId,
          walletId: _walletId,
          sourceId: _sourceId,
        );
      } else {
        await service.create(
          ownerId: owner,
          idempotencyKey: _key,
          kind: _kind,
          label: _label.text,
          amount: amount,
          rule: RecurrenceRule(
            unit: _rhythm.$1,
            every: _rhythm.$2,
            firstOn: _firstOn,
            endsOn: _endsOn,
          ),
          categoryId: _categoryId,
          envelopeId: _envelopeId,
          walletId: _walletId,
          sourceId: _sourceId,
        );
      }
      ref.read(dataRevisionProvider.notifier).bump();
      if (!mounted) return;
      popWithMessage(
        context,
        'Récurrence enregistrée. Aucune opération n\'a été créée.',
      );
    } on Exception catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = planningErrorMessage(e);
        });
      }
    }
  }

  Future<void> _pick(CivilDay current, ValueChanged<CivilDay> set) async {
    DateTime date(CivilDay d) => DateTime(d.year, d.month, d.day);
    final first = current < _today ? current : _today;
    final picked = await showDatePicker(
      context: context,
      initialDate: date(current),
      firstDate: date(first),
      lastDate: DateTime(_today.year + 30, 12, 31),
    );
    if (picked != null) {
      setState(() => set(CivilDay(picked.year, picked.month, picked.day)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final choices = ref.watch(recurrenceChoicesProvider).value;
    final view = _editing ? ref.watch(recurrencesProvider).value : null;
    if (_editing && !_loaded && view != null) {
      final r = view.recurrences
          .where((r) => r.id == widget.recurrenceId)
          .firstOrNull;
      if (r != null) _load(r);
    }
    final ready = choices != null && (!_editing || _loaded);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _editing ? 'Modifier la récurrence' : 'Nouvelle récurrence',
        ),
      ),
      body: !ready
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: _fields(choices),
            ),
    );
  }

  List<Widget> _fields(RecurrenceChoices c) {
    final income = _kind == RecurrenceKind.income;
    return [
      if (!_editing)
        SegmentedButton<RecurrenceKind>(
          key: const Key('rec-kind'),
          segments: const [
            ButtonSegment(
              value: RecurrenceKind.expense,
              label: Text('Dépense'),
            ),
            ButtonSegment(value: RecurrenceKind.income, label: Text('Revenu')),
          ],
          selected: {_kind},
          onSelectionChanged: (s) => setState(() {
            _kind = s.first;
            _categoryId = null;
            _envelopeId = null;
            _sourceId = null;
          }),
        ),
      TextField(
        key: const Key('rec-label'),
        controller: _label,
        maxLength: 60,
        decoration: const InputDecoration(labelText: 'Nom'),
      ),
      TextField(
        key: const Key('rec-amount'),
        controller: _amount,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(
          labelText: 'Montant prévu',
          suffixText: 'FCFA',
        ),
      ),
      if (_editing)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            rhythmText(
              RecurrenceRule(
                unit: _rhythm.$1,
                every: _rhythm.$2,
                firstOn: _firstOn,
              ),
            ),
          ),
          subtitle: Text(
            'Depuis le ${shortDay(_firstOn)}. Pour changer le rythme, arrêtez '
            'cette récurrence et créez-en une autre.',
          ),
        )
      else ...[
        DropdownButtonFormField<(RecurrenceUnit, int)>(
          key: const Key('rec-rhythm'),
          isExpanded: true,
          initialValue: _rhythm,
          decoration: const InputDecoration(labelText: 'Rythme'),
          items: [
            for (final r in _rhythms)
              DropdownMenuItem(
                value: r,
                child: Text(
                  rhythmText(
                    RecurrenceRule(unit: r.$1, every: r.$2, firstOn: _today),
                  ),
                ),
              ),
          ],
          onChanged: (v) => setState(() => _rhythm = v!),
        ),
        ListTile(
          key: const Key('rec-first'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.event),
          title: const Text('Première échéance'),
          subtitle: Text(shortDay(_firstOn)),
          trailing: const Icon(Icons.edit_calendar),
          onTap: () => _pick(_firstOn, (d) => _firstOn = d),
        ),
      ],
      ListTile(
        key: const Key('rec-end'),
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.event_busy),
        title: const Text('Fin (facultative)'),
        subtitle: Text(_endsOn == null ? 'Aucune' : shortDay(_endsOn!)),
        trailing: _endsOn == null
            ? const Icon(Icons.edit_calendar)
            : IconButton(
                tooltip: 'Retirer la fin',
                icon: const Icon(Icons.clear),
                onPressed: () => setState(() => _endsOn = null),
              ),
        onTap: () => _pick(
          _endsOn ?? (_firstOn < _today ? _today : _firstOn),
          (d) => _endsOn = d,
        ),
      ),
      _choice(
        'rec-wallet',
        'Portefeuille proposé',
        'À choisir plus tard',
        _walletId,
        [for (final w in c.wallets) (w.id, w.label)],
        (v) => _walletId = v,
      ),
      _choice(
        'rec-category-${_kind.code}',
        'Catégorie',
        'Non classée',
        _categoryId,
        [
          for (final x in c.categories)
            if (x.kind.code == _kind.code) (x.id, x.label),
        ],
        (v) => _categoryId = v,
      ),
      _choice(
        'rec-envelope-${_kind.code}',
        'Enveloppe',
        income ? 'Répartition standard' : 'Personal Usage (par défaut)',
        _envelopeId,
        [
          for (final e in c.envelopes)
            (e.id, e.isMain ? e.label : 'Savings › ${e.label}'),
        ],
        (v) => _envelopeId = v,
      ),
      if (income && (c.sources.isNotEmpty || _sourceId != null))
        _choice('rec-source', 'Source', 'Non précisée', _sourceId, [
          for (final s in c.sources) (s.id, s.label),
        ], (v) => _sourceId = v),
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Text(
          'Rien n\'est payé ni enregistré automatiquement : vous confirmez '
          'chaque échéance.',
        ),
      ),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      FilledButton(
        key: const Key('rec-submit'),
        onPressed: _busy ? null : _submit,
        child: const Text('Enregistrer'),
      ),
    ];
  }

  /// Liste facultative. Un choix archivé depuis reste visible et conservé.
  Widget _choice(
    String key,
    String label,
    String none,
    String? value,
    List<(String, String)> items,
    ValueChanged<String?> set,
  ) => DropdownButtonFormField<String?>(
    key: Key(key),
    isExpanded: true,
    initialValue: value,
    decoration: InputDecoration(labelText: label),
    items: [
      DropdownMenuItem(child: Text(none)),
      if (value != null && !items.any((i) => i.$1 == value))
        DropdownMenuItem(value: value, child: const Text('Choix archivé')),
      for (final (id, text) in items)
        DropdownMenuItem(value: id, child: Text(text)),
    ],
    onChanged: (v) => setState(() => set(v)),
  );
}
