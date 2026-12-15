import 'package:drift/drift.dart';

import 'package:financial_assistant/core/database/app_database.dart'
    show AppDatabase;
import 'package:financial_assistant/features/profile/application/profile_service.dart';
import 'package:financial_assistant/features/profile/domain/profile.dart';

final class SqliteProfileRepository implements ProfileRepository {
  SqliteProfileRepository(this._db);

  final AppDatabase _db;

  @override
  Future<Profile> read(String ownerId) async {
    final r = await _db
        .customSelect(
          'SELECT display_name, currency FROM owner_profiles '
          'WHERE owner_id = ?',
          variables: [Variable(ownerId)],
        )
        .getSingleOrNull();
    return r == null
        ? const Profile()
        : Profile(
            displayName: r.read<String>('display_name'),
            currency: r.read<String>('currency'),
          );
  }

  @override
  Future<void> save(String ownerId, String displayName, String currency) =>
      _db.customStatement(
        'INSERT INTO owner_profiles (owner_id, display_name, currency, '
        'updated_at) VALUES (?, ?, ?, ?) ON CONFLICT (owner_id) DO UPDATE SET '
        'display_name = excluded.display_name, currency = excluded.currency, '
        'updated_at = excluded.updated_at',
        [
          ownerId,
          displayName,
          currency,
          DateTime.now().toUtc().millisecondsSinceEpoch,
        ],
      );
}
