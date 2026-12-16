import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/core/ui/navigation.dart';
import 'package:financial_assistant/core/ui/widgets.dart';
import 'package:financial_assistant/features/accounting/domain/transaction_kind.dart';
import 'package:financial_assistant/features/transactions/domain/operation.dart';
import 'package:financial_assistant/features/transactions/presentation/labels.dart';
import 'package:financial_assistant/features/transactions/presentation/messages.dart';
import 'package:financial_assistant/features/transactions/presentation/operations_providers.dart';

/// Historique de toutes les opérations (US-037, US-038) : chargement
/// progressif par curseur, filtres et recherche sans accents.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryState();
}

enum _Period { all, thisMonth, lastMonth, custom }

class _HistoryState extends ConsumerState<HistoryScreen> {
  final _scroll = ScrollController();
  final _search = TextEditingController();
  final _items = <HistoryItem>[];
  HistoryCursor? _next;
  bool _loading = false;
  bool _done = false;
  String? _error;
  Timer? _debounce;

  _Period _period = _Period.all;
  DateTimeRange? _custom;
  String? _walletId;
  TransactionKind? _kind;
  String? _categoryId; // '' = non classée

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 300) {
        unawaited(_loadMore());
      }
    });
    unawaited(_reload());
  }

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  HistoryFilter _filter() {
    final now = DateTime.now();
    String? from;
    String? to;
    switch (_period) {
      case _Period.all:
        break;
      case _Period.thisMonth:
        from = _iso(DateTime(now.year, now.month));
        to = _iso(DateTime(now.year, now.month + 1, 0));
      case _Period.lastMonth:
        from = _iso(DateTime(now.year, now.month - 1));
        to = _iso(DateTime(now.year, now.month, 0));
      case _Period.custom:
        from = _custom == null ? null : _iso(_custom!.start);
        to = _custom == null ? null : _iso(_custom!.end);
    }
    return HistoryFilter(
      from: from,
      to: to,
      walletId: _walletId,
      kinds: _kind == null ? null : {_kind!},
      categoryId: _categoryId == null || _categoryId!.isEmpty
          ? null
          : _categoryId,
      uncategorizedOnly: _categoryId == '',
      text: _search.text,
    );
  }

  Future<void> _reload() async {
    setState(() {
      _items.clear();
      _next = null;
      _done = false;
      _error = null;
    });
    await _loadMore(force: true);
  }

  Future<void> _loadMore({bool force = false}) async {
    if (_loading || (_done && !force)) return;
    setState(() => _loading = true);
    try {
      final owner = await ref.read(operationsOwnerProvider.future);
      final page = await ref
          .read(operationsServiceProvider)
          .history(owner, filter: _filter(), after: _next, limit: 30);
      if (!mounted) return;
      setState(() {
        _items.addAll(page.items);
        _next = page.next;
        _done = page.next == null;
      });
    } on Exception catch (e) {
      if (mounted) setState(() => _error = operationErrorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openFilters() async {
    final wallets = await ref.read(walletChoicesProvider.future);
    final categories = await ref.read(categoriesProvider.future);
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheet) {
          void update(VoidCallback f) {
            setSheet(f);
            setState(() {});
          }

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Filtres',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final (p, label) in [
                        (_Period.all, 'Tout'),
                        (_Period.thisMonth, 'Ce mois'),
                        (_Period.lastMonth, 'Mois précédent'),
                        (_Period.custom, 'Période…'),
                      ])
                        ChoiceChip(
                          label: Text(label),
                          selected: _period == p,
                          onSelected: (_) async {
                            if (p == _Period.custom) {
                              final range = await showDateRangePicker(
                                context: context,
                                firstDate: DateTime(2000),
                                lastDate: DateTime.now(),
                              );
                              if (range == null) return;
                              _custom = range;
                            }
                            update(() => _period = p);
                          },
                        ),
                    ],
                  ),
                  DropdownButtonFormField<String?>(
                    isExpanded: true,
                    initialValue: _walletId,
                    decoration: const InputDecoration(
                      labelText: 'Portefeuille',
                    ),
                    items: [
                      const DropdownMenuItem(child: Text('Tous')),
                      for (final w in wallets)
                        DropdownMenuItem(value: w.id, child: Text(w.label)),
                    ],
                    onChanged: (v) => update(() => _walletId = v),
                  ),
                  DropdownButtonFormField<TransactionKind?>(
                    isExpanded: true,
                    initialValue: _kind,
                    decoration: const InputDecoration(labelText: 'Type'),
                    items: [
                      const DropdownMenuItem(child: Text('Tous')),
                      for (final k in [
                        TransactionKind.income,
                        TransactionKind.expense,
                        TransactionKind.expenseRefund,
                        TransactionKind.transfer,
                        TransactionKind.fee,
                        TransactionKind.openingBalance,
                        TransactionKind.reconciliationAdjustment,
                        TransactionKind.borrowing,
                        TransactionKind.debtRepayment,
                        TransactionKind.lending,
                        TransactionKind.loanCollection,
                        TransactionKind.receivableWriteOff,
                        TransactionKind.obligationOpening,
                        TransactionKind.reversal,
                      ])
                        DropdownMenuItem(value: k, child: Text(kindLabel(k))),
                    ],
                    onChanged: (v) => update(() => _kind = v),
                  ),
                  DropdownButtonFormField<String?>(
                    isExpanded: true,
                    initialValue: _categoryId,
                    decoration: const InputDecoration(labelText: 'Catégorie'),
                    items: [
                      const DropdownMenuItem(child: Text('Toutes')),
                      const DropdownMenuItem(
                        value: '',
                        child: Text('Non classée'),
                      ),
                      for (final c in categories)
                        DropdownMenuItem(
                          value: c.id,
                          child: Text(
                            '${c.label}${c.archived ? ' (archivée)' : ''}',
                          ),
                        ),
                    ],
                    onChanged: (v) => update(() => _categoryId = v),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Appliquer'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    await _reload();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Opérations'),
      actions: [
        IconButton(
          key: const Key('open-purchases'),
          tooltip: 'Achats envisagés',
          icon: const Icon(Icons.shopping_bag_outlined),
          onPressed: () => context.push('/purchases'),
        ),
        IconButton(
          tooltip: 'Catégories',
          icon: const Icon(Icons.label_outline),
          onPressed: () => context.push('/categories'),
        ),
        IconButton(
          tooltip: 'Filtres',
          icon: const Icon(Icons.filter_list),
          onPressed: _openFilters,
        ),
      ],
    ),
    bottomNavigationBar: const AppNavigationBar(current: 2),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () async {
        await context.push('/operations/new');
        await _reload();
      },
      icon: const Icon(Icons.add),
      label: const Text('Nouvelle opération'),
    ),
    body: Column(
      children: [
        const FictitiousDataBanner(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: TextField(
            key: const Key('history-search'),
            controller: _search,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Rechercher (note, catégorie)',
            ),
            onChanged: (_) {
              _debounce?.cancel();
              _debounce = Timer(
                const Duration(milliseconds: 300),
                () => unawaited(_reload()),
              );
            },
          ),
        ),
        if (_error != null)
          Padding(padding: const EdgeInsets.all(16), child: Text(_error!)),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _reload,
            child: ListView.builder(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 96),
              itemCount: _items.length + 1,
              itemBuilder: (context, i) {
                if (i == _items.length) {
                  if (_loading) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      _items.isEmpty
                          ? 'Aucune opération.'
                          : 'Fin de l\'historique.',
                      textAlign: TextAlign.center,
                    ),
                  );
                }
                final it = _items[i];
                final cancelled = it.isCancelled;
                return ListTile(
                  key: ValueKey(it.transactionId),
                  title: Text(
                    it.categoryLabel ?? kindLabel(it.kind),
                    style: cancelled
                        ? const TextStyle(
                            decoration: TextDecoration.lineThrough,
                          )
                        : null,
                  ),
                  subtitle: Text(
                    '${civilDate(it.occurredOn)} · ${kindLabel(it.kind)}'
                    '${it.movements.isEmpty ? '' : ' · ${movementsText(it)}'}'
                    '${cancelled ? ' · annulée' : ''}'
                    '${it.note == null ? '' : '\n${it.note}'}',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: AmountText(
                    it.kind == TransactionKind.transfer
                        ? BigInt.from(
                            it.movements
                                .where((m) => m.amount.isPositive)
                                .fold(0, (t, m) => t + m.amount.minor),
                          )
                        : netMovement(it),
                    isMovement: it.kind != TransactionKind.transfer,
                  ),
                  onTap: () async {
                    await context.push('/operations/${it.transactionId}');
                    await _reload();
                  },
                );
              },
            ),
          ),
        ),
        if (_items.isNotEmpty &&
            _walletId != null &&
            _items.first.walletBalanceAfter != null)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              'Solde après la dernière opération : '
              '${formatXaf(_items.first.walletBalanceAfter!.minor)}',
            ),
          ),
      ],
    ),
  );
}
