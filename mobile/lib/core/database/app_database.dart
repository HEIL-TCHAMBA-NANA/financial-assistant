import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'package:financial_assistant/core/config/app_environment.dart';

part 'app_database.g.dart';

/// Base SQLite locale (Drift).
///
/// Versions du schéma (docs/ACCOUNTING_SCHEMA.md) :
/// - 1 (V0.0) : aucune table;
/// - 2 (V0.1) : comptabilité en partie double (`schema/accounting_v2.drift`).
///
/// Chaque étape de migration s'exécute dans sa propre transaction SQLite,
/// `user_version` compris : une migration interrompue laisse la base dans
/// la version précédente, intacte.
@DriftDatabase(include: {'schema/accounting_v2.drift'})
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor, {this._onMigrationStep});

  /// Ouvre la base adaptée à l'environnement.
  ///
  /// `test` : toujours en mémoire, jamais de fichier (AC-005-01).
  /// `dev` : fichier distinct `financial_assistant_dev`, données fictives.
  factory AppDatabase.forEnvironment(AppEnvironment env) => switch (env) {
    AppEnvironment.test => AppDatabase.inMemory(),
    AppEnvironment.dev => AppDatabase(
      driftDatabase(name: 'financial_assistant_dev'),
    ),
  };

  /// Base volatile isolée, utilisée par les tests.
  factory AppDatabase.inMemory() => AppDatabase(NativeDatabase.memory());

  /// Réservé aux tests : appelé au milieu de chaque étape de migration
  /// (entités créées, données de référence et version non encore écrites)
  /// pour simuler une interruption.
  final void Function(int version)? _onMigrationStep;

  static const latestVersion = 2;

  @override
  int get schemaVersion => latestVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // Une base neuve suit exactement le chemin de migration depuis la
    // version 1 (vide) : schéma neuf et schéma migré sont identiques.
    onCreate: (m) => _upgrade(m, 1, schemaVersion),
    onUpgrade: (m, from, to) async {
      if (from > to) {
        // Une version plus récente de l'application a écrit cette base.
        throw StateError('SCHEMA_DOWNGRADE_UNSUPPORTED');
      }
      await _upgrade(m, from, to);
    },
    beforeOpen: (details) async {
      // Intégrité référentielle obligatoire (DATABASE_DESIGN).
      await customStatement('PRAGMA foreign_keys = ON');
      // Attente bornée si une autre connexion écrit (concurrence).
      await customStatement('PRAGMA busy_timeout = 5000');
    },
  );

  Future<void> _upgrade(Migrator m, int from, int to) async {
    for (var version = from + 1; version <= to; version++) {
      await transaction(() async {
        await _steps[version]!(m);
        await customStatement('PRAGMA user_version = $version');
      });
    }
  }

  late final Map<int, Future<void> Function(Migrator m)> _steps = {2: _toV2};

  /// Entités créées par la version 2, dans l'ordre du fichier `.drift`.
  static const v2Entities = [
    'account_functions',
    'transaction_kinds',
    'users',
    'accounts',
    'idx_accounts_owner',
    'uq_accounts_generic',
    'transactions',
    'idx_transactions_owner',
    'journal_entries',
    'postings',
    'idx_postings_account',
    'trg_account_functions_no_update',
    'trg_account_functions_no_delete',
    'trg_transaction_kinds_no_update',
    'trg_transaction_kinds_no_delete',
    'trg_users_no_update_id',
    'trg_accounts_identity_immutable',
    'trg_accounts_used_structure_immutable',
    'trg_accounts_used_no_delete',
    'trg_transactions_insert_draft',
    'trg_transactions_immutable_columns',
    'trg_transactions_status_transition',
    'trg_transactions_post_check',
    'trg_transactions_reversal_check',
    'trg_transactions_reversed_check',
    'trg_transactions_no_delete',
    'trg_entries_insert_draft_only',
    'trg_entries_no_update',
    'trg_entries_delete_draft_only',
    'trg_postings_insert_draft_only',
    'trg_postings_no_update',
    'trg_postings_delete_draft_only',
  ];

  Future<void> _toV2(Migrator m) async {
    // Drift crée avec IF NOT EXISTS : un objet homonyme préexistant serait
    // conservé en silence avec un schéma faux. On échoue donc d'emblée.
    final clash = await customSelect(
      'SELECT name FROM sqlite_master WHERE name IN '
      '(${List.filled(v2Entities.length, '?').join(', ')})',
      variables: [for (final n in v2Entities) Variable(n)],
    ).get();
    if (clash.isNotEmpty) throw StateError('SCHEMA_CONFLICT');

    final byName = {for (final e in allSchemaEntities) e.entityName: e};
    for (final name in v2Entities) {
      await m.create(byName[name]!);
    }
    _onMigrationStep?.call(2);
    // Données de référence (ADR-064) : fonction, famille, singleton, borné.
    await customStatement('''
      INSERT INTO account_functions (code, family, is_singleton, is_bounded)
      VALUES ('WALLET', 'ASSET', 0, 1),
             ('GENERAL_INCOME', 'INCOME', 1, 0),
             ('GENERAL_EXPENSE', 'EXPENSE', 1, 0),
             ('FEES', 'EXPENSE', 1, 0),
             ('OPENING_EQUITY', 'EQUITY', 1, 0),
             ('RECONCILIATION_GAIN', 'INCOME', 1, 0),
             ('RECONCILIATION_LOSS', 'EXPENSE', 1, 0)''');
    await customStatement('''
      INSERT INTO transaction_kinds (code, requires_entry)
      VALUES ('JOURNAL_ENTRY', 1), ('REVERSAL', 1)''');
  }
}
