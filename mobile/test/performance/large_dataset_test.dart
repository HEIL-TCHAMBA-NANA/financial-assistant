@Tags(['performance'])
library;

import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/database/encrypted_database.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/core/security/database_key.dart';
import 'package:financial_assistant/core/security/recovery_key.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/transactions/domain/category.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

import '../support/wallet_ui_harness.dart';
import 'measures.dart';

/// Trois ans d'utilisation fictive, environ 20 000 opérations, sur une base
/// chiffrée (critère V1.0 n° 4). Exécution à la demande :
/// `PERF=1 flutter test test/performance`. `PERF_DIR` garde la base générée
/// pour la mesurer de nouveau sans la recréer ; `PERF_OPS` change la taille.
void main() {
  final env = Platform.environment;
  final target = int.parse(env['PERF_OPS'] ?? '20000');
  final end = DateTime.utc(2026, 12, 15, 12);
  final start = DateTime.utc(2023, 12, 15, 12);
  // Clés fixes : données fictives, base jetable.
  final deviceKey = DatabaseKey(Uint8List.fromList(List.filled(32, 7)));
  final recovery = RecoveryKey(Uint8List.fromList(List.filled(32, 9)));

  Future<void> generate(File file) async {
    var now = start;
    final db = EncryptedDatabase.open(file, deviceKey, background: false);
    await db.customStatement('PRAGMA synchronous = OFF');
    final h = WalletUiHarness(
      db: db,
      clock: () => now,
      operationsClock: () => now,
    );
    final random = Random(42);
    var seq = 0;
    String key() => 'perf-${(seq++).toString().padLeft(8, '0')}';
    final owner = await h.service.bootstrap();
    await h.operations.ensureDefaultCategories(owner);
    final wallets = [
      for (final label in ['Caisse', 'Mobile Money', 'Banque', 'Carte'])
        await h.service.createWallet(
          ownerId: owner,
          idempotencyKey: key(),
          label: label,
          type: WalletType.cash,
          occurredAt: now,
          opening: Money(1000000, Currency.xaf),
        ),
    ];
    final categories = [
      for (final c in await h.operations.categories(owner))
        if (c.kind == CategoryKind.expense) c.id,
    ];
    final usage = (await h.service.envelopes(owner))
        .firstWhere((e) => e.code == EnvelopeCode.personalUsage)
        .id;
    final step = end.difference(start) ~/ target;
    final watch = Stopwatch()..start();
    for (var i = 0; i < target; i++) {
      now = start.add(step * i);
      final w = wallets[random.nextInt(wallets.length)];
      final amount = Money(100 + random.nextInt(3000), Currency.xaf);
      if (i % 12 == 0) {
        await h.operations.recordIncome(
          ownerId: owner,
          idempotencyKey: key(),
          walletId: w.id,
          amount: Money(40000, Currency.xaf),
          occurredAt: now,
        );
      } else if (i % 12 == 1) {
        await h.service.transfer(
          ownerId: owner,
          idempotencyKey: key(),
          sourceWalletId: w.id,
          destinationWalletId:
              wallets[(wallets.indexOf(w) + 1) % wallets.length].id,
          amount: amount,
          fee: Money(50, Currency.xaf),
          occurredAt: now,
          confirmNegativeBalance: true,
        );
      } else {
        final id = await h.operations.recordExpense(
          ownerId: owner,
          idempotencyKey: key(),
          walletId: w.id,
          amount: amount,
          occurredAt: now,
          categoryId: categories[random.nextInt(categories.length)],
          note: i % 5 == 0 ? 'Note fictive numéro $i' : null,
          envelopeId: usage,
          confirmNegativeBalance: true,
        );
        if (i % 40 == 5) {
          await h.operations.cancel(
            ownerId: owner,
            idempotencyKey: key(),
            transactionId: id,
          );
        }
      }
      if (i % 2000 == 1999) {
        // ignore: avoid_print
        print('  ${i + 1} opérations : ${watch.elapsed.inSeconds} s');
      }
    }
    await db.close();
  }

  test(
    'trois ans de données fictives',
    () async {
      final kept = env['PERF_DIR'];
      final dir = kept == null
          ? Directory.systemTemp.createTempSync('fa_perf')
          : (Directory(kept)..createSync(recursive: true));
      if (kept == null) addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/perf_$target.sqlite');
      if (!file.existsSync()) await generate(file);

      await measureReads(
        file: file,
        deviceKey: deviceKey,
        recovery: recovery,
        workDir: dir,
        onDispose: addTearDown,
      );
      // ignore: avoid_print
      print('taille de la base : ${file.lengthSync() ~/ 1024} Ko');
    },
    skip: env['PERF'] == '1' ? false : 'mesure à la demande (PERF=1)',
    timeout: const Timeout(Duration(minutes: 60)),
  );
}
