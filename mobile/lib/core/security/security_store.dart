import 'package:drift/drift.dart';

import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/security/lock_policy.dart';
import 'package:financial_assistant/core/security/recovery_key.dart';

/// Clé de récupération active et son état de confirmation.
final class ActiveRecoveryKey {
  const ActiveRecoveryKey({
    required this.id,
    required this.key,
    required this.createdAt,
    this.confirmedAt,
  });

  final String id;
  final RecoveryKey key;
  final DateTime createdAt;
  final DateTime? confirmedAt;

  bool get confirmed => confirmedAt != null;
}

/// Réglages de sécurité et clés de récupération, dans la base chiffrée
/// (schéma v5). La clé de récupération n'est donc jamais stockée en clair.
final class SecurityStore {
  SecurityStore(this._db, {IdGenerator? ids, DateTime Function()? clock})
    : _ids = ids ?? const SecureUuidGenerator(),
      _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final IdGenerator _ids;
  final DateTime Function() _clock;

  Future<LockTimeout> lockTimeout() async {
    final row = await _db
        .customSelect(
          "SELECT value FROM app_settings WHERE name = 'lock_timeout_seconds'",
        )
        .getSingleOrNull();
    return LockTimeout.fromStored(row?.read<String>('value'));
  }

  Future<void> setLockTimeout(LockTimeout timeout) => _db.customStatement(
    'INSERT INTO app_settings (name, value, updated_at) '
    "VALUES ('lock_timeout_seconds', ?, ?) "
    'ON CONFLICT (name) DO UPDATE SET value = excluded.value, '
    'updated_at = excluded.updated_at',
    [timeout.seconds.toString(), _clock().millisecondsSinceEpoch],
  );

  /// Masquage des montants à l'écran (US-113, ADR-101).
  Future<bool> amountsHidden() async {
    final row = await _db
        .customSelect(
          "SELECT value FROM display_settings WHERE name = 'amounts_hidden'",
        )
        .getSingleOrNull();
    return row?.read<int>('value') == 1;
  }

  Future<void> setAmountsHidden(bool hidden) => _db.customStatement(
    'INSERT INTO display_settings (name, value, updated_at) '
    "VALUES ('amounts_hidden', ?, ?) "
    'ON CONFLICT (name) DO UPDATE SET value = excluded.value, '
    'updated_at = excluded.updated_at',
    [if (hidden) 1 else 0, _clock().millisecondsSinceEpoch],
  );

  Future<ActiveRecoveryKey?> activeRecoveryKey() async {
    final row = await _db
        .customSelect(
          'SELECT id, key_material, created_at, confirmed_at '
          'FROM recovery_keys WHERE retired_at IS NULL',
        )
        .getSingleOrNull();
    if (row == null) return null;
    final confirmed = row.read<int?>('confirmed_at');
    return ActiveRecoveryKey(
      id: row.read<String>('id'),
      key: RecoveryKey(row.read<Uint8List>('key_material')),
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row.read<int>('created_at'),
      ),
      confirmedAt: confirmed == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(confirmed),
    );
  }

  /// Renvoie la clé active, ou en crée une (256 bits aléatoires).
  Future<ActiveRecoveryKey> ensureRecoveryKey() async {
    final existing = await activeRecoveryKey();
    if (existing != null) return existing;
    final key = RecoveryKey.generate();
    await _db.customInsert(
      'INSERT INTO recovery_keys (id, key_material, fingerprint, created_at) '
      'VALUES (?, ?, ?, ?)',
      variables: [
        Variable<String>(_ids.newId()),
        Variable<Uint8List>(key.bytes),
        Variable<String>(key.fingerprint),
        Variable<int>(_clock().millisecondsSinceEpoch),
      ],
    );
    return (await activeRecoveryKey())!;
  }

  /// Confirmation unique : la date n'est plus modifiable ensuite.
  Future<void> confirmRecoveryKey(String id) => _db.customStatement(
    'UPDATE recovery_keys SET confirmed_at = ? '
    'WHERE id = ? AND confirmed_at IS NULL AND retired_at IS NULL',
    [_clock().millisecondsSinceEpoch, id],
  );
}
