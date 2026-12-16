import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/data_revision.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/features/accounting/domain/transaction_kind.dart';
import 'package:financial_assistant/features/audit/domain/audit_event.dart';

/// Dépôt fourni par la couche `app` (ou un test).
final auditRepositoryProvider = Provider<AuditRepository>(
  (ref) => throw UnimplementedError('auditRepositoryProvider non fourni'),
);

/// Libellé d'un type d'opération, fourni par la couche `app`.
final auditOperationLabelProvider = Provider<String Function(TransactionKind)>(
  (ref) =>
      (k) => k.code,
);

typedef _Query = ({AuditKind? kind, int limit});

final _eventsProvider = FutureProvider.autoDispose
    .family<List<AuditEvent>, _Query>((ref, q) async {
      ref.watch(dataRevisionProvider);
      final owner = await ref.watch(ownerProvider.future);
      return ref
          .watch(auditRepositoryProvider)
          .events(owner, limit: q.limit, kind: q.kind);
    });

String auditKindLabel(AuditKind k) => switch (k) {
  AuditKind.correction => 'Corrections',
  AuditKind.cancellation => 'Annulations',
  AuditKind.category => 'Catégories',
  AuditKind.note => 'Notes',
  AuditKind.adjustment => 'Ajustements',
  AuditKind.derogation => 'Dérogations',
  AuditKind.walletLabel => 'Noms de portefeuille',
  AuditKind.walletStatus => 'Archivages',
};

/// Historique des modifications (US-115) : lecture seule.
class AuditScreen extends ConsumerStatefulWidget {
  const AuditScreen({super.key});

  @override
  ConsumerState<AuditScreen> createState() => _AuditScreenState();
}

class _AuditScreenState extends ConsumerState<AuditScreen> {
  static const _page = 50;

  AuditKind? _kind;
  int _limit = _page;
  List<AuditEvent>? _shown;

  static String _money(int? minor) => formatXaf(BigInt.from(minor ?? 0));
  static String _text(String? v) =>
      v == null || v.isEmpty ? '(vide)' : '« $v »';

  (IconData, String, String) _describe(AuditEvent e) {
    final operation = e.operation == null
        ? ''
        : ref.watch(auditOperationLabelProvider)(e.operation!);
    final change = '${_text(e.oldText)} → ${_text(e.newText)}';
    return switch (e.kind) {
      AuditKind.correction => (
        Icons.edit_outlined,
        'Correction : $operation',
        e.oldMinor == e.minor
            ? '${_money(e.minor)}, montant inchangé'
            : '${_money(e.oldMinor)} → ${_money(e.minor)}',
      ),
      AuditKind.cancellation => (
        Icons.cancel_outlined,
        'Annulation : $operation',
        _money(e.minor),
      ),
      AuditKind.category => (Icons.label_outline, 'Catégorie modifiée', change),
      AuditKind.note => (Icons.notes, 'Note modifiée', change),
      AuditKind.adjustment => (Icons.balance, operation, _money(e.minor)),
      AuditKind.derogation => (
        Icons.lock_open,
        'Sortie de Savings',
        '${_money(e.minor)} — ${_text(e.newText)}',
      ),
      AuditKind.walletLabel => (
        Icons.drive_file_rename_outline,
        'Portefeuille renommé',
        change,
      ),
      AuditKind.walletStatus => (
        Icons.inventory_2_outlined,
        e.newText == 'ARCHIVED'
            ? 'Portefeuille archivé'
            : 'Portefeuille réactivé',
        _text(e.oldText),
      ),
    };
  }

  void _select(AuditKind? kind) => setState(() {
    _kind = kind;
    _limit = _page;
    _shown = null;
  });

  @override
  Widget build(BuildContext context) {
    // Une ligne de plus que la page : sait s'il en reste.
    final result = ref.watch(_eventsProvider((kind: _kind, limit: _limit + 1)));
    final events = _shown = result.value ?? _shown;
    return Scaffold(
      appBar: AppBar(title: const Text('Historique des modifications')),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                for (final k in [null, ...AuditKind.values])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      key: Key('audit-${k?.name ?? 'all'}'),
                      label: Text(k == null ? 'Tout' : auditKindLabel(k)),
                      selected: _kind == k,
                      onSelected: (_) => _select(k),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: result.hasError
                ? const Center(child: Text('Historique indisponible.'))
                : events == null
                ? const Center(child: CircularProgressIndicator())
                : events.isEmpty
                ? const Center(child: Text('Aucune modification.'))
                : _list(events),
          ),
        ],
      ),
    );
  }

  Widget _list(List<AuditEvent> events) {
    final more = events.length > _limit;
    final count = more ? _limit : events.length;
    return ListView.builder(
      itemCount: count + (more ? 1 : 0),
      itemBuilder: (context, i) {
        if (i == count) {
          return TextButton(
            key: const Key('audit-more'),
            onPressed: () => setState(() => _limit += _page),
            child: const Text('Afficher plus'),
          );
        }
        final e = events[i];
        final (icon, title, detail) = _describe(e);
        final route = e.transactionId != null
            ? '/operations/${e.transactionId}'
            : e.walletId != null
            ? '/wallets/${e.walletId}'
            : null;
        return ListTile(
          leading: Icon(icon),
          title: Text(title),
          subtitle: Text('$detail\n${formatDateTime(e.at)}'),
          isThreeLine: true,
          onTap: route == null ? null : () => context.push(route),
        );
      },
    );
  }
}
