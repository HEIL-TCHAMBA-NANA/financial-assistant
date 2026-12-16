import 'dart:io';

import 'package:financial_assistant/app/export_service.dart';
import 'package:financial_assistant/core/backup/backup_archive.dart';
import 'package:financial_assistant/core/config/app_environment.dart';
import 'package:financial_assistant/core/database/encrypted_database.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/core/security/database_key.dart';
import 'package:financial_assistant/core/security/recovery_key.dart';
import 'package:financial_assistant/features/audit/infrastructure/sqlite_audit_store.dart';
import 'package:financial_assistant/features/transactions/domain/operation.dart';

import '../support/fake_document_store.dart';
import '../support/wallet_ui_harness.dart';

/// Lectures chronométrées sur la base fictive [file], identiques sur
/// l'ordinateur et sur le téléphone (ADR-102). Ajoute une dépense fictive.
/// La sauvegarde produite appartient à la variante dev.
Future<void> measureReads({
  required File file,
  required DatabaseKey deviceKey,
  required RecoveryKey recovery,
  required Directory workDir,
  required void Function(Future<void> Function()) onDispose,
}) async {
  final end = DateTime.utc(2026, 12, 15, 12);
  final results = <String, int>{};
  Future<T> measure<T>(String name, Future<T> Function() run) async {
    final w = Stopwatch()..start();
    final out = await run();
    results[name] = w.elapsedMilliseconds;
    // ignore: avoid_print
    print('${name.padRight(34)} ${w.elapsedMilliseconds} ms');
    return out;
  }

  final db = await measure(
    'ouverture et contrôle de la base',
    () => EncryptedDatabase.openVerified(file, deviceKey),
  );
  onDispose(db.close);
  final h = WalletUiHarness(
    db: db,
    clock: () => end,
    operationsClock: () => end,
  );
  final owner = await measure('propriétaire', h.service.bootstrap);
  await measure('accueil : soldes et disponible', () async {
    await h.service.walletSummaries(owner);
    await h.budget.overview(owner);
  });
  final wallets = await measure(
    'soldes des portefeuilles',
    () => h.service.walletSummaries(owner),
  );
  await measure(
    'portefeuilles à rapprocher',
    () => h.service.walletsNeedingReconciliation(owner),
  );
  await measure('tableau de bord', () => h.budget.overview(owner));
  await measure('cycle', () => h.cycles.report(owner));
  await measure('historique, page 1', () => h.operations.history(owner));
  await measure(
    'historique d\'un portefeuille',
    () => h.operations.history(
      owner,
      filter: HistoryFilter(walletId: wallets.first.wallet.id),
    ),
  );
  await measure(
    'recherche',
    () => h.operations.history(
      owner,
      filter: const HistoryFilter(text: 'fictive 199'),
    ),
  );
  await measure('plan', () => h.plans.report(owner));
  await measure('statistiques', () => h.statistics.report(owner));
  await measure('objectifs', () => h.goals.report(owner));
  await measure('habitudes', () => h.habits.report(owner));
  await measure('alertes', () => h.alerts.report(owner));
  await measure('échéancier', () => h.schedule.report(owner));
  await measure('audit', () => SqliteAuditStore(db).events(owner, limit: 51));
  await measure(
    'saisie d\'une dépense',
    () => h.operations.recordExpense(
      ownerId: owner,
      idempotencyKey: 'perf-${DateTime.now().microsecondsSinceEpoch}',
      walletId: wallets.first.wallet.id,
      amount: Money(100, Currency.xaf),
      occurredAt: end,
      confirmNegativeBalance: true,
    ),
  );
  await measure(
    'sauvegarde vérifiée',
    () => BackupArchive.create(
      db: db,
      out: File('${workDir.path}/perf.fabackup'),
      key: recovery,
      environment: AppEnvironment.dev,
    ),
  );
  final export = ExportService(
    operations: h.operations,
    wallets: h.service,
    statistics: h.statistics,
    documents: FakeDocumentStore(File('${workDir.path}/perf.csv')),
    workDir: () async => workDir,
  );
  await measure(
    'export des opérations',
    () => export.export(owner, ExportKind.operations),
  );
}
