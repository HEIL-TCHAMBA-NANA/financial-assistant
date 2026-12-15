import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/budget/application/income_service.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/income.dart';
import 'package:financial_assistant/features/budget/presentation/budget_providers.dart';
import 'package:financial_assistant/features/budget/presentation/cycle_screen.dart';
import 'package:financial_assistant/features/budget/presentation/messages.dart';

const _monthNames = [
  'janvier',
  'février',
  'mars',
  'avril',
  'mai',
  'juin',
  'juillet',
  'août',
  'septembre',
  'octobre',
  'novembre',
  'décembre',
];

String natureText(IncomeNature n) => switch (n) {
  IncomeNature.regular => 'Régulier',
  IncomeNature.seasonal => 'Saisonnier',
  IncomeNature.occasional => 'Ponctuel',
};

String _sourceText(IncomeSource s, SeasonState? state) {
  final season = s.season;
  if (season == null) return natureText(s.nature);
  return 'Saisonnier, de ${_monthNames[season.from - 1]} à '
      '${_monthNames[season.to - 1]}${switch (state) {
        SeasonState.closed => ' · hors saison',
        SeasonState.resumptionUnconfirmed => ' · reprise non confirmée',
        SeasonState.resumed => ' · repris',
        null => '',
      }}';
}

/// Sources, revenus attendus et estimation de fin de cycle (US-075 à
/// US-077, V0.3 lot 2). Le réel et l'attendu ne sont jamais mélangés.
class IncomeScreen extends ConsumerStatefulWidget {
  const IncomeScreen({super.key});

  @override
  ConsumerState<IncomeScreen> createState() => _IncomeScreenState();
}

class _IncomeScreenState extends ConsumerState<IncomeScreen> {
  bool _busy = false;

  static String _key() => 'ui-${const SecureUuidGenerator().newId()}';

