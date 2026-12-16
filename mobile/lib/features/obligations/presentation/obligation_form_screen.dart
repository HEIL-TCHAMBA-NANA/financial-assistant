import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/time/civil_time_zone.dart';
import 'package:financial_assistant/core/ui/data_revision.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/obligations/domain/obligation.dart';
import 'package:financial_assistant/features/obligations/presentation/messages.dart';
import 'package:financial_assistant/features/obligations/presentation/obligation_providers.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

/// Nouvelle dette ou nouveau prêt, ou remboursement si [obligation] est
/// fournie (US-069 à US-073).
class ObligationFormScreen extends ConsumerStatefulWidget {
  const ObligationFormScreen({super.key, this.obligationId});

  final String? obligationId;

  @override
  ConsumerState<ObligationFormScreen> createState() => _FormState();
}

class _FormState extends ConsumerState<ObligationFormScreen> {
  // Clé fixée par formulaire : une nouvelle tentative rejoue la commande.
  final _key = 'ui-${const SecureUuidGenerator().newId()}';
  final _amount = TextEditingController();
  final _charges = TextEditingController();
  final _note = TextEditingController();
  String _name = '';
  ObligationKind _kind = ObligationKind.debt;
  bool _existing = false;
  String? _walletId;
  String? _envelopeId;
  DateTime _day = DateTime.now();
  DateTime? _fixedOccurredAt;
  CivilDay? _dueOn;
  bool _busy = false;
  String? _error;

  bool get _isPayment => widget.obligationId != null;

  @override
  void dispose() {
    _amount.dispose();
    _charges.dispose();
    _note.dispose();
    super.dispose();
  }

  /// Aujourd'hui = maintenant ; jour passé = midi à Douala. Fixée au premier
  /// envoi (idempotence).
  DateTime _occurredAt() => _fixedOccurredAt ??= () {
    final now = DateTime.now();
    if (DateUtils.isSameDay(now, _day)) return now.toUtc();
    return DateTime.utc(
      _day.year,
      _day.month,
      _day.day,
      12,
    ).subtract(CivilTimeZone.africaDouala.offset);
  }();

  bool _hasCharges(ObligationKind kind) =>
      !_existing &&
      (_isPayment
          ? kind == ObligationKind.debt
          : kind == ObligationKind.receivable);

