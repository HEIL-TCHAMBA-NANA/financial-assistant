import 'package:financial_assistant/core/database/app_database.dart';

/// Ramène une base neuve (avec ses données) au schéma d'une version
/// antérieure : retire, dans l'ordre inverse de création, les objets des
/// versions ultérieures, puis écrit `user_version`. Les données des tables
/// conservées restent intactes : on obtient une base « telle qu'une
/// ancienne version l'aurait laissée », pour tester une migration réelle.
Future<void> downgradeSchema(AppDatabase db, int version) async {
  const byVersion = {
    5: AppDatabase.v5Entities,
    6: AppDatabase.v6Entities,
    7: AppDatabase.v7Entities,
    8: AppDatabase.v8Entities,
    9: AppDatabase.v9Entities,
    10: AppDatabase.v10Entities,
    11: AppDatabase.v11Entities,
    12: AppDatabase.v12Entities,
    13: AppDatabase.v13Entities,
    14: AppDatabase.v14Entities,
    15: AppDatabase.v15Entities,
    16: AppDatabase.v16Entities,
    17: AppDatabase.v17Entities,
    18: AppDatabase.v18Entities,
  };
  for (var v = AppDatabase.latestVersion; v > version; v--) {
    for (final name in byVersion[v]!.reversed) {
      final type = name.startsWith('trg_')
          ? 'TRIGGER'
          : name.startsWith('uq_') || name.startsWith('idx_')
          ? 'INDEX'
          : 'TABLE';
      await db.customStatement('DROP $type $name');
    }
  }
  if (version < 18) {
    await _removeReferences(db, [('transaction_kinds', "'FEE_REFUND'")]);
  }
  if (version < 12) await _removeV12References(db);
  await db.customStatement('PRAGMA user_version = $version');
}

/// Données de référence ajoutées par la version 12.
Future<void> _removeV12References(AppDatabase db) => _removeReferences(db, [
  ('account_functions', "'DEBT', 'RECEIVABLE'"),
  (
    'transaction_kinds',
    "'BORROWING', 'DEBT_REPAYMENT', 'LENDING', 'LOAN_COLLECTION', "
        "'RECEIVABLE_WRITE_OFF', 'OBLIGATION_OPENING'",
  ),
]);

/// Le trigger de protection est retiré le temps de la suppression, puis
/// recréé.
Future<void> _removeReferences(
  AppDatabase db,
  List<(String, String)> references,
) async {
  for (final (table, codes) in references) {
    final trigger = 'trg_${table}_no_delete';
    final sql = await db
        .customSelect("SELECT sql FROM sqlite_master WHERE name = '$trigger'")
        .getSingle();
    await db.customStatement('DROP TRIGGER $trigger');
    await db.customStatement('DELETE FROM $table WHERE code IN ($codes)');
    await db.customStatement(sql.read<String>('sql'));
  }
}