  Future<void> _run(
    Future<void> Function(IncomeService service, String owner) action,
    String done,
  ) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action(
        ref.read(incomeServiceProvider),
        await ref.read(ownerProvider.future),
      );
      if (!mounted) return;
      refreshBudget(ref);
      showMessage(context, done);
    } on Exception catch (e) {
      if (mounted) showMessage(context, budgetErrorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _editSource([IncomeSource? source]) async {
    final v = await showDialog<_SourceInput>(
      context: context,
      builder: (_) => _SourceDialog(source),
    );
    if (v == null || !mounted) return;
    await _run(
      (service, owner) => service.saveSource(
        ownerId: owner,
        idempotencyKey: _key(),
        sourceId: source?.id,
        label: v.label,
        nature: v.nature,
        season: v.season,
      ),
      'Source enregistrée.',
    );
  }

  Future<void> _archive(IncomeSource s) => _run(
    (service, owner) => service.setSourceArchived(
      ownerId: owner,
      idempotencyKey: _key(),
      sourceId: s.id,
      archived: !s.archived,
    ),
    s.archived ? 'Source réactivée.' : 'Source archivée.',
  );

  Future<void> _editExpected(IncomeReport r, [ExpectedView? old]) async {
    final v = await showDialog<_ExpectedInput>(
      context: context,
      builder: (_) => _ExpectedDialog(
        sources: [
          for (final s in r.sources)
            if (!s.archived) s,
        ],
        today: r.today,
        old: old?.expected,
      ),
    );
    if (v == null || !mounted) return;
    await _run(
      (service, owner) => service.saveExpected(
        ownerId: owner,
        idempotencyKey: _key(),
        sourceId: v.sourceId,
        amountMinor: v.amountMinor,
        expectedOn: v.expectedOn,
        replaces: old?.expected.id,
      ),
      'Revenu attendu enregistré. Votre argent réel ne change pas.',
    );
  }

  Future<void> _receive(ExpectedView v) async {
    final List<RealIncome> candidates;
    try {
      candidates = await ref
          .read(incomeServiceProvider)
          .receivable(await ref.read(ownerProvider.future));
    } on Exception catch (e) {
      if (mounted) showMessage(context, budgetErrorMessage(e));
      return;
    }
    if (!mounted) return;
    if (candidates.isEmpty) {
      showMessage(
        context,
        'Enregistrez d\'abord le revenu reçu dans Opérations, puis revenez '
        'ici.',
      );
      return;
    }
    final id = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Quel revenu avez-vous reçu ?'),
        children: [
          for (final i in candidates.take(30))
            SimpleDialogOption(
              key: Key('income-${i.transactionId}'),
              onPressed: () => Navigator.of(context).pop(i.transactionId),
              child: Text(
                '${formatXaf(BigInt.from(i.amountMinor))} · '
                '${formatDay(i.date)}',
              ),
            ),
        ],
      ),
    );
    if (id == null || !mounted) return;
    await _run(
      (service, owner) => service.markReceived(
        ownerId: owner,
        idempotencyKey: _key(),
        expectedId: v.expected.id,
        transactionId: id,
      ),
      'Revenu attendu marqué comme reçu.',
    );
  }

  Future<void> _cancel(ExpectedView v) async {
    final ok = await confirmDialog(
      context,
      title: 'Ne plus attendre ce revenu ?',
      message: 'Aucune opération n\'est modifiée.',
      confirmLabel: 'Ne plus attendre',
    );
    if (!ok || !mounted) return;
    await _run(
      (service, owner) => service.cancelExpected(
        ownerId: owner,
        idempotencyKey: _key(),
        expectedId: v.expected.id,
      ),
      'Attente annulée.',
    );
  }

  Future<void> _unlink(ExpectedView v) => _run(
    (service, owner) => service.unlinkReceived(
      ownerId: owner,
      idempotencyKey: _key(),
      expectedId: v.expected.id,
    ),
    'Lien retiré. Le revenu enregistré ne change pas.',
  );

  @override
  Widget build(BuildContext context) {
    final report = ref.watch(incomeReportProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Revenus et prévisions')),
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

  Widget _body(IncomeReport r) {
    final pending = [
      ...r.withStatus(ExpectedStatus.late),
      ...r.withStatus(ExpectedStatus.upcoming),
    ];
    // Les reçus récents suffisent ici ; le reste est dans l'historique.
    final received = r
        .withStatus(ExpectedStatus.received)
        .reversed
        .take(12)
        .toList();
    final hasSource = r.sources.any((s) => !s.archived);
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        _ForecastCard(r),
        _title('Revenus attendus'),
        if (pending.isEmpty)
          const ListTile(title: Text('Aucun revenu attendu.')),
        for (final v in pending) _expectedTile(r, v),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: OutlinedButton.icon(
            key: const Key('add-expected'),
            onPressed: _busy || !hasSource ? null : () => _editExpected(r),
            icon: const Icon(Icons.add),
            label: Text(
              hasSource
                  ? 'Ajouter un revenu attendu'
                  : 'Ajoutez d\'abord une source',
            ),
          ),
        ),
        if (received.isNotEmpty) ...[
          _title('Attendus déjà reçus'),
          for (final v in received) _expectedTile(r, v),
        ],
        _title('Sources de revenus'),
        for (final s in r.sources)
          ListTile(
            key: Key('source-${s.label}'),
            title: Text(s.archived ? '${s.label} (archivée)' : s.label),
            subtitle: Text(
              '${_sourceText(s, r.seasons[s.id])}\n'
              'Reçu ce cycle : '
              '${formatXaf(r.realBySource[s.id] ?? BigInt.zero)}',
            ),
            trailing: PopupMenuButton<VoidCallback>(
              tooltip: 'Actions',
              enabled: !_busy,
              onSelected: (action) => action(),
              itemBuilder: (_) => [
                if (!s.archived)
                  PopupMenuItem(
                    value: () => _editSource(s),
                    child: const Text('Modifier'),
                  ),
                PopupMenuItem(
                  value: () => _archive(s),
                  child: Text(s.archived ? 'Réactiver' : 'Archiver'),
                ),
              ],
            ),
          ),
        if (r.realBySource[null] case final BigInt v when v != BigInt.zero)
          ListTile(
            title: const Text('Source non précisée'),
            subtitle: Text(
              'Reçu ce cycle : ${formatXaf(v)}\n'
              'Choisissez la source depuis le détail du revenu.',
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: OutlinedButton.icon(
            key: const Key('add-source'),
            onPressed: _busy ? null : _editSource,
            icon: const Icon(Icons.add),
            label: const Text('Ajouter une source'),
          ),
        ),
      ],
    );
  }

  Widget _expectedTile(IncomeReport r, ExpectedView v) {
    final late = v.status == ExpectedStatus.late;
    final source = r.source(v.expected.sourceId)?.label ?? 'Source';
    final gap = v.gap;
    return ListTile(
      key: Key('expected-${v.expected.id}'),
      leading: Icon(switch (v.status) {
        ExpectedStatus.late => Icons.warning_amber_outlined,
        ExpectedStatus.upcoming => Icons.schedule,
        ExpectedStatus.received => Icons.check_circle_outline,
      }),
      title: Text(
        '$source · ${formatXaf(BigInt.from(v.expected.amountMinor))}',
      ),
      subtitle: Text(
        v.received == null
            ? '${late ? 'En retard, prévu' : 'Prévu'} le '
                  '${formatDay(v.expected.expectedOn)}'
                  '${v.outOfSeason ? ' · hors saison' : ''}'
            : 'Reçu ${formatXaf(BigInt.from(v.received!.amountMinor))} le '
                  '${formatDay(v.received!.date)}'
                  '${gap == 0 ? '' : ' · écart ${formatXaf(BigInt.from(gap!))}'}',
      ),
      trailing: PopupMenuButton<VoidCallback>(
        tooltip: 'Actions',
        enabled: !_busy,
        onSelected: (action) => action(),
        itemBuilder: (_) => v.received != null
            ? [
                PopupMenuItem(
                  value: () => _unlink(v),
                  child: const Text('Retirer le lien'),
                ),
              ]
            : [
                PopupMenuItem(
                  value: () => _receive(v),
                  child: const Text('Reçu'),
                ),
                PopupMenuItem(
                  value: () => _editExpected(r, v),
                  child: const Text('Modifier'),
                ),
                PopupMenuItem(
                  value: () => _cancel(v),
                  child: const Text('Ne plus attendre'),
                ),
              ],
      ),
    );
  }
}

