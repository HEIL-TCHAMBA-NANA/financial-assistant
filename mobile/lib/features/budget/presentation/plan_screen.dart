import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/budget/application/plan_service.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/budget/domain/plan.dart';
import 'package:financial_assistant/features/budget/presentation/budget_providers.dart';
import 'package:financial_assistant/features/budget/presentation/cycle_screen.dart';
import 'package:financial_assistant/features/budget/presentation/messages.dart';

/// Explication d'une alerte (US-055) : chiffres, cause, aucun blocage.
String alertText(PlanReport r, PlanProgress p) {
  final name = planLineName(r, p);
  final percent = p.consumed * BigInt.from(100) ~/ BigInt.from(p.capMinor!);
  return p.level == AlertLevel.limit
      ? '$name : plafond atteint ($percent %). ${formatXaf(p.consumed)} '
            'dépensés pour un plafond de '
            '${formatXaf(BigInt.from(p.capMinor!))}.'
      : '$name : $percent % du plafond de '
            '${formatXaf(BigInt.from(p.capMinor!))}.';
}

String planLineName(PlanReport r, PlanProgress p) {
  final envelope = envelopeName(r.envelopes, p.envelopeId);
  if (p.categoryId == null) return envelope;
  return '$envelope › ${_categoryName(r, p.categoryId!)}';
}

String _categoryName(PlanReport r, String id) =>
    r.categories.where((c) => c.id == id).firstOrNull?.label ?? 'Catégorie';

/// Budget prévu, plafonds et suivi (US-053 à US-055, V0.3 lot 1). Un plan
/// ne déplace pas d'argent ; un plafond alerte sans jamais bloquer.
class PlanScreen extends ConsumerStatefulWidget {
  const PlanScreen({super.key});

  @override
  ConsumerState<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends ConsumerState<PlanScreen> {
  bool _next = false;
  bool _busy = false;

  static String _key() => 'ui-${const SecureUuidGenerator().newId()}';

  Future<void> _run(
    Future<void> Function(String owner) action,
    String done,
  ) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action(await ref.read(ownerProvider.future));
      if (!mounted) return;
      refreshBudget(ref);
      showMessage(context, done);
    } on Exception catch (e) {
      if (mounted) showMessage(context, budgetErrorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save(PlanReport r, List<PlanLine> lines) => _run(
    (owner) => ref
        .read(planServiceProvider)
        .savePlan(
          ownerId: owner,
          idempotencyKey: _key(),
          cycleStart: r.cycle.start,
          expectedVersion: r.version,
          lines: lines,
        ),
    'Budget enregistré. Aucun argent n\'a été déplacé.',
  );

  Future<void> _edit(
    PlanReport r,
    String envelopeId, [
    String? categoryId,
  ]) async {
    final lines = r.plan?.lines ?? const <PlanLine>[];
    bool same(PlanLine l) =>
        l.envelopeId == envelopeId && l.categoryId == categoryId;
    final old = lines.where(same).firstOrNull;
    final edited = await showDialog<_LineEdit>(
      context: context,
      builder: (_) => _LineDialog(
        title: categoryId == null
            ? envelopeName(r.envelopes, envelopeId)
            : _categoryName(r, categoryId),
        planned: old?.plannedMinor,
        cap: old?.capMinor,
        canRemove: old != null,
      ),
    );
    if (edited == null || !mounted) return;
    await _save(r, [
      for (final l in lines)
        // Retirer une enveloppe retire aussi le détail de ses catégories.
        if (!same(l) &&
            !(edited.remove &&
                categoryId == null &&
                l.envelopeId == envelopeId))
          l,
      if (!edited.remove)
        PlanLine(
          envelopeId: envelopeId,
          categoryId: categoryId,
          plannedMinor: edited.planned,
          capMinor: edited.cap,
        ),
    ]);
  }

  Future<void> _addCategory(PlanReport r, String envelopeId) async {
    final used = {
      for (final l in r.plan?.lines ?? const <PlanLine>[])
        if (l.envelopeId == envelopeId) l.categoryId,
    };
    final id = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Choisir une catégorie'),
        children: [
          for (final c in r.categories)
            if (!c.archived && !used.contains(c.id))
              SimpleDialogOption(
                key: Key('pick-${c.label}'),
                onPressed: () => Navigator.of(context).pop(c.id),
                child: Text(c.essential ? '${c.label} (essentielle)' : c.label),
              ),
        ],
      ),
    );
    if (id != null && mounted) await _edit(r, envelopeId, id);
  }

