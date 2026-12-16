import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/time/civil_time_zone.dart';
import 'package:financial_assistant/core/ui/data_revision.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/planning/application/recurrence_service.dart';
import 'package:financial_assistant/features/planning/domain/recurrence.dart';
import 'package:financial_assistant/features/planning/presentation/messages.dart';
import 'package:financial_assistant/features/planning/presentation/planning_providers.dart';
import 'package:financial_assistant/features/transactions/domain/operation.dart';

/// Une échéance à traiter : confirmer l'opération réelle, relier une
/// opération déjà saisie, ou ignorer (AC-078-01).
class OccurrenceScreen extends ConsumerStatefulWidget {
  const OccurrenceScreen({
    required this.recurrenceId,
    required this.dueOn,
    super.key,
  });

  final String recurrenceId;
  final CivilDay dueOn;

  @override
  ConsumerState<OccurrenceScreen> createState() => _OccurrenceState();
}

class _OccurrenceState extends ConsumerState<OccurrenceScreen> {
  final _amount = TextEditingController();
  final _fee = TextEditingController();
  final _note = TextEditingController();
  final _key = 'ui-${const SecureUuidGenerator().newId()}';
  late final CivilDay _today = ref.read(recurrenceServiceProvider).today();

  /// Date réelle : celle de l'échéance si elle est passée, sinon aujourd'hui.
  late CivilDay _day = widget.dueOn < _today ? widget.dueOn : _today;
  DateTime? _fixedAt;
  String? _walletId;
  bool _loaded = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _fee.dispose();
    _note.dispose();
    super.dispose();
  }

  /// Aujourd'hui : maintenant. Jour passé : midi. Fixée au premier envoi
  /// pour qu'une nouvelle tentative soit identique.
  DateTime _occurredAt() => _fixedAt ??= _day == _today
      ? DateTime.now().toUtc()
      : DateTime.utc(
          _day.year,
          _day.month,
          _day.day,
          12,
        ).subtract(CivilTimeZone.africaDouala.offset);

  void _done(String message) {
    ref.read(dataRevisionProvider.notifier).bump();
    if (mounted) popWithMessage(context, message);
  }

  Future<void> _run(
    Future<String?> Function(RecurrenceService service, String owner) action,
  ) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final message = await action(
        ref.read(recurrenceServiceProvider),
        await ref.read(ownerProvider.future),
      );
      if (message != null) _done(message);
    } on Exception catch (e) {
      if (mounted) setState(() => _error = planningErrorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirm() => _run((service, owner) async {
    final amount = parseXafInput(_amount.text);
    final feeText = _fee.text.trim();
    final fee = feeText.isEmpty ? null : parseXafInput(feeText);
    if (amount == null ||
        amount.isZero ||
        (feeText.isNotEmpty && fee == null)) {
      setState(
        () => _error = 'Saisissez un montant entier de FCFA supérieur à 0.',
      );
      return null;
    }
    final wallet = _walletId;
    if (wallet == null) {
      setState(() => _error = 'Choisissez un portefeuille.');
      return null;
    }
    var negative = false;
    String? reason;
    while (true) {
      try {
        await service.confirm(
          ownerId: owner,
          idempotencyKey: _key,
          recurrenceId: widget.recurrenceId,
          dueOn: widget.dueOn,
          walletId: wallet,
          amount: amount,
          fee: fee,
          occurredAt: _occurredAt(),
          note: _note.text.trim().isEmpty ? null : _note.text,
          confirmNegativeBalance: negative,
          derogationReason: reason,
        );
        return 'Opération enregistrée.';
      } on OperationException catch (e) {
        if (e.code != OperationErrorCode.negativeBalanceConfirmationRequired ||
            negative ||
            !mounted) {
          rethrow;
        }
        negative = await confirmDialog(
          context,
          title: 'Le solde deviendra négatif',
          message:
              'Confirmez seulement si cette dépense a réellement été faite. '
              'Un rapprochement vous sera demandé.',
          confirmLabel: 'Confirmer la dépense',
        );
        if (!negative) return null;
      } on BudgetException catch (e) {
        if (e.code != BudgetErrorCode.derogationRequired ||
            reason != null ||
            !mounted) {
          rethrow;
        }
        reason = await askDerogationReason(context);
        if (reason == null) return null;
      }
    }
  });

  Future<void> _link(RecurrenceKind kind) => _run((service, owner) async {
    final found = await service.eligible(owner, kind);
    if (!mounted) return null;
    if (found.isEmpty) {
      showMessage(context, 'Aucune opération disponible à relier.');
      return null;
    }
    final id = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Quelle opération ?'),
        children: [
          for (final o in found)
            SimpleDialogOption(
              key: Key('link-${o.transactionId}'),
              onPressed: () => Navigator.of(context).pop(o.transactionId),
              child: Text(
                '${formatXaf(BigInt.from(o.amountMinor))} · '
                '${shortDay(o.date)}',
              ),
            ),
        ],
      ),
    );
    if (id == null) return null;
    await service.link(
      ownerId: owner,
      idempotencyKey: 'ui-${const SecureUuidGenerator().newId()}',
      recurrenceId: widget.recurrenceId,
      dueOn: widget.dueOn,
      transactionId: id,
    );
    return 'Échéance reliée. L\'opération n\'a pas changé.';
  });

  Future<void> _skip() => _run((service, owner) async {
    final ok = await confirmDialog(
      context,
      title: 'Ignorer cette échéance ?',
      message:
          'Aucune opération n\'est enregistrée. Les autres échéances ne '
          'changent pas.',
      confirmLabel: 'Ignorer',
    );
    if (!ok) return null;
    await service.skip(
      ownerId: owner,
      idempotencyKey: 'ui-${const SecureUuidGenerator().newId()}',
      recurrenceId: widget.recurrenceId,
      dueOn: widget.dueOn,
    );
    return 'Échéance ignorée.';
  });

  Future<void> _pickDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(_day.year, _day.month, _day.day),
      firstDate: DateTime(2000),
      lastDate: DateTime(_today.year, _today.month, _today.day),
      helpText: 'Date réelle (pas de date future)',
    );
    if (picked != null) {
      setState(() {
        _day = CivilDay(picked.year, picked.month, picked.day);
        _fixedAt = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ref
        .watch(recurrencesProvider)
        .value
        ?.recurrences
        .where((r) => r.id == widget.recurrenceId)
        .firstOrNull;
    final choices = ref.watch(recurrenceChoicesProvider).value;
    if (r != null && choices != null && !_loaded) {
      _loaded = true;
      _amount.text = '${r.amountMinor}';
      _walletId = choices.wallets
          .where((w) => w.id == r.walletId)
          .firstOrNull
          ?.id;
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Échéance')),
      body: r == null || choices == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: _fields(r, choices),
            ),
    );
  }

  List<Widget> _fields(Recurrence r, RecurrenceChoices choices) {
    final income = r.kind == RecurrenceKind.income;
    final envelope = choices.envelopes
        .where((e) => e.id == r.envelopeId)
        .firstOrNull
        ?.label;
    final category = choices.categories
        .where((c) => c.id == r.categoryId)
        .firstOrNull
        ?.label;
    return [
      ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(r.label, style: Theme.of(context).textTheme.titleLarge),
        subtitle: Text(
          'Prévu le ${shortDay(widget.dueOn)}\n'
          'Enveloppe : '
          '${envelope ?? (income ? 'répartition standard' : 'Personal Usage')}'
          '\nCatégorie : ${category ?? 'non classée'}',
        ),
      ),
      Text(
        income
            ? 'Confirmez seulement si l\'argent est réellement arrivé.'
            : 'Confirmez seulement si la dépense est réellement faite.',
      ),
      DropdownButtonFormField<String>(
        key: const Key('occ-wallet'),
        isExpanded: true,
        initialValue: _walletId,
        decoration: const InputDecoration(labelText: 'Portefeuille'),
        items: [
          for (final w in choices.wallets)
            DropdownMenuItem(value: w.id, child: Text(w.label)),
        ],
        onChanged: (v) => setState(() => _walletId = v),
      ),
      TextField(
        key: const Key('occ-amount'),
        controller: _amount,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(
          labelText: 'Montant réel',
          suffixText: 'FCFA',
        ),
      ),
      if (!income)
        TextField(
          key: const Key('occ-fee'),
          controller: _fee,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Frais (facultatif)',
            suffixText: 'FCFA',
          ),
        ),
      ListTile(
        key: const Key('occ-date'),
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.event),
        title: const Text('Date réelle'),
        subtitle: Text(shortDay(_day)),
        trailing: const Icon(Icons.edit_calendar),
        onTap: _pickDay,
      ),
      TextField(
        key: const Key('occ-note'),
        controller: _note,
        maxLength: 280,
        minLines: 1,
        maxLines: 3,
        decoration: const InputDecoration(labelText: 'Note (facultative)'),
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
        key: const Key('occ-confirm'),
        onPressed: _busy ? null : _confirm,
        child: Text(income ? 'Argent reçu' : 'Dépense faite'),
      ),
      const SizedBox(height: 8),
      OutlinedButton(
        key: const Key('occ-link'),
        onPressed: _busy ? null : () => _link(r.kind),
        child: const Text('Déjà saisie : relier l\'opération'),
      ),
      TextButton(
        key: const Key('occ-skip'),
        onPressed: _busy ? null : _skip,
        child: const Text('Ignorer cette échéance'),
      ),
    ];
  }
}
