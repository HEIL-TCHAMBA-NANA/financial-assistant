import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/app/export_service.dart';
import 'package:financial_assistant/core/backup/backup_providers.dart';
import 'package:financial_assistant/core/export/csv.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/core/security/authenticator.dart';
import 'package:financial_assistant/core/security/security_providers.dart';
import 'package:financial_assistant/core/security/security_store.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/features/audit/domain/audit_event.dart';
import 'package:financial_assistant/features/audit/infrastructure/sqlite_audit_store.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';

import '../support/fake_document_store.dart';
import '../support/security_fakes.dart';
import '../support/wallet_ui_harness.dart';

Money m(int v) => Money(v, Currency.xaf);

/// Masquage, audit et export (V1.0 lot 2, ADR-101). Données fictives.
void main() {
  late WalletUiHarness h;
  late String owner;
  late Wallet cash;
  late Wallet bank;
  late Directory dir;
  late FakeDocumentStore documents;
  late FakeAuthenticator auth;
  late ExportService export;
  var seq = 0;
  String key() => 'data-key-${(seq++).toString().padLeft(6, '0')}';
  final at = DateTime.now().toUtc();

  Future<Wallet> wallet(String label, int opening) => h.service.createWallet(
    ownerId: owner,
    idempotencyKey: key(),
    label: label,
    type: WalletType.cash,
    occurredAt: at,
    opening: m(opening),
  );

  Future<String> expense(int amount, {String? note}) =>
      h.operations.recordExpense(
        ownerId: owner,
        idempotencyKey: key(),
        walletId: cash.id,
        amount: m(amount),
        occurredAt: at,
        note: note,
      );

  setUp(() async {
    amountsHidden.value = false;
    h = WalletUiHarness();
    owner = await h.service.bootstrap();
    await h.operations.ensureDefaultCategories(owner);
    cash = await wallet('Caisse', 50000);
    bank = await wallet('Banque', 20000);
    dir = Directory.systemTemp.createTempSync('fa_export');
    documents = FakeDocumentStore(File('${dir.path}/out.csv'));
    auth = FakeAuthenticator();
    export = ExportService(
      operations: h.operations,
      wallets: h.service,
      statistics: h.statistics,
      documents: documents,
      workDir: () async => dir,
      clock: () => DateTime(2026, 12, 16),
    );
  });
  tearDown(() async {
    amountsHidden.value = false;
    await h.close();
    dir.deleteSync(recursive: true);
  });

  /// Opérations variées : frais, annulation, correction, transfert.
  Future<String> activity() async {
    await h.operations.recordIncome(
      ownerId: owner,
      idempotencyKey: key(),
      walletId: cash.id,
      amount: m(7000),
      occurredAt: at,
    );
    final moved = (await h.service.transfer(
      ownerId: owner,
      idempotencyKey: key(),
      sourceWalletId: cash.id,
      destinationWalletId: bank.id,
      amount: m(1000),
      fee: m(50),
      occurredAt: at,
    )).transactionId;
    await h.operations.recordFeeRefund(
      ownerId: owner,
      idempotencyKey: key(),
      originalTransactionId: moved,
      walletId: bank.id,
      amount: m(20),
      occurredAt: at,
    );
    await h.operations.cancel(
      ownerId: owner,
      idempotencyKey: key(),
      transactionId: await expense(300),
    );
    return h.operations.correct(
      ownerId: owner,
      idempotencyKey: key(),
      transactionId: await expense(1200, note: '=1+1;"x"'),
      walletId: cash.id,
      amount: m(1500),
      occurredAt: at,
      note: '=1+1;"x"',
    );
  }

  List<Override> overrides() => [
    documentStoreProvider.overrideWithValue(documents),
    backupWorkDirProvider.overrideWithValue(() async => dir),
    authenticatorProvider.overrideWithValue(auth),
  ];

  Future<void> start(WidgetTester tester) async {
    WalletUiHarness.phoneSize(tester);
    await tester.pumpWidget(h.app(overrides: overrides()));
    await h.settle(tester);
  }

  Future<void> settings(WidgetTester tester, String entry) async {
    await tester.tap(find.byKey(const Key('open-settings')));
    await h.settle(tester);
    await tester.scrollUntilVisible(find.byKey(Key(entry)), 300);
    await tester.ensureVisible(find.byKey(Key(entry)));
    await h.settle(tester);
    await tester.tap(find.byKey(Key(entry)));
    await h.settle(tester);
  }

  group('export', () {
    test('AC-120-01 : les lignes redonnent le solde de chaque '
        'portefeuille', () async {
      await activity();
      final csv = await export.operationsCsv(owner);
      expect(csv.startsWith('﻿Date réelle;'), isTrue);
      final rows = csv.trimRight().split('\r\n').skip(1);
      final sums = <String, int>{};
      for (final r in rows) {
        final c = r.split(';');
        sums[c[4]] = (sums[c[4]] ?? 0) + int.parse(c[5]);
      }
      expect(sums, {
        'Caisse': (await h.service.balance(cash)).minor,
        'Banque': (await h.service.balance(bank)).minor,
      });
      // Formule neutralisée, guillemets doublés.
      expect(csv, contains('"\'=1+1;""x"""'));
      expect(csv, contains('Remboursement de frais'));
    });

    test('AC-089-01 : la somme du rapport est la trésorerie', () async {
      await activity();
      final rows = (await export.reportCsv(owner))
          .trimRight()
          .split('\r\n')
          .skip(1);
      final sum = rows.fold(0, (t, r) => t + int.parse(r.split(';').last));
      expect(BigInt.from(sum), (await h.service.treasury(owner)).minor);
      expect(rows.any((r) => r.contains(';Dépenses;Frais;-30')), isTrue);
    });

    test('plus de 500 opérations : aucune page perdue', () async {
      for (var i = 0; i < 505; i++) {
        await expense(1);
      }
      final csv = await export.operationsCsv(owner);
      expect(csv.trimRight().split('\r\n'), hasLength(1 + 2 + 505));
    });

    test('fichier temporaire supprimé : succès, annulation, échec', () async {
      final temp = File('${dir.path}/export.csv');
      expect(await export.export(owner, ExportKind.operations), isTrue);
      expect(
        documents.saved.single,
        'financial-assistant-operations-20261216.csv',
      );
      expect(temp.existsSync(), isFalse);
      documents.cancel = true;
      expect(await export.export(owner, ExportKind.report), isFalse);
      expect(temp.existsSync(), isFalse);
      documents.cancel = false;
      documents.external.deleteSync();
      Directory(documents.external.path).createSync();
      await expectLater(
        export.export(owner, ExportKind.report),
        throwsA(isA<FileSystemException>()),
      );
      expect(temp.existsSync(), isFalse);
      // Reste d'un arrêt brutal.
      temp.writeAsStringSync('reste');
      await ExportService.purge(() async => dir);
      expect(temp.existsSync(), isFalse);
    });

    test('cellules : formules, séparateurs, valeurs vides', () {
      expect(csvText(null), '');
      expect(csvText('Marché'), 'Marché');
      for (final v in ['=A1', '+1', '-1', '@x']) {
        expect(csvText(v), "'$v");
      }
      expect(csvText('a\nb'), '"a\nb"');
    });

    Future<void> tapCsv(WidgetTester tester) async {
      await settings(tester, 'open-export');
      await tester.tap(find.byKey(const Key('export-operations')));
      await h.settle(tester);
      expect(find.text('Fichier lisible par tous'), findsOneWidget);
    }

    testWidgets('avertissement refusé : ni authentification, ni fichier', (
      tester,
    ) async {
      await start(tester);
      await tapCsv(tester);
      await tester.tap(find.text('Annuler'));
      await h.settle(tester);
      expect(auth.reasons, isEmpty);
      expect(documents.saved, isEmpty);
    });

    testWidgets('authentification refusée : aucun fichier', (tester) async {
      auth.outcomes
        ..clear()
        ..add(AuthOutcome.failed);
      await start(tester);
      await tapCsv(tester);
      await tester.tap(find.text('J\'ai compris, exporter'));
      await h.settle(tester);
      expect(auth.reasons, ['Exporter les données en clair']);
      expect(documents.saved, isEmpty);
      expect(find.text('Authentification requise.'), findsOneWidget);
    });

    testWidgets('averti et authentifié : fichier enregistré', (tester) async {
      await start(tester);
      await tapCsv(tester);
      await tester.tap(find.text('J\'ai compris, exporter'));
      // Fichier réel : la durée dépend de la machine, pas du code testé.
      final saved = find.textContaining('conforme à vos soldes');
      for (var i = 0; i < 50 && saved.evaluate().isEmpty; i++) {
        await h.settle(tester);
      }
      expect(documents.saved, hasLength(1));
      expect(find.textContaining('conforme à vos soldes'), findsOneWidget);
    });

    testWidgets('export chiffré proposé en premier', (tester) async {
      await start(tester);
      await settings(tester, 'open-export');
      final encrypted = tester.getTopLeft(
        find.byKey(const Key('export-encrypted')),
      );
      final clear = tester.getTopLeft(
        find.byKey(const Key('export-operations')),
      );
      expect(encrypted.dy, lessThan(clear.dy));
      // Sans clé de récupération confirmée : refus clair, aucun fichier.
      await tester.tap(find.byKey(const Key('export-encrypted')));
      await h.settle(tester);
      expect(auth.reasons, ['Créer une sauvegarde']);
      expect(documents.saved, isEmpty);
    });
  });

  group('AC-115-01 : audit', () {
    test('chaque modification apparaît une fois, avec ses valeurs', () async {
      final corrected = await activity();
      final id = await expense(400, note: 'avant');
      await h.operations.updateMetadata(
        ownerId: owner,
        idempotencyKey: key(),
        transactionId: id,
        categoryId: null,
        note: 'après',
      );
      await h.service.renameWallet(
        ownerId: owner,
        idempotencyKey: key(),
        walletId: bank.id,
        label: 'Épargne',
      );
      final store = SqliteAuditStore(h.db);
      final all = await store.events(owner, limit: 100);
      AuditEvent only(AuditKind k) => all.singleWhere((e) => e.kind == k);
      final c = only(AuditKind.correction);
      expect((c.transactionId, c.oldMinor, c.minor), (corrected, 1200, 1500));
      expect(only(AuditKind.cancellation).minor, 300);
      final note = only(AuditKind.note);
      expect((note.oldText, note.newText), ('avant', 'après'));
      final label = only(AuditKind.walletLabel);
      expect((label.oldText, label.newText), ('Banque', 'Épargne'));
      expect(all, hasLength(4));
      for (final k in AuditKind.values) {
        expect(
          (await store.events(owner, limit: 100, kind: k)).length,
          all.where((e) => e.kind == k).length,
          reason: k.code,
        );
      }
      expect(await store.events(owner, limit: 2), hasLength(2));
      expect(await store.events('autre', limit: 100), isEmpty);
    });

    test('dérogation et ajustement signé', () async {
      final savings = (await h.service.envelopes(owner))
          .firstWhere((e) => e.label == 'Savings');
      await h.operations.recordExpense(
        ownerId: owner,
        idempotencyKey: key(),
        walletId: cash.id,
        amount: m(700),
        occurredAt: at,
        envelopeId: savings.id,
        derogationReason: 'urgence fictive',
      );
      final events = await SqliteAuditStore(h.db).events(owner, limit: 9);
      expect(events.single.kind, AuditKind.derogation);
      expect(events.single.minor, 700);
      expect(events.single.newText, 'urgence fictive');
    });

    testWidgets('écran : filtre, détail, montants masqués', (tester) async {
      await tester.runAsync(activity);
      await start(tester);
      await settings(tester, 'open-audit');
      expect(find.text('Correction : Dépense'), findsOneWidget);
      expect(find.textContaining('FCFA →'), findsOneWidget);
      amountsHidden.value = true;
      await h.settle(tester);
      expect(
        find.textContaining('$hiddenAmount → $hiddenAmount'),
        findsOneWidget,
      );
      await tester.ensureVisible(find.byKey(const Key('audit-cancellation')));
      await h.settle(tester);
      await tester.tap(find.byKey(const Key('audit-cancellation')));
      await h.settle(tester);
      expect(find.text('Correction : Dépense'), findsNothing);
      await tester.tap(find.text('Annulation : Dépense'));
      await h.settle(tester);
      expect(find.text('Dépense — annulée'), findsOneWidget);
    });
  });

  group('AC-113-01 : masquage', () {
    /// Aucun montant (chiffre suivi de FCFA) dans les textes affichés.
    void expectNoAmount(WidgetTester tester) {
      final shown = [
        for (final t in tester.widgetList<RichText>(find.byType(RichText)))
          t.text.toPlainText(),
      ].where((t) => RegExp(r'\d\s*FCFA').hasMatch(t));
      expect(shown, isEmpty);
    }

    testWidgets('œil : tous les onglets masqués, puis « Afficher »', (
      tester,
    ) async {
      await tester.runAsync(activity);
      await start(tester);
      expect(find.textContaining(RegExp(r'\d\s*FCFA')), findsWidgets);
      await tester.tap(find.byKey(const Key('toggle-amounts')));
      await h.settle(tester);
      expect(find.text(hiddenAmount), findsWidgets);
      expectNoAmount(tester);
      for (final t in ['activity', 'planning', 'coach', 'home']) {
        await tester.tap(find.byKey(Key('tab-$t')));
        await h.settle(tester);
        expectNoAmount(tester);
      }
      await tester.tap(find.byKey(const Key('amounts-hidden-banner')));
      await h.settle(tester);
      expect(find.text(hiddenAmount), findsNothing);
      expect(find.textContaining(RegExp(r'\d\s*FCFA')), findsWidgets);
    });

    testWidgets('« Afficher » reste accessible au lecteur d\'écran', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      amountsHidden.value = true;
      await start(tester);
      expect(find.semantics.byLabel(RegExp('Afficher\$')), findsOne);
      // Sa zone est celle du bandeau, pas tout l'écran.
      final node = find.semantics.byLabel(RegExp('Afficher\$')).evaluate();
      expect(
        node.single.rect.height,
        tester.getSize(find.byKey(const Key('amounts-hidden-banner'))).height,
      );
      unawaited(
        showDialog<void>(
          context: tester.element(find.byType(Scaffold).first),
          builder: (_) => const AlertDialog(title: Text('Confirmer')),
        ),
      );
      await h.settle(tester);
      expect(find.semantics.byLabel(RegExp('Afficher\$')), findsOne);
      semantics.dispose();
    });

    testWidgets('le réglage est conservé ; la saisie en cours aussi', (
      tester,
    ) async {
      await start(tester);
      await tester.tap(find.byKey(const Key('tab-add')));
      await h.settle(tester);
      await tester.enterText(find.byKey(const Key('op-amount')), '1234');
      amountsHidden.value = true;
      await h.settle(tester);
      expect(find.text('1234'), findsOneWidget);
      await tester.tap(find.byKey(const Key('amounts-hidden-banner')));
      await h.settle(tester);
      expect(find.text('1234'), findsOneWidget);
      await tester.runAsync(() async {
        final store = SecurityStore(h.db);
        expect(await store.amountsHidden(), isFalse);
        await store.setAmountsHidden(true);
        expect(await SecurityStore(h.db).amountsHidden(), isTrue);
      });
    });

    testWidgets('petit écran, texte agrandi : aucun débordement', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(720, 1280)
        ..devicePixelRatio = 2;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.runAsync(activity);
      amountsHidden.value = true;
      await tester.pumpWidget(h.app(overrides: overrides()));
      await h.settle(tester);
      expect(tester.takeException(), isNull);
      for (final entry in ['open-export', 'open-audit']) {
        await settings(tester, entry);
        expect(tester.takeException(), isNull);
        await tester.back();
        await h.settle(tester);
        await tester.back();
        await h.settle(tester);
      }
    });
  });
}