class _ForecastCard extends StatelessWidget {
  const _ForecastCard(this.r);

  final IncomeReport r;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final f = r.forecast;
    Widget row(String label, BigInt? v, {Key? key, bool strong = false}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            key: key,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: strong ? theme.textTheme.titleSmall : null,
                ),
              ),
              if (v == null)
                const Text('Indéterminé')
              else
                AmountText(
                  v,
                  style: strong ? theme.textTheme.titleSmall : null,
                ),
            ],
          ),
        );
    final late = r.withStatus(ExpectedStatus.late).length;
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Estimation au ${formatDay(r.cycle.end)}',
              style: theme.textTheme.titleMedium,
            ),
            Text(
              'Une estimation n\'est pas de l\'argent disponible.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            row('Argent réel aujourd\'hui', f.treasury),
            row('Dépenses prévues restantes', f.plannedRemaining),
            row(
              'Sans les revenus attendus',
              f.withoutExpected,
              key: const Key('forecast-without'),
              strong: true,
            ),
            row('Revenus attendus à venir', f.upcoming),
            row(
              'Si tous arrivent',
              f.withExpected,
              key: const Key('forecast-with'),
              strong: true,
            ),
            if (f.plannedRemaining == null)
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(
                  'Préparez le budget du cycle pour obtenir une estimation.',
                ),
              ),
            if (late > 0)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  late == 1
                      ? '1 revenu en retard n\'est pas compté.'
                      : '$late revenus en retard ne sont pas comptés.',
                ),
              ),
            const Divider(),
            row('Dépenses du cycle à ce jour', f.spent),
            if (f.atCurrentPace != null)
              row(
                'Dépenses du cycle au rythme actuel',
                f.atCurrentPace,
                key: const Key('forecast-pace'),
              ),
            row('Revenus attendus ce cycle', r.expectedInCycle),
            row('Revenus réellement reçus', r.realInCycle),
          ],
        ),
      ),
    );
  }
}

typedef _SourceInput = ({String label, IncomeNature nature, Season? season});

class _SourceDialog extends StatefulWidget {
  const _SourceDialog(this.source);

  final IncomeSource? source;

  @override
  State<_SourceDialog> createState() => _SourceDialogState();
}

