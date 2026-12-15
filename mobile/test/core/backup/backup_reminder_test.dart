import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/backup/backup_reminder.dart';
import 'package:financial_assistant/core/database/app_database.dart';

import '../../support/wallet_ui_harness.dart';

/// Rappel de sauvegarde dans l'application (MNT-005). Données fictives.
void main() {
  final now = DateTime.utc(2026, 12, 20, 12);

  test('rappel : aucune sauvegarde, ou plus de 7 jours', () {
    expect(backupReminderDue(null, now), isTrue);
    expect(
      backupReminderDue(now.subtract(const Duration(days: 7)), now),
      isFalse,
    );
    expect(
      backupReminderDue(
        now.subtract(const Duration(days: 7, milliseconds: 1)),
        now,
      ),
      isTrue,
    );
    expect(
      backupReminderDue(now.subtract(const Duration(hours: 1)), now),
      isFalse,
    );
  });

  test('journal : dernière date retenue, entrées inaltérables', () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    expect(await lastBackupAt(db), isNull);
    await recordBackupEvent(db, DateTime.utc(2026, 12, 10));
    await recordBackupEvent(db, DateTime.utc(2026, 12, 15));
    expect(await lastBackupAt(db), DateTime.utc(2026, 12, 15));
    final v = await db
        .customSelect('SELECT DISTINCT schema_version AS v FROM backup_events')
        .getSingle();
    expect(v.read<int>('v'), AppDatabase.latestVersion);
    await expectLater(
      db.customStatement('DELETE FROM backup_events'),
      throwsA(predicate((e) => '$e'.contains('EVENT_IMMUTABLE'))),
    );
    await expectLater(
      db.customStatement('UPDATE backup_events SET created_at = 0'),
      throwsA(predicate((e) => '$e'.contains('EVENT_IMMUTABLE'))),
    );
  });

  testWidgets('accueil : bandeau sans sauvegarde récente, absent sinon', (
    tester,
  ) async {
    final h = WalletUiHarness();
    addTearDown(h.close);
    await h.service.bootstrap();
    WalletUiHarness.phoneSize(tester);
    await tester.pumpWidget(h.app());
    await h.settle(tester);
    expect(find.byKey(const Key('backup-reminder')), findsOneWidget);
    expect(
      find.text('Aucune sauvegarde depuis plus de 7 jours.'),
      findsOneWidget,
    );

    await recordBackupEvent(h.db, DateTime.now());
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(h.app());
    await h.settle(tester);
    expect(find.byKey(const Key('backup-reminder')), findsNothing);
  });
}