  /// Reprend le dernier plan, sans les éléments archivés depuis.
  Future<void> _copyPrevious(PlanReport r) {
    final envelopes = {
      for (final e in r.envelopes)
        if (!e.archived) e.id,
    };
    final categories = {
      for (final c in r.categories)
        if (!c.archived) c.id,
    };
    return _save(r, [
      for (final l in r.previousPlan!.lines)
        if (envelopes.contains(l.envelopeId) &&
            (l.categoryId == null || categories.contains(l.categoryId)))
          l,
    ]);
  }

  Future<void> _thresholds(PlanReport r) async {
    final picked = await showDialog<AlertThresholds>(
      context: context,
      builder: (_) => _ThresholdDialog(r.thresholds),
    );
    if (picked == null || !mounted) return;
    await _run(
      (owner) => ref
          .read(planServiceProvider)
          .changeThresholds(
            ownerId: owner,
            idempotencyKey: _key(),
            thresholds: picked,
          ),
      'Seuils enregistrés.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final report = ref.watch(planReportProvider(_next));
    final loaded = report.value;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Budget du cycle'),
        actions: [
          IconButton(
            key: const Key('plan-thresholds'),
            tooltip: 'Seuils d\'alerte',
            icon: const Icon(Icons.notifications_outlined),
            onPressed: loaded == null || _busy
                ? null
                : () => _thresholds(loaded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('En cours')),
                ButtonSegment(value: true, label: Text('Suivant')),
              ],
              selected: {_next},
              onSelectionChanged: _busy
                  ? null
                  : (s) => setState(() => _next = s.single),
            ),
          ),
          Expanded(
            child: report.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(budgetErrorMessage(e))),
              data: _body,
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(PlanReport r) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        ListTile(
          title: Text('Cycle ${formatCycle(r.cycle)}'),
          subtitle: Text(
            '${r.current ? '${r.elapsedPercent} % du cycle écoulé. ' : ''}'
            'Un budget est une prévision : il ne déplace pas d\'argent et ne '
            'bloque aucune dépense.',
          ),
        ),
        for (final p in r.alerts)
          ListTile(
            key: Key('alert-${planLineName(r, p)}'),
            leading: Icon(
              p.level == AlertLevel.limit
                  ? Icons.error_outline
                  : Icons.warning_amber_outlined,
              color: p.level == AlertLevel.limit
                  ? theme.colorScheme.error
                  : null,
            ),
            title: Text(alertText(r, p)),
          ),
        if (r.plan == null && r.previousPlan != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: OutlinedButton.icon(
              key: const Key('plan-copy'),
              onPressed: _busy ? null : () => _copyPrevious(r),
              icon: const Icon(Icons.copy),
              label: const Text('Reprendre le dernier budget'),
            ),
          ),
        // Enveloppes principales d'abord, sous-enveloppes de Savings ensuite.
        for (final main in [true, false])
          for (final e in r.envelopes)
            if (e.isMain == main && (!e.archived || r.of(e.id) != null))
              _envelopeCard(r, e),
      ],
    );
  }

  Widget _envelopeCard(PlanReport r, Envelope e) {
    final main = r.of(e.id);
    final planned = main?.plannedMinor != null;
    final details = [
      for (final p in r.progress)
        if (p.envelopeId == e.id && p.categoryId != null) p,
    ];
    final name = envelopeName(r.envelopes, e.id);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _line(
            key: Key('plan-$name'),
            name: name,
            p: main,
            onTap: _busy ? null : () => _edit(r, e.id),
          ),
          for (final p in details)
            Padding(
              padding: const EdgeInsets.only(left: 16),
              child: _line(
                key: Key('plan-${planLineName(r, p)}'),
                name: _categoryName(r, p.categoryId!),
                p: p,
                // Une catégorie se prévoit dans une enveloppe prévue.
                onTap: _busy || !planned
                    ? null
                    : () => _edit(r, e.id, p.categoryId),
              ),
            ),
          if (planned && !e.archived)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: Key('plan-add-$name'),
                onPressed: _busy ? null : () => _addCategory(r, e.id),
                icon: const Icon(Icons.add),
                label: const Text('Détailler une catégorie'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _line({
    required Key key,
    required String name,
    required PlanProgress? p,
    required VoidCallback? onTap,
  }) {
    final consumed = p?.consumed ?? BigInt.zero;
    final planned = p?.plannedMinor;
    final remaining = p?.remaining;
    final text = [
      'Dépensé ${formatXaf(consumed)}',
      if (planned == null)
        'rien de prévu'
      else ...[
        'prévu ${formatXaf(BigInt.from(planned))}',
        remaining!.isNegative
            ? 'dépassé de ${formatXaf(-remaining)}'
            : 'reste ${formatXaf(remaining)}',
      ],
      if (p?.capMinor case final int cap)
        'plafond ${formatXaf(BigInt.from(cap))}',
    ].join(' · ');
    return ListTile(
      key: key,
      title: Text(name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(text),
          if (planned != null && planned > 0)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: LinearProgressIndicator(
                value: (consumed.toDouble() / planned).clamp(0.0, 1.0),
                semanticsLabel: 'Part du budget dépensée',
              ),
            ),
        ],
      ),
      trailing: onTap == null ? null : const Icon(Icons.edit_outlined),
      onTap: onTap,
    );
  }
}