class _SourceDialogState extends State<_SourceDialog> {
  late final _label = TextEditingController(text: widget.source?.label);
  late IncomeNature _nature = widget.source?.nature ?? IncomeNature.regular;
  late int _from = widget.source?.season?.from ?? 9;
  late int _to = widget.source?.season?.to ?? 5;

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  Widget _month(String label, int value, ValueChanged<int> set) =>
      DropdownButtonFormField<int>(
        key: Key('season-$label'),
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: [
          for (final (i, name) in _monthNames.indexed)
            DropdownMenuItem(value: i + 1, child: Text(name)),
        ],
        onChanged: (v) => setState(() => set(v!)),
      );

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.source == null ? 'Nouvelle source' : 'Modifier la source',
    ),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const Key('source-label'),
            controller: _label,
            maxLength: 60,
            decoration: const InputDecoration(labelText: 'Nom'),
          ),
          DropdownButtonFormField<IncomeNature>(
            key: const Key('source-nature'),
            initialValue: _nature,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Nature'),
            items: [
              for (final n in IncomeNature.values)
                DropdownMenuItem(value: n, child: Text(natureText(n))),
            ],
            onChanged: (v) => setState(() => _nature = v!),
          ),
          if (_nature == IncomeNature.seasonal) ...[
            _month('Premier mois', _from, (v) => _from = v),
            _month('Dernier mois', _to, (v) => _to = v),
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'La reprise n\'est jamais supposée : seul un revenu reçu la '
                'confirme.',
              ),
            ),
          ],
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Annuler'),
      ),
      FilledButton(
        onPressed: () => Navigator.of(context).pop((
          label: _label.text,
          nature: _nature,
          season: _nature == IncomeNature.seasonal ? Season(_from, _to) : null,
        )),
        child: const Text('Enregistrer'),
      ),
    ],
  );
}

typedef _ExpectedInput = ({
  String sourceId,
  int amountMinor,
  CivilDay expectedOn,
});

class _ExpectedDialog extends StatefulWidget {
  const _ExpectedDialog({
    required this.sources,
    required this.today,
    required this.old,
  });

  final List<IncomeSource> sources;
  final CivilDay today;
  final ExpectedIncome? old;

  @override
  State<_ExpectedDialog> createState() => _ExpectedDialogState();
}

class _ExpectedDialogState extends State<_ExpectedDialog> {
  late final _amount = TextEditingController(
    text: '${widget.old?.amountMinor ?? ''}',
  );
  late String _source = widget.old?.sourceId ?? widget.sources.first.id;
  // Une attente en retard doit recevoir une nouvelle date.
  late CivilDay _day =
      widget.old == null || widget.old!.expectedOn < widget.today
      ? widget.today
      : widget.old!.expectedOn;
  bool _invalid = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  static DateTime _date(CivilDay d) => DateTime(d.year, d.month, d.day);

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Revenu attendu'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<String>(
            key: const Key('expected-source'),
            initialValue: _source,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Source'),
            items: [
              for (final s in widget.sources)
                DropdownMenuItem(value: s.id, child: Text(s.label)),
            ],
            onChanged: (v) => setState(() => _source = v!),
          ),
          TextField(
            key: const Key('expected-amount'),
            controller: _amount,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Montant attendu (FCFA)',
              errorText: _invalid
                  ? 'Saisissez un nombre entier positif.'
                  : null,
            ),
          ),
          ListTile(
            key: const Key('expected-date'),
            contentPadding: EdgeInsets.zero,
            title: const Text('Date prévue'),
            subtitle: Text(formatDay(_day)),
            trailing: const Icon(Icons.edit_calendar),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _date(_day),
                firstDate: _date(widget.today),
                lastDate: DateTime(
                  widget.today.year + IncomeService.maxYearsAhead,
                  12,
                  31,
                ),
              );
              if (picked != null) {
                setState(
                  () => _day = CivilDay(picked.year, picked.month, picked.day),
                );
              }
            },
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Annuler'),
      ),
      FilledButton(
        onPressed: () {
          final amount = parseXafInput(_amount.text);
          if (amount == null || amount.isZero) {
            setState(() => _invalid = true);
            return;
          }
          Navigator.of(context).pop((
            sourceId: _source,
            amountMinor: amount.minor,
            expectedOn: _day,
          ));
        },
        child: const Text('Enregistrer'),
      ),
    ],
  );
}
