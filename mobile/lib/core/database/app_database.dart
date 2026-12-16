import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift/isolate.dart' show DriftRemoteException;

import 'package:financial_assistant/core/ids/id_generator.dart';

part 'app_database.g.dart';

/// Base SQLite locale (Drift).
///
/// Versions du schéma (docs/ACCOUNTING_SCHEMA.md) :
/// - 1 (V0.0) : aucune table;
/// - 2 (V0.1) : comptabilité en partie double (`schema/accounting_v2.drift`);
/// - 3 (V0.1 lot 3) : portefeuilles, instruments, rapprochements
///   (`schema/wallets_v3.drift`);
/// - 4 (V0.1 lot 4) : opérations datées, catégories, notes, remboursements,
///   corrections (`schema/transactions_v4.drift`);
/// - 5 (V0.1 lot 5) : réglages et clés de récupération, dans la base
///   chiffrée (`schema/security_v5.drift`);
/// - 6 (V0.2 lot 1) : registre budgétaire, enveloppes, politiques de
///   répartition (`schema/budget_v6.drift`, ADR-083) ;
/// - 7 (V0.2 lot 2) : cycle financier, clôtures, reports, dérogations
///   (`schema/cycle_v7.drift`, ADR-084) ;
/// - 8 (V0.2.2) : historique des libellés de portefeuille et journal des
///   sauvegardes (`schema/maintenance_v8.drift`, MNT-002, MNT-005) ;
/// - 9 (V0.3 lot 1) : plans de cycle, plafonds, seuils d'alerte, catégories
///   essentielles (`schema/planning_v9.drift`, ADR-089) ;
/// - 10 (V0.3 lot 1) : répartition alternative d'un revenu, profil
///   (`schema/profile_v10.drift`, ADR-090) ;
/// - 11 (V0.3 lot 2) : sources de revenus, revenus attendus
///   (`schema/income_v11.drift`, ADR-091) ;
/// - 12 (V0.4 lot 1) : dettes, créances, contreparties
///   (`schema/obligations_v12.drift`, ADR-093) ;
/// - 13 (V0.4 lot 2) : récurrences et échéances traitées
///   (`schema/recurrences_v13.drift`, ADR-094) ;
/// - 14 (V0.4 lot 3) : objectifs et fonds d'urgence
///   (`schema/goals_v14.drift`, ADR-095) ;
/// - 15 (V0.5 lot 1) : préférences du coach, alertes lues
///   (`schema/coach_v15.drift`, ADR-097) ;
/// - 16 (V0.5 lot 2) : achats envisagés, délais de réflexion
///   (`schema/purchases_v16.drift`, ADR-098) ;
/// - 17 (V0.5 lot 3) : niveau du coach, engagements, bilans
///   (`schema/habits_v17.drift`, ADR-099) ;
/// - 18 (V1.0 lot 2) : remboursements de frais, préférences d'affichage
///   (`schema/data_v18.drift`, ADR-101).
///
/// Chaque étape de migration s'exécute dans sa propre transaction SQLite,
/// `user_version` compris : une migration interrompue laisse la base dans
/// la version précédente, intacte.
@DriftDatabase(
  include: {
    'schema/accounting_v2.drift',
    'schema/wallets_v3.drift',
    'schema/transactions_v4.drift',
    'schema/security_v5.drift',
    'schema/budget_v6.drift',
    'schema/cycle_v7.drift',
    'schema/maintenance_v8.drift',
    'schema/planning_v9.drift',
    'schema/profile_v10.drift',
    'schema/income_v11.drift',
    'schema/obligations_v12.drift',
    'schema/recurrences_v13.drift',
    'schema/goals_v14.drift',
    'schema/coach_v15.drift',
    'schema/purchases_v16.drift',
    'schema/habits_v17.drift',
    'schema/data_v18.drift',
  },
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor, {this._onMigrationStep});

  /// Base volatile isolée, utilisée par les tests.
  factory AppDatabase.inMemory() => AppDatabase(NativeDatabase.memory());

  /// Réservé aux tests : appelé au milieu de chaque étape de migration
  /// (entités créées, données de référence et version non encore écrites)
  /// pour simuler une interruption.
  final void Function(int version)? _onMigrationStep;

  static const latestVersion = 18;

  final _reads = <String, (String, Object)>{};

  /// Résultat de [load], relu seulement si la base a changé depuis (ADR-102).
  /// Réservé aux lectures complètes de l'historique, dont plusieurs écrans
  /// ont besoin en même temps. Rien n'est écrit : la base reste la seule
  /// source, et tout disparaît avec la connexion.
  ///
  /// L'empreinte compte toute ligne modifiée par cette connexion
  /// (`total_changes`, triggers compris) et toute écriture d'une autre
  /// (`data_version`). Une transaction annulée vide le cache : elle a pu y
  /// laisser une lecture de ses propres écritures.
  Future<List<T>> cachedRead<T>(
    String key,
    Future<List<T>> Function() load,
  ) async {
    final stamp = await _stamp();
    if (_reads[key] case (final String at, final List<T> value)
        when at == stamp) {
      return value;
    }
    final value = List<T>.unmodifiable(await load());
    // Une écriture pendant la lecture : résultat rendu, mais pas gardé.
    if (await _stamp() == stamp) _reads[key] = (stamp, value);
    return value;
  }

  Future<String> _stamp() async {
    final r = await customSelect(
      'SELECT total_changes() AS n, data_version AS v FROM pragma_data_version',
    ).getSingle();
    return '${r.read<int>('n')}/${r.read<int>('v')}';
  }

  /// Nouvelles tentatives d'ouverture d'une transaction refusée par un
  /// verrou (SQLITE_BUSY) ; au-delà, l'erreur est remontée.
  static const busyRetries = 50;

  @override
  int get schemaVersion => latestVersion;

  /// Ouverture de transaction résistante aux verrous d'une autre connexion.
  ///
  /// La bibliothèque sqlite3mc précompilée n'attend pas réellement malgré
  /// `busy_timeout` (constaté : échec en quelques millisecondes). Seul
  /// l'échec du `BEGIN` est rejoué : Drift ouvre la transaction avant
  /// d'exécuter [action], donc rien n'a été lu ni écrit. Un verrou
  /// rencontré pendant [action] ou au `COMMIT` est remonté tel quel, après
  /// annulation par Drift. L'application n'ouvre qu'une connexion : ce cas
  /// ne concerne que plusieurs connexions au même fichier.
  @override
  Future<T> transaction<T>(
    Future<T> Function() action, {
    bool requireNew = false,
  }) async {
    for (var attempt = 0; ; attempt++) {
      var started = false;
      try {
        return await super.transaction(() {
          started = true;
          return action();
        }, requireNew: requireNew);
      } on Object catch (e) {
        _reads.clear();
        // Connexion en arrière-plan : l'erreur SQLite arrive enveloppée.
        final cause = e is DriftRemoteException ? e.remoteCause : e;
        const sqliteBusy = 5;
        if (started ||
            cause is! SqliteException ||
            (cause.resultCode & 0xff) != sqliteBusy ||
            attempt >= busyRetries) {
          rethrow;
        }
        await Future<void>.delayed(Duration(milliseconds: 2 + attempt * 2));
      }
    }
  }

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

  late final Map<int, Future<void> Function(Migrator m)> _steps = {
    2: _toV2,
    3: _toV3,
    4: _toV4,
    5: _toV5,
    6: _toV6,
    7: _toV7,
    8: _toV8,
    9: _toV9,
    10: _toV10,
    11: _toV11,
    12: _toV12,
    13: _toV13,
    14: _toV14,
    15: _toV15,
    16: _toV16,
    17: _toV17,
    18: _toV18,
  };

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

  /// Crée [names] dans l'ordre. Drift crée avec IF NOT EXISTS : un objet
  /// homonyme préexistant serait conservé en silence avec un schéma faux.
  /// On échoue donc d'emblée (SCHEMA_CONFLICT).
  Future<void> _createEntities(Migrator m, List<String> names) async {
    final clash = await customSelect(
      'SELECT name FROM sqlite_master WHERE name IN '
      '(${List.filled(names.length, '?').join(', ')})',
      variables: [for (final n in names) Variable(n)],
    ).get();
    if (clash.isNotEmpty) throw StateError('SCHEMA_CONFLICT');
    final byName = {for (final e in allSchemaEntities) e.entityName: e};
    for (final name in names) {
      await m.create(byName[name]!);
    }
  }

  /// Entités créées par la version 3, dans l'ordre du fichier `.drift`.
  static const v3Entities = [
    'uq_accounts_wallet_ref',
    'wallets',
    'idx_wallets_owner',
    'access_instruments',
    'idx_instruments_wallet',
    'wallet_status_events',
    'idx_wallet_events',
    'reconciliations',
    'idx_reconciliations_wallet',
    'command_receipts',
    'trg_postings_account_active',
    'trg_accounts_wallet_archive_zero',
    'trg_transactions_opening_check',
    'trg_wallets_structure_immutable',
    'trg_wallets_no_delete',
    'trg_instruments_insert_active',
    'trg_instruments_update',
    'trg_instruments_no_delete',
    'trg_wallet_events_no_update',
    'trg_wallet_events_no_delete',
    'trg_reconciliations_insert',
    'trg_reconciliations_update',
    'trg_reconciliations_no_delete',
    'trg_receipts_no_update',
    'trg_receipts_no_delete',
  ];

  /// Entités créées par la version 4, dans l'ordre du fichier `.drift`.
  static const v4Entities = [
    'categories',
    'uq_categories_active_label',
    'transaction_civil_dates',
    'idx_civil_dates_owner',
    'transaction_details',
    'transaction_metadata_changes',
    'idx_metadata_changes_tx',
    'idx_details_category',
    'idx_details_refund_of',
    'idx_transactions_history',
    'trg_categories_immutable',
    'trg_categories_no_delete',
    'trg_civil_dates_no_update',
    'trg_civil_dates_no_delete',
    'trg_details_update_check',
    'trg_details_audit_category',
    'trg_details_audit_note',
    'trg_metadata_changes_no_update',
    'trg_metadata_changes_no_delete',
    'trg_details_no_delete',
    'trg_details_insert_check',
    'trg_transactions_refunded_not_reversible',
  ];

  /// Entités créées par la version 5, dans l'ordre du fichier `.drift`.
  static const v5Entities = [
    'app_settings',
    'recovery_keys',
    'uq_recovery_keys_active',
    'trg_recovery_keys_update',
    'trg_recovery_keys_no_delete',
  ];

  /// Entités créées par la version 6, dans l'ordre du fichier `.drift`.
  static const v6Entities = [
    'envelopes',
    'uq_envelopes_main_code',
    'allocation_policies',
    'uq_policies_active',
    'allocation_rules',
    'budget_movements',
    'budget_lines',
    'idx_budget_lines_position',
    'idx_budget_lines_envelope',
    'allocation_residuals',
    'trg_envelopes_parent_savings',
    'trg_envelopes_update',
    'trg_envelopes_no_delete',
    'trg_policies_update',
    'trg_policies_no_delete',
    'trg_rules_insert',
    'trg_rules_no_update',
    'trg_rules_no_delete',
    'trg_movements_policy_check',
    'trg_movements_no_update',
    'trg_movements_no_delete',
    'trg_lines_no_update',
    'trg_lines_no_delete',
    'trg_residuals_no_update',
    'trg_residuals_no_delete',
  ];

  /// Entités créées par la version 7, dans l'ordre du fichier `.drift`.
  static const v7Entities = [
    'cycle_settings',
    'envelope_carry_rules',
    'cycle_closures',
    'cycle_closure_lines',
    'closure_movements',
    'derogations',
    'trg_cycle_settings_immutable',
    'trg_cycle_settings_no_delete',
    'trg_carry_rules_immutable',
    'trg_carry_rules_no_delete',
    'trg_closures_immutable',
    'trg_closures_no_delete',
    'trg_closures_in_order',
    'trg_closure_lines_immutable',
    'trg_closure_lines_no_delete',
    'trg_closure_movements_immutable',
    'trg_closure_movements_no_delete',
    'trg_derogations_immutable',
    'trg_derogations_no_delete',
  ];

  /// Entités créées par la version 8, dans l'ordre du fichier `.drift`.
  static const v8Entities = [
    'wallet_label_changes',
    'idx_wallet_label_changes',
    'backup_events',
    'trg_wallet_label_changes_insert',
    'trg_wallet_label_changes_no_update',
    'trg_wallet_label_changes_no_delete',
    'trg_wallets_label_tracked',
    'trg_backup_events_no_update',
    'trg_backup_events_no_delete',
  ];

  /// Entités créées par la version 18, dans l'ordre du fichier `.drift`.
  static const v18Entities = [
    'fee_refunds',
    'idx_fee_refunds_refund_of',
    'display_settings',
    'trg_fee_refunds_insert',
    'trg_fee_refunds_no_update',
    'trg_fee_refunds_no_delete',
    'trg_transactions_fee_refunded_not_reversible',
  ];

  /// Remboursements de frais et affichage : tables vides en ajout, un type
  /// de transaction.
  Future<void> _toV18(Migrator m) async {
    await _createEntities(m, v18Entities);
    _onMigrationStep?.call(18);
    await customStatement(
      "INSERT INTO transaction_kinds (code, requires_entry) "
      "VALUES ('FEE_REFUND', 1)",
    );
  }

  /// Entités créées par la version 17, dans l'ordre du fichier `.drift`.
  static const v17Entities = [
    'coach_levels',
    'commitments',
    'uq_commitments_active',
    'financial_reviews',
    'trg_commitments_update',
    'trg_commitments_no_delete',
    'trg_reviews_no_update',
    'trg_reviews_no_delete',
  ];

  /// Habitudes et bilans : tables vides en ajout.
  Future<void> _toV17(Migrator m) async {
    await _createEntities(m, v17Entities);
    _onMigrationStep?.call(17);
  }

  /// Entités créées par la version 16, dans l'ordre du fichier `.drift`.
  static const v16Entities = [
    'purchase_intents',
    'purchase_versions',
    'reflection_delays',
    'trg_purchase_intents_no_update',
    'trg_purchase_intents_no_delete',
    'trg_purchase_versions_insert',
    'trg_purchase_versions_no_update',
    'trg_purchase_versions_no_delete',
  ];

  /// Achats envisagés : tables vides en ajout.
  Future<void> _toV16(Migrator m) async {
    await _createEntities(m, v16Entities);
    _onMigrationStep?.call(16);
  }

  /// Entités créées par la version 15, dans l'ordre du fichier `.drift`.
  static const v15Entities = [
    'coach_preferences',
    'alert_rule_settings',
    'alert_reads',
  ];

  /// Coach : tables vides en ajout.
  Future<void> _toV15(Migrator m) async {
    await _createEntities(m, v15Entities);
    _onMigrationStep?.call(15);
  }

  /// Entités créées par la version 14, dans l'ordre du fichier `.drift`.
  static const v14Entities = [
    'goals',
    'idx_goals_envelope',
    'goal_versions',
    'trg_goals_insert',
    'trg_goals_no_update',
    'trg_goals_no_delete',
    'trg_goal_versions_insert',
    'trg_goal_versions_no_update',
    'trg_goal_versions_no_delete',
    'trg_envelopes_open_goal',
  ];

  /// Objectifs : tables vides en ajout, et un trigger sur les enveloppes.
  Future<void> _toV14(Migrator m) async {
    await _createEntities(m, v14Entities);
    _onMigrationStep?.call(14);
  }

  /// Entités créées par la version 13, dans l'ordre du fichier `.drift`.
  static const v13Entities = [
    'recurrences',
    'idx_recurrences_owner',
    'recurrence_occurrences',
    'trg_recurrences_identity',
    'trg_recurrences_no_delete',
    'trg_recurrence_occurrences_identity',
    'trg_recurrence_occurrences_no_delete',
    'trg_recurrence_occurrences_insert',
    'trg_recurrence_occurrences_link',
  ];

  /// Récurrences : tables vides en ajout.
  Future<void> _toV13(Migrator m) async {
    await _createEntities(m, v13Entities);
    _onMigrationStep?.call(13);
  }

  /// Entités créées par la version 12, dans l'ordre du fichier `.drift`.
  static const v12Entities = [
    'counterparties',
    'obligations',
    'idx_obligations_owner',
    'obligation_operations',
    'uq_obligation_origin',
    'idx_obligation_operations',
    'trg_counterparties_identity',
    'trg_counterparties_no_delete',
    'trg_obligations_identity',
    'trg_obligations_no_delete',
    'trg_obligation_operations_insert',
    'trg_obligation_operations_no_update',
    'trg_obligation_operations_no_delete',
    'trg_transactions_obligation_balance',
  ];

  /// Dettes et créances : tables vides en ajout, données de référence
  /// étendues par insertion (ADR-066).
  Future<void> _toV12(Migrator m) async {
    await _createEntities(m, v12Entities);
    _onMigrationStep?.call(12);
    await customStatement('''
      INSERT INTO account_functions (code, family, is_singleton, is_bounded)
      VALUES ('DEBT', 'LIABILITY', 0, 0), ('RECEIVABLE', 'ASSET', 0, 0)''');
    await customStatement('''
      INSERT INTO transaction_kinds (code, requires_entry)
      VALUES ('BORROWING', 1), ('DEBT_REPAYMENT', 1), ('LENDING', 1),
             ('LOAN_COLLECTION', 1), ('RECEIVABLE_WRITE_OFF', 1),
             ('OBLIGATION_OPENING', 1)''');
  }

  /// Entités créées par la version 11, dans l'ordre du fichier `.drift`.
  static const v11Entities = [
    'income_sources',
    'uq_income_sources_active_label',
    'expected_incomes',
    'idx_expected_incomes_owner',
    'income_transaction_sources',
    'trg_income_sources_identity',
    'trg_income_sources_no_delete',
    'trg_expected_incomes_insert',
    'trg_expected_incomes_update',
    'trg_expected_incomes_received',
    'trg_expected_incomes_no_delete',
    'trg_income_tx_sources_insert',
    'trg_income_tx_sources_identity',
    'trg_income_tx_sources_no_delete',
  ];

  /// Sources de revenus et revenus attendus : tables vides en ajout.
  Future<void> _toV11(Migrator m) async {
    await _createEntities(m, v11Entities);
    _onMigrationStep?.call(11);
  }

  /// Entités créées par la version 10, dans l'ordre du fichier `.drift`.
  static const v10Entities = [
    'allocation_alternatives',
    'owner_profiles',
    'trg_alternatives_insert',
    'trg_alternatives_no_update',
    'trg_alternatives_no_delete',
  ];

  /// Répartition alternative et profil : deux tables vides en ajout.
  Future<void> _toV10(Migrator m) async {
    await _createEntities(m, v10Entities);
    _onMigrationStep?.call(10);
  }

  /// Entités créées par la version 9, dans l'ordre du fichier `.drift`.
  static const v9Entities = [
    'category_essentials',
    'cycle_plans',
    'cycle_plan_lines',
    'uq_plan_lines_envelope',
    'uq_plan_lines_category',
    'alert_thresholds',
    'trg_category_essentials_identity',
    'trg_category_essentials_no_delete',
    'trg_cycle_plans_no_update',
    'trg_cycle_plans_no_delete',
    'trg_plan_lines_no_update',
    'trg_plan_lines_no_delete',
    'trg_alert_thresholds_no_update',
    'trg_alert_thresholds_no_delete',
  ];

  /// Catégories par défaut marquées essentielles (DM-04, liste validée par
  /// le propriétaire). Seules les catégories d'origine qui portent encore ce
  /// nom sont marquées ; tout reste modifiable.
  static const defaultEssentialLabels = [
    'Alimentation',
    'Transport',
    'Logement',
    'Santé',
    'Études',
  ];

  /// Planification V0.3 : tables en ajout ; catégories essentielles
  /// initiales. Ni solde, ni écriture, ni libellé n'est modifié.
  Future<void> _toV9(Migrator m) async {
    await _createEntities(m, v9Entities);
    _onMigrationStep?.call(9);
    await customStatement(
      'INSERT INTO category_essentials '
      '(category_id, owner_id, category_kind, essential, updated_at) '
      "SELECT id, owner_id, kind, 1, ? FROM categories WHERE kind = 'EXPENSE' "
      'AND is_default = 1 AND label IN '
      "(${List.filled(defaultEssentialLabels.length, '?').join(', ')})",
      [
        DateTime.now().toUtc().millisecondsSinceEpoch,
        ...defaultEssentialLabels,
      ],
    );
  }

  /// Maintenance V0.2.2 : deux tables en ajout seul ; aucune donnée
  /// existante n'est modifiée. Les libellés actuels restent tels quels.
  Future<void> _toV8(Migrator m) async {
    await _createEntities(m, v8Entities);
    _onMigrationStep?.call(8);
  }

  /// Cycle financier. Aucune donnée existante n'est modifiée ; le jour de
  /// début (9 par défaut) et les règles de report sont créés au démarrage
  /// (`ensureDefaults`), comme pour un nouveau propriétaire.
  Future<void> _toV7(Migrator m) async {
    await _createEntities(m, v7Entities);
    _onMigrationStep?.call(7);
  }

  /// Registre budgétaire. Pour chaque portefeuille existant dont le solde
  /// est non nul, un mouvement d'initialisation place ce solde dans la
  /// position non affectée : aucune affectation n'est inventée (US-148),
  /// l'utilisateur répartit ensuite. Les enveloppes et la politique par
  /// défaut sont créées au démarrage, comme pour un nouveau propriétaire.
  Future<void> _toV6(Migrator m) async {
    await _createEntities(m, v6Entities);
    _onMigrationStep?.call(6);
    const ids = SecureUuidGenerator();
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final balances = await customSelect('''
      SELECT w.id AS wallet_id, w.owner_id,
             sum(CASE p.side WHEN 'DEBIT' THEN p.amount_minor
                 ELSE -p.amount_minor END) AS balance
      FROM wallets w
      JOIN postings p ON p.account_id = w.account_id
      JOIN journal_entries e ON e.id = p.entry_id
      JOIN transactions t ON t.id = e.transaction_id
      WHERE t.status IN ('POSTED', 'REVERSED')
      GROUP BY w.id, w.owner_id
      HAVING balance <> 0
      ORDER BY w.created_at, w.id''').get();
    for (final row in balances) {
      final movement = ids.newId();
      final owner = row.read<String>('owner_id');
      await customStatement(
        'INSERT INTO budget_movements (id, owner_id, kind, note, created_at) '
        "VALUES (?, ?, 'MIGRATION_INIT', ?, ?)",
        [movement, owner, 'Solde existant à la migration v6', now],
      );
      await customStatement(
        'INSERT INTO budget_lines '
        '(movement_id, line_no, owner_id, wallet_id, envelope_id, amount_minor) '
        'VALUES (?, 1, ?, ?, NULL, ?)',
        [
          movement,
          owner,
          row.read<String>('wallet_id'),
          row.read<int>('balance'),
        ],
      );
    }
  }

  Future<void> _toV5(Migrator m) async {
    await _createEntities(m, v5Entities);
    _onMigrationStep?.call(5);
  }

  Future<void> _toV4(Migrator m) async {
    await _createEntities(m, v4Entities);
    _onMigrationStep?.call(4);
    await customStatement('''
      INSERT INTO transaction_kinds (code, requires_entry)
      VALUES ('INCOME', 1), ('EXPENSE', 1), ('EXPENSE_REFUND', 1)''');
    // Dates civiles des transactions existantes : calculées une fois en
    // Africa/Douala (UTC+1, sans heure d'été), marquées MIGRATION. Aucune
    // écriture n'est modifiée.
    await customStatement('''
      INSERT INTO transaction_civil_dates
        (transaction_id, owner_id, occurred_on, time_zone, source)
      SELECT id, owner_id,
             date(occurred_at / 1000 + 3600, 'unixepoch'),
             'Africa/Douala', 'MIGRATION'
      FROM transactions''');
  }

  Future<void> _toV3(Migrator m) async {
    await _createEntities(m, v3Entities);
    _onMigrationStep?.call(3);
    // Les données de référence s'étendent par insertion (ADR-066).
    await customStatement('''
      INSERT INTO transaction_kinds (code, requires_entry)
      VALUES ('OPENING_BALANCE', 1), ('TRANSFER', 1), ('FEE', 1),
             ('RECONCILIATION_ADJUSTMENT', 1)''');
  }

  Future<void> _toV2(Migrator m) async {
    await _createEntities(m, v2Entities);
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