  Future<void> _submit(
    ObligationKind kind, {
    bool confirmNegative = false,
    String? reason,
  }) async {
    final amount = parseXafInput(_amount.text);
    final chargesText = _hasCharges(kind) ? _charges.text.trim() : '';
    final charges = chargesText.isEmpty ? null : parseXafInput(chargesText);
    final problem =
        amount == null ||
            amount.isZero ||
            (chargesText.isNotEmpty && charges == null)
        ? 'Saisissez un montant entier de FCFA supérieur à 0.'
        : !_isPayment && _name.trim().isEmpty
        ? 'Indiquez la personne ou l\'organisme.'
        : !_existing && _walletId == null
        ? 'Choisissez un portefeuille.'
        : null;
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    var confirm = confirmNegative;
    var why = reason;
    try {
      while (true) {
        try {
          await _send(kind, amount!, charges, confirm, why);
          break;
        } on ObligationException catch (e) {
          if (e.code !=
                  ObligationErrorCode.negativeBalanceConfirmationRequired ||
              !mounted) {
            rethrow;
          }
          confirm = await confirmDialog(
            context,
            title: 'Le solde deviendra négatif',
            message:
                'Une opération réellement effectuée est toujours enregistrée, '
                'mais un rapprochement vous sera demandé.',
            confirmLabel: 'Confirmer',
          );
          if (!confirm) return;
        } on BudgetException catch (e) {
          if (e.code != BudgetErrorCode.derogationRequired ||
              why != null ||
              !mounted) {
            rethrow;
          }
          why = await askDerogationReason(context);
          if (why == null) return;
        }
      }
      if (!mounted) return;
      ref.read(dataRevisionProvider.notifier).bump();
      popWithMessage(context, 'Enregistré.');
    } on Exception catch (e) {
      if (mounted) setState(() => _error = obligationErrorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _send(
    ObligationKind kind,
    Money amount,
    Money? charges,
    bool confirm,
    String? reason,
  ) async {
    final owner = await ref.read(ownerProvider.future);
    final service = ref.read(obligationServiceProvider);
    if (_isPayment) {
      await service.pay(
        ownerId: owner,
        idempotencyKey: _key,
        obligationId: widget.obligationId!,
        walletId: _walletId!,
        amount: amount,
        charges: charges,
        occurredAt: _occurredAt(),
        envelopeId: kind == ObligationKind.debt ? _envelopeId : null,
        confirmNegativeBalance: confirm,
        derogationReason: reason,
      );
    } else {
      await service.create(
        ownerId: owner,
        idempotencyKey: _key,
        kind: kind,
        counterparty: _name,
        amount: amount,
        fee: charges,
        occurredAt: _occurredAt(),
        walletId: _existing ? null : _walletId,
        envelopeId: _existing ? null : _envelopeId,
        dueOn: _dueOn,
        note: _note.text.trim().isEmpty ? null : _note.text,
        confirmNegativeBalance: confirm,
        derogationReason: reason,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final choices = ref.watch(obligationChoicesProvider).value;
    final obligation = ref
        .watch(obligationReportProvider)
        .value
        ?.items
        .where((o) => o.id == widget.obligationId)
        .firstOrNull;
    final ready = choices != null && (!_isPayment || obligation != null);
    final kind = obligation?.kind ?? _kind;
    final debt = kind == ObligationKind.debt;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          !_isPayment
              ? 'Nouvelle dette ou nouveau prêt'
              : debt
              ? 'Rembourser ma dette'
              : 'Remboursement reçu',
        ),
      ),
      body: !ready
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (obligation == null)
                  ..._creationHeader(choices.counterparties, debt)
                else
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(obligation.counterparty.label),
                    subtitle: Text(
                      'Reste dû : ${formatMoney(obligation.remaining)}',
                    ),
                    trailing: TextButton(
                      key: const Key('obl-all'),
                      onPressed: () => setState(
                        () => _amount.text = '${obligation.remaining.minor}',
                      ),
                      child: const Text('Tout régler'),
                    ),
                  ),
                TextField(
                  key: const Key('obl-amount'),
                  controller: _amount,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: _existing ? 'Montant encore dû' : 'Montant',
                    suffixText: 'FCFA',
                  ),
                ),
                if (_hasCharges(kind))
                  TextField(
                    key: const Key('obl-charges'),
                    controller: _charges,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: debt
                          ? 'Intérêts et frais en plus (facultatif)'
                          : 'Frais d\'envoi en plus (facultatif)',
                      helperText: 'Comptés comme une dépense.',
                      suffixText: 'FCFA',
                    ),
                  ),
                if (!_existing) ..._moneyFields(choices, kind, debt),
                _dateTile(
                  key: 'obl-date',
                  title: _existing ? 'Situation au' : 'Date réelle',
                  day: CivilDay(_day.year, _day.month, _day.day),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _day,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      setState(() {
                        _day = picked;
                        _fixedOccurredAt = null;
                      });
                    }
                  },
                ),
                if (!_isPayment) ...[
                  _dateTile(
                    key: 'obl-due',
                    title: 'Échéance (facultative)',
                    day: _dueOn,
                    onClear: () => setState(() => _dueOn = null),
                    onTap: () async {
                      final picked = await pickDueDate(context, _dueOn);
                      if (picked != null) setState(() => _dueOn = picked);
                    },
                  ),
                  TextField(
                    key: const Key('obl-note'),
                    controller: _note,
                    maxLength: 280,
                    minLines: 1,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Note (facultative)',
                    ),
                  ),
                ],
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                FilledButton(
                  key: const Key('obl-submit'),
                  onPressed: _busy ? null : () => _submit(kind),
                  child: const Text('Enregistrer'),
                ),
              ],
            ),
    );
  }

  List<Widget> _creationHeader(List<Counterparty> known, bool debt) => [
    SegmentedButton<ObligationKind>(
      key: const Key('obl-kind'),
      segments: const [
        ButtonSegment(value: ObligationKind.debt, label: Text('Je dois')),
        ButtonSegment(
          value: ObligationKind.receivable,
          label: Text('On me doit'),
        ),
      ],
      selected: {_kind},
      onSelectionChanged: (s) => setState(() {
        _kind = s.first;
        _envelopeId = null;
      }),
    ),
    Autocomplete<String>(
      optionsBuilder: (v) => v.text.trim().isEmpty
          ? const []
          : known
                .map((c) => c.label)
                .where(
                  (l) => l.toLowerCase().contains(v.text.trim().toLowerCase()),
                ),
      onSelected: (v) => _name = v,
      fieldViewBuilder: (context, controller, focus, _) => TextField(
        key: const Key('obl-name'),
        controller: controller,
        focusNode: focus,
        maxLength: 60,
        decoration: const InputDecoration(labelText: 'Personne ou organisme'),
        onChanged: (v) => _name = v,
      ),
    ),
    SwitchListTile(
      key: const Key('obl-existing'),
      contentPadding: EdgeInsets.zero,
      title: const Text('Existait déjà avant l\'application'),
      subtitle: const Text('Aucun portefeuille n\'est modifié.'),
      value: _existing,
      onChanged: (v) => setState(() => _existing = v),
    ),
  ];

  List<Widget> _moneyFields(
    ObligationChoices choices,
    ObligationKind kind,
    bool debt,
  ) => [
    DropdownButtonFormField<String>(
      key: const Key('obl-wallet'),
      isExpanded: true,
      initialValue: _walletId,
      decoration: InputDecoration(
        labelText: debt == _isPayment
            ? 'Portefeuille débité'
            : 'Portefeuille qui reçoit l\'argent',
      ),
      items: [
        for (final Wallet w in choices.wallets)
          DropdownMenuItem(value: w.id, child: Text(w.label)),
      ],
      onChanged: (v) => setState(() => _walletId = v),
    ),
    if (_isPayment && !debt)
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text(
          'L\'argent retourne à l\'enveloppe qui avait payé le prêt. Ce n\'est '
          'pas un revenu.',
        ),
      )
    else
      DropdownButtonFormField<String?>(
        // Le choix par défaut dépend de la nature : le champ est recréé.
        key: Key('obl-envelope-${kind.code}'),
        isExpanded: true,
        initialValue: _envelopeId,
        decoration: const InputDecoration(labelText: 'Enveloppe'),
        items: [
          DropdownMenuItem(
            child: Text(
              _isPayment
                  ? 'Personal Usage (par défaut)'
                  : debt
                  ? 'Non affecté (par défaut)'
                  : 'Help (par défaut)',
            ),
          ),
          for (final Envelope e in choices.envelopes)
            DropdownMenuItem(
              value: e.id,
              child: Text(e.isMain ? e.label : 'Savings › ${e.label}'),
            ),
        ],
        onChanged: (v) => setState(() => _envelopeId = v),
      ),
  ];

  Widget _dateTile({
    required String key,
    required String title,
    required CivilDay? day,
    required VoidCallback onTap,
    VoidCallback? onClear,
  }) => ListTile(
    key: Key(key),
    contentPadding: EdgeInsets.zero,
    leading: const Icon(Icons.event),
    title: Text(title),
    subtitle: Text(day == null ? 'Aucune' : shortDay(day)),
    trailing: onClear != null && day != null
        ? IconButton(
            tooltip: 'Retirer l\'échéance',
            icon: const Icon(Icons.clear),
            onPressed: onClear,
          )
        : const Icon(Icons.edit_calendar),
    onTap: onTap,
  );
}

Future<CivilDay?> pickDueDate(BuildContext context, CivilDay? current) async {
  final now = DateTime.now();
  final picked = await showDatePicker(
    context: context,
    initialDate: current == null
        ? now
        : DateTime(current.year, current.month, current.day),
    firstDate: DateTime(2000),
    lastDate: DateTime(now.year + 30, 12, 31),
    helpText: 'Échéance',
  );
  return picked == null
      ? null
      : CivilDay(picked.year, picked.month, picked.day);
}