typedef _LineEdit = ({int planned, int? cap, bool remove});

class _LineDialog extends StatefulWidget {
  const _LineDialog({
    required this.title,
    required this.planned,
    required this.cap,
    required this.canRemove,
  });

  final String title;
  final int? planned;
  final int? cap;
  final bool canRemove;

  @override
  State<_LineDialog> createState() => _LineDialogState();
}

class _LineDialogState extends State<_LineDialog> {
  late final _planned = TextEditingController(text: '${widget.planned ?? ''}');
  late final _cap = TextEditingController(text: '${widget.cap ?? ''}');
  String? _error;

  @override
  void dispose() {
    _planned.dispose();
    _cap.dispose();
    super.dispose();
  }

  void _submit() {
    final planned = parseXafInput(_planned.text);
    final hasCap = _cap.text.trim().isNotEmpty;
    final cap = hasCap ? parseXafInput(_cap.text) : null;
    if (planned == null || (hasCap && (cap == null || cap.isZero))) {
      setState(
        () => _error =
            'Saisissez des montants entiers de FCFA. Le plafond peut rester '
            'vide, mais pas valoir 0.',
      );
      return;
    }
    Navigator.of(context)
        .pop((planned: planned.minor, cap: cap?.minor, remove: false));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const Key('plan-amount'),
            controller: _planned,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Montant prévu (FCFA)',
            ),
          ),
          TextField(
            key: const Key('plan-cap'),
            controller: _cap,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Plafond (facultatif)',
              helperText: 'Vous alerte, sans jamais bloquer une dépense.',
              helperMaxLines: 2,
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
    ),
    actions: [
      if (widget.canRemove)
        TextButton(
          key: const Key('plan-remove'),
          onPressed: () =>
              Navigator.of(context).pop((planned: 0, cap: null, remove: true)),
          child: const Text('Retirer'),
        ),
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Annuler'),
      ),
      FilledButton(onPressed: _submit, child: const Text('Enregistrer')),
    ],
  );
}

class _ThresholdDialog extends StatefulWidget {
  const _ThresholdDialog(this.current);

  final AlertThresholds current;

  @override
  State<_ThresholdDialog> createState() => _ThresholdDialogState();
}

class _ThresholdDialogState extends State<_ThresholdDialog> {
  late final _warning = TextEditingController(
    text: '${widget.current.warning}',
  );
  late final _limit = TextEditingController(text: '${widget.current.limit}');

  @override
  void dispose() {
    _warning.dispose();
    _limit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Seuils d\'alerte'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('En pour cent de chaque plafond.'),
        TextField(
          key: const Key('threshold-warning'),
          controller: _warning,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Première alerte (%)'),
        ),
        TextField(
          key: const Key('threshold-limit'),
          controller: _limit,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Plafond atteint (%)'),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Annuler'),
      ),
      FilledButton(
        // Valeur illisible : 0, refusée par le service avec son message.
        onPressed: () => Navigator.of(context).pop(
          AlertThresholds(
            warning: int.tryParse(_warning.text.trim()) ?? 0,
            limit: int.tryParse(_limit.text.trim()) ?? 0,
          ),
        ),
        child: const Text('Enregistrer'),
      ),
    ],
  );
}
