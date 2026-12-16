import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/data_revision.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/features/coach/application/habit_service.dart';
import 'package:financial_assistant/features/coach/domain/habits.dart';
import 'package:financial_assistant/features/coach/presentation/alert_texts.dart';
import 'package:financial_assistant/features/coach/presentation/coach_providers.dart';
import 'package:financial_assistant/features/wallets/domain/text_rules.dart';
import 'package:financial_assistant/features/wallets/domain/wallet_error.dart';

/// Bilan de la semaine ou du mois (US-101, US-102) : une lecture, puis une
/// confirmation. Ne clôture rien et n'enregistre aucune opération.
class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({required this.kind, super.key});

  final ReviewKind kind;

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  final _note = TextEditingController();
  String? _error;
  var _busy = false;

  bool get _monthly => widget.kind == ReviewKind.cycle;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _confirm(ReviewReport r) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    String? error;
    try {
      final owner = await ref.read(ownerProvider.future);
      await ref
          .read(habitServiceProvider)
          .confirmReview(owner, r.kind, r.period.start, note: _note.text);
      ref.read(dataRevisionProvider.notifier).bump();
    } on WalletException {
      error = 'Note invalide : $maxNoteChars caractères au plus.';
    } on ArgumentError {
      // La période a changé pendant la lecture.
      ref.read(dataRevisionProvider.notifier).bump();
      error = 'La période a changé. Relisez le bilan.';
    } on Exception {
      error = 'Une erreur est survenue. Rien n\'a été modifié.';
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_monthly ? 'Bilan du mois' : 'Bilan de la semaine'),
    ),
    body: ref
        .watch(reviewProvider(widget.kind))
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => const Center(
            child: Text('Une erreur est survenue. Rien n\'a été modifié.'),
          ),
          data: _body,
        ),
  );

  Widget _line(String key, String title, String value) => ListTile(
    key: Key(key),
    dense: true,
    title: Text(title),
    subtitle: Text(value),
  );

  Widget _body(ReviewReport r) {
    final f = r.facts;
    final theme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        ListTile(
          title: Text(
            'Du ${alertDay(r.period.start)} au ${alertDay(r.period.end)}',
            style: theme.titleMedium,
          ),
          subtitle: Text(
            !_monthly
                ? 'Vérifiez vos soldes, puis relisez la semaine.'
                : f.closed
                ? 'Ce cycle est clôturé. Le bilan ne change rien.'
                : 'Ce bilan ne clôture pas le cycle et ne déplace pas '
                      'd\'argent. La clôture se fait dans « Cycle ».',
          ),
        ),
        _line('review-income', 'Revenus', formatXaf(f.income)),
        _line('review-expenses', 'Dépenses', formatXaf(f.expenses)),
        _line('review-result', 'Différence', formatXaf(f.income - f.expenses)),
        _line(
          'review-days',
          'Jours couverts',
          '${r.coveredDays} sur ${r.days}',
        ),
        _line(
          'review-savings',
          'Retraits de Savings',
          f.withdrawals == 0
              ? 'Aucun'
              : '${f.withdrawals}, pour ${formatXaf(f.withdrawn)}',
        ),
        if (f.caps case final caps? when caps.total > 0)
          _line(
            'review-caps',
            'Plafonds respectés',
            '${caps.kept} sur ${caps.total}',
          ),
        if (f.fundedGoals case final int n)
          _line('review-goals', 'Objectifs en cours alimentés', '$n'),
        const Divider(),
        ListTile(title: Text('Soldes à vérifier', style: theme.titleSmall)),
        for (final w in r.wallets)
          ListTile(
            key: Key('review-wallet-${w.label}'),
            leading: Icon(
              w.checked
                  ? Icons.check_circle_outline
                  : Icons.radio_button_unchecked,
            ),
            title: Text(w.label),
            subtitle: Text(
              w.checked ? 'Vérifié' : 'Pas vérifié depuis le début',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/wallets/${w.id}/reconcile'),
          ),
        const Divider(),
        if (r.done case final done?)
          ListTile(
            key: const Key('review-done'),
            leading: const Icon(Icons.check_circle_outline),
            title: Text('Bilan fait le ${formatDateTime(done.at)}'),
            subtitle: done.note == null ? null : Text(done.note!),
          )
        else
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  key: const Key('review-note'),
                  controller: _note,
                  minLines: 1,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: 'Ce que je retiens (facultatif)',
                    errorText: _error,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  key: const Key('review-confirm'),
                  onPressed: _busy ? null : () => _confirm(r),
                  child: const Text('Bilan fait'),
                ),
              ],
            ),
          ),
        if (r.previous.isNotEmpty)
          ExpansionTile(
            key: const Key('previous-reviews'),
            title: Text('Bilans précédents (${r.previous.length})'),
            children: [
              for (final p in r.previous)
                ListTile(
                  dense: true,
                  title: Text('À partir du ${alertDay(p.start)}'),
                  subtitle: Text(p.note ?? 'Sans note'),
                ),
            ],
          ),
      ],
    );
  }
}
