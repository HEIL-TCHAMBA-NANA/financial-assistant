import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/config/app_environment.dart';
import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/database/database_provider.dart';

/// AC-005-01 : base de test isolée des données réelles.
void main() {
  group('AppEnvironment', () {
    test('noms connus acceptés', () {
      expect(AppEnvironment.fromName('dev'), AppEnvironment.dev);
      expect(AppEnvironment.fromName('test'), AppEnvironment.test);
      expect(AppEnvironment.fromName('prod'), AppEnvironment.prod);
    });

    test('nom inconnu refusé', () {
      expect(() => AppEnvironment.fromName(''), throwsArgumentError);
      expect(() => AppEnvironment.fromName('production'), throwsArgumentError);
    });

    test('production toujours chiffrée ; test sans fichier', () {
      expect(AppEnvironment.prod.databaseEncrypted, isTrue);
      expect(AppEnvironment.test.databaseEncrypted, isFalse);
      expect(() => AppEnvironment.test.databaseName, throwsStateError);
    });
  });

  group('AppDatabase en environnement test', () {
    late AppDatabase db;

    setUp(() => db = AppDatabase.inMemory());
    tearDown(() => db.close());

    test("est en mémoire : aucun fichier n'est associé", () async {
      final rows = await db.customSelect('PRAGMA database_list').get();
      final main = rows.singleWhere((r) => r.read<String>('name') == 'main');
      expect(main.read<String>('file'), isEmpty);
    });

    test('active les clés étrangères', () async {
      final row = await db.customSelect('PRAGMA foreign_keys').getSingle();
      expect(row.read<int>('foreign_keys'), 1);
    });

    test('contient exactement les tables du schéma courant (v18)', () async {
      final rows = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'table' "
            "AND name NOT LIKE 'sqlite_%' ORDER BY name",
          )
          .get();
      expect(rows.map((r) => r.read<String>('name')), [
        'access_instruments',
        'account_functions',
        'accounts',
        'alert_reads',
        'alert_rule_settings',
        'alert_thresholds',
        'allocation_alternatives',
        'allocation_policies',
        'allocation_residuals',
        'allocation_rules',
        'app_settings',
        'backup_events',
        'budget_lines',
        'budget_movements',
        'categories',
        'category_essentials',
        'closure_movements',
        'coach_levels',
        'coach_preferences',
        'command_receipts',
        'commitments',
        'counterparties',
        'cycle_closure_lines',
        'cycle_closures',
        'cycle_plan_lines',
        'cycle_plans',
        'cycle_settings',
        'derogations',
        'display_settings',
        'envelope_carry_rules',
        'envelopes',
        'expected_incomes',
        'fee_refunds',
        'financial_reviews',
        'goal_versions',
        'goals',
        'income_sources',
        'income_transaction_sources',
        'journal_entries',
        'obligation_operations',
        'obligations',
        'owner_profiles',
        'postings',
        'purchase_intents',
        'purchase_versions',
        'reconciliations',
        'recovery_keys',
        'recurrence_occurrences',
        'recurrences',
        'reflection_delays',
        'transaction_civil_dates',
        'transaction_details',
        'transaction_kinds',
        'transaction_metadata_changes',
        'transactions',
        'users',
        'wallet_label_changes',
        'wallet_status_events',
        'wallets',
      ]);
    });

    test('deux bases de test ne partagent aucune donnée', () async {
      // Deux bases distinctes sont voulues ici : on coupe l'avertissement
      // de Drift pour ce seul test.
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      addTearDown(
        () => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false,
      );
      final other = AppDatabase.inMemory();
      addTearDown(other.close);
      await db.customStatement('CREATE TABLE probe (id INTEGER)');
      await db.customStatement('INSERT INTO probe VALUES (1)');
      await expectLater(
        other.customSelect('SELECT * FROM probe').get(),
        throwsA(isA<Exception>()),
      );
    });

    test('une transaction en échec ne laisse aucune trace', () async {
      await db.customStatement('CREATE TABLE probe (id INTEGER)');
      await expectLater(
        db.transaction(() async {
          await db.customStatement('INSERT INTO probe VALUES (1)');
          throw StateError('erreur injectée');
        }),
        throwsStateError,
      );
      final rows = await db.customSelect('SELECT * FROM probe').get();
      expect(rows, isEmpty);
    });
  });

  test('le fournisseur Riverpod utilise la base de test et la ferme', () async {
    final container = ProviderContainer(
      overrides: [
        appEnvironmentProvider.overrideWithValue(AppEnvironment.test),
      ],
    );
    final db = container.read(appDatabaseProvider);
    final row = await db.customSelect('PRAGMA database_list').get();
    expect(row.first.read<String>('file'), isEmpty);
    container.dispose();
  });

  test('hors test, aucune base hors session déverrouillée', () {
    for (final env in [AppEnvironment.dev, AppEnvironment.prod]) {
      final container = ProviderContainer(
        overrides: [appEnvironmentProvider.overrideWithValue(env)],
      );
      expect(
        () => container.read(appDatabaseProvider),
        throwsA(anything),
        reason: env.name,
      );
      container.dispose();
    }
  });

  group('Transactions et verrous (deux connexions au même fichier)', () {
    late Directory dir;
    late AppDatabase a;
    late AppDatabase b;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('fa_busy_');
      final file = File('${dir.path}/busy.db');
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      a = AppDatabase(NativeDatabase.createInBackground(file));
      await a.customSelect('SELECT 1').get();
      b = AppDatabase(NativeDatabase.createInBackground(file));
      await b.customSelect('SELECT 1').get();
    });
    tearDown(() async {
      await a.close();
      await b.close();
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = false;
      await dir.delete(recursive: true);
    });

    test('ouverture refusée par un verrou : rejouée, puis réussie', () async {
      final hold = a.transaction(() async {
        await a.customStatement('CREATE TABLE held(x)');
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await Future<void>.delayed(const Duration(milliseconds: 50));
      var runs = 0;
      await b.transaction(() async {
        runs++;
        await b.customStatement('CREATE TABLE after_wait(x)');
      });
      await hold;
      expect(runs, 1, reason: 'l\'action ne s\'exécute qu\'une fois');
      final tables = await a
          .customSelect(
            "SELECT name FROM sqlite_master WHERE name IN ('held', 'after_wait')",
          )
          .get();
      expect(tables, hasLength(2));
    });

    test('erreur pendant l\'action : jamais rejouée, annulée', () async {
      var runs = 0;
      await expectLater(
        b.transaction(() async {
          runs++;
          await b.customStatement('CREATE TABLE rolled_back(x)');
          throw StateError('échec simulé');
        }),
        throwsStateError,
      );
      expect(runs, 1);
      final t = await b
          .customSelect(
            "SELECT name FROM sqlite_master WHERE name = 'rolled_back'",
          )
          .get();
      expect(t, isEmpty);
    });
  });
}
