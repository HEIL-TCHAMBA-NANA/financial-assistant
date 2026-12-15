import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/budget/application/budget_service.dart';
import 'package:financial_assistant/features/budget/domain/adjustment.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/budget/presentation/budget_providers.dart';
import 'package:financial_assistant/features/budget/presentation/cycle_screen.dart';
import 'package:financial_assistant/features/budget/presentation/messages.dart';

/// Répartir autrement un revenu exceptionnel (US-050) : part des parts de la
/// politique, montre avant et après, n'écrit qu'après accord. La méthode ne
/// fixe pas d'autres pourcentages : aucun n'est suggéré.
class AlternativeScreen extends ConsumerStatefulWidget {
  const AlternativeScreen({required this.transactionId, super.key});

  final String transactionId;

  @override
  ConsumerState<AlternativeScreen> createState() => _AlternativeState();
}

class _AlternativeState extends ConsumerState<AlternativeScreen> {
  final _fields = <String, TextEditingController>{};
  bool _busy = false;

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _field(IncomeAllocation a, String id) =>
      _fields.putIfAbsent(
        id,
        () => TextEditingController(text: _percent(a.basisPoints[id]!)),
      );

  static String _percent(int bp) => bp % 100 == 0
      ? '${bp ~/ 100}'
      : (bp / 100).toStringAsFixed(2).replaceAll('.', ',');

  /// « 12 » ou « 12,5 » en points de base ; `null` si illisible.
  static int? _parse(String text) {
    final m = RegExp(r'^(\d{1,3})(?:[.,](\d{1,2}))?$').firstMatch(text.trim());
    if (m == null) return null;
    return int.parse(m.group(1)!) * 100 +
        int.parse((m.group(2) ?? '').padRight(2, '0'));
  }

  Map<String, int>? _values(IncomeAllocation a) {
    final out = <String, int>{};
    for (final id in a.shares.keys) {
      final v = _parse(_field(a, id).text);
      if (v == null) return null;
      out[id] = v;
    }
    return out;
  }

  Future<void> _apply(Map<String, int> values, {String? reason}) async {
    if (reason == null) {
      final ok = await confirmDialog(
        context,
        title: 'Appliquer cette répartition ?',
        message:
            'Elle ne concerne que ce revenu et ne se fait qu\'une fois. Votre '
            'politique de répartition ne change pas.',
        confirmLabel: 'Appliquer',
      );
      if (!ok || !mounted) return;
    }
    setState(() => _busy = true);
    try {
      final owner = await ref.read(ownerProvider.future);
      await ref
          .read(adjustmentServiceProvider)
          .applyAlternative(
            ownerId: owner,
            idempotencyKey: 'ui-${const SecureUuidGenerator().newId()}',
            transactionId: widget.transactionId,
            basisPoints: values,
            derogationReason: reason,
          );
      if (!mounted) return;
      refreshBudget(ref);
      popWithMessage(context, 'Répartition appliquée à ce revenu.');
    } on BudgetException catch (e) {
      if (!mounted) return;
      if (e.code == BudgetErrorCode.derogationRequired && reason == null) {
        final text = await askDerogationReason(context);
        if (text != null && mounted) await _apply(values, reason: text);
        return;
      }
      showMessage(context, budgetErrorMessage(e));
    } on Exception catch (e) {
      if (mounted) showMessage(context, budgetErrorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final allocation = ref.watch(
      incomeAllocationProvider(widget.transactionId),
    );
    final overview = ref.watch(budgetOverviewProvider).value;
    final envelopes = [
      for (final b in overview?.envelopes ?? const <EnvelopeBalance>[])
        b.envelope,
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Répartir autrement')),
      body: allocation.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(budgetErrorMessage(e))),
        data: (a) => a == null || a.cancelled || a.hasAlternative
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    budgetErrorText(BudgetErrorCode.alternativeUnavailable),
                  ),
                ),
              )
            : _form(a, envelopes),
      ),
    );
  }

  Widget _form(IncomeAllocation a, List<Envelope> envelopes) {
    final values = _values(a);
    final sum = values?.values.fold<int>(0, (t, v) => t + v);
    final valid = sum == 10000;
    final target = valid ? a.sharesWith(values!) : null;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Revenu de ${formatXaf(BigInt.from(a.total))}. Modifiez les parts '
          'pour ce revenu seulement. Baisser la part de Savings demande une '
          'justification.',
        ),
        const SizedBox(height: 12),
        for (final id in a.shares.keys)
          TextField(
            key: Key('alt-${envelopeName(envelopes, id)}'),
            controller: _field(a, id),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: envelopeName(envelopes, id),
              suffixText: '%',
              helperText:
                  'Actuel ${formatXaf(BigInt.from(a.shares[id]!))}'
                  '${target == null ? '' : ' → ${formatXaf(BigInt.from(target[id]!))}'}',
            ),
          ),
        const SizedBox(height: 12),
        Text(
          values == null
              ? 'Saisissez un pourcentage pour chaque enveloppe.'
              : 'Total : ${_percent(sum!)} %'
                    '${valid ? '' : ' — il doit faire 100 %'}',
          key: const Key('alt-total'),
        ),
        const SizedBox(height: 12),
        FilledButton(
          key: const Key('alt-apply'),
          onPressed: _busy || !valid ? null : () => _apply(values!),
          child: const Text('Appliquer à ce revenu'),
        ),
      ],
    );
  }
}
