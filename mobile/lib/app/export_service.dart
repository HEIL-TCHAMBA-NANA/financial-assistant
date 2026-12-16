import 'dart:io';

import 'package:financial_assistant/core/backup/document_store.dart';
import 'package:financial_assistant/core/export/csv.dart';
import 'package:financial_assistant/features/budget/application/statistics_service.dart';
import 'package:financial_assistant/features/budget/domain/statistics.dart';
import 'package:financial_assistant/features/transactions/application/operations_service.dart';
import 'package:financial_assistant/features/transactions/domain/operation.dart';
import 'package:financial_assistant/features/transactions/presentation/labels.dart';
import 'package:financial_assistant/features/wallets/application/wallet_service.dart';

enum ExportKind {
  operations('operations'),
  report('rapport');

  const ExportKind(this.fileName);

  final String fileName;
}

/// `EXPORT_MISMATCH` : le contenu ne concorde pas avec les soldes ; aucun
/// fichier n'est produit.
final class ExportException implements Exception {
  const ExportException(this.code);

  final String code;

  @override
  String toString() => 'ExportException($code)';
}

/// Export en clair, sur demande explicite (US-120, AC-089-01, ADR-101).
final class ExportService {
  ExportService({
    required this._operations,
    required this._wallets,
    required this._statistics,
    required this._documents,
    required this._workDir,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final OperationsService _operations;
  final WalletService _wallets;
  final StatisticsService _statistics;
  final DocumentStore _documents;
  final Future<Directory> Function() _workDir;
  final DateTime Function() _clock;

  static const _temporary = 'export.csv';

  /// `false` : enregistrement annulé par le propriétaire.
  Future<bool> export(String ownerId, ExportKind kind) async {
    final content = switch (kind) {
      ExportKind.operations => await operationsCsv(ownerId),
      ExportKind.report => await reportCsv(ownerId),
    };
    final out = File('${(await _workDir()).path}/$_temporary');
    try {
      await out.writeAsString(content, flush: true);
      return await _documents.save(out, _suggestedName(kind));
    } finally {
      if (out.existsSync()) out.deleteSync();
    }
  }

  /// Fichier en clair laissé par un arrêt brutal pendant l'enregistrement.
  static Future<void> purge(Future<Directory> Function() workDir) async {
    try {
      final left = File('${(await workDir()).path}/$_temporary');
      if (left.existsSync()) left.deleteSync();
    } on Object {
      // Nouvel essai à la prochaine ouverture de session.
    }
  }

  String _suggestedName(ExportKind kind) {
    final t = _clock();
    String two(int v) => v.toString().padLeft(2, '0');
    return 'financial-assistant-${kind.fileName}-'
        '${t.year}${two(t.month)}${two(t.day)}.csv';
  }

  /// Une ligne par portefeuille touché, de la plus ancienne à la plus
  /// récente. La somme des lignes d'un portefeuille est son solde.
  Future<String> operationsCsv(String ownerId) async {
    final items = <HistoryItem>[];
    HistoryCursor? cursor;
    do {
      final page = await _operations.history(
        ownerId,
        after: cursor,
        limit: 500,
      );
      items.addAll(page.items);
      cursor = page.next;
    } while (cursor != null);

    final sums = <String, BigInt>{};
    final rows = <List<String>>[];
    for (final i in items.reversed) {
      List<String> row(String wallet, String amount) => [
        i.occurredOn ?? '',
        i.recordedAt.toUtc().toIso8601String(),
        kindLabel(i.kind),
        if (i.isCancelled) 'Annulée' else 'Active',
        wallet,
        amount,
        csvText(i.categoryLabel),
        csvText(i.note),
        i.transactionId,
        i.refundOf ?? i.corrects ?? i.reversalOf ?? '',
      ];
      if (i.movements.isEmpty) rows.add(row('', '0'));
      for (final m in i.movements) {
        sums[m.walletId] =
            (sums[m.walletId] ?? BigInt.zero) + BigInt.from(m.amount.minor);
        rows.add(row(csvText(m.walletLabel), '${m.amount.minor}'));
      }
    }
    for (final w in await _wallets.walletSummaries(ownerId)) {
      final expected = BigInt.from(w.balance.minor);
      if ((sums.remove(w.wallet.id) ?? BigInt.zero) != expected) {
        throw const ExportException('EXPORT_MISMATCH');
      }
    }
    if (sums.values.any((v) => v != BigInt.zero)) {
      throw const ExportException('EXPORT_MISMATCH');
    }
    return csvDocument(const [
      'Date réelle',
      'Saisie le (UTC)',
      'Type',
      'État',
      'Portefeuille',
      'Montant (FCFA)',
      'Catégorie',
      'Note',
      'Opération',
      'Opération liée',
    ], rows);
  }

  /// Rapport par cycle, sans ligne de total : la somme de la colonne est la
  /// trésorerie (aucun double comptage, AC-089-01).
  Future<String> reportCsv(String ownerId) async {
    final report = await _statistics.report(ownerId);
    final names = {for (final c in report.categories) c.id: c.label};
    var sum = BigInt.zero;
    final rows = <List<String>>[];
    for (final s in report.cycles) {
      void add(String section, String detail, BigInt minor) {
        if (minor == BigInt.zero) return;
        sum += minor;
        rows.add([
          '${s.cycle.start}',
          '${s.cycle.end}',
          if (s.closed)
            'Clôturé'
          else if (s.complete)
            'Terminé'
          else
            'En cours',
          section,
          csvText(detail),
          '$minor',
        ]);
      }

      add('Revenus', '', s.income);
      for (final MapEntry(:key, :value) in s.byCategory.entries) {
        add('Dépenses', switch (key) {
          CategorySpending(:final categoryId) =>
            names[categoryId] ?? 'Catégorie inconnue',
          UnclassifiedSpending() => 'Non classées',
          FeeSpending() => 'Frais',
        }, -value);
      }
      add('Ajustements de rapprochement', '', s.adjustments);
      add('Soldes d\'ouverture', '', s.openings);
      add('Dettes et prêts (principal)', '', s.obligations);
    }
    if (sum != (await _wallets.treasury(ownerId)).minor) {
      throw const ExportException('EXPORT_MISMATCH');
    }
    return csvDocument(const [
      'Début du cycle',
      'Fin du cycle',
      'État',
      'Rubrique',
      'Détail',
      'Montant (FCFA)',
    ], rows);
  }
}
