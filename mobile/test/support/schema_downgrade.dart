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
  await db.customStatement('PRAGMA user_version = $version');
}
