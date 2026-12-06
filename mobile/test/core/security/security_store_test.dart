import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/security/lock_policy.dart';
import 'package:financial_assistant/core/security/security_store.dart';

void main() {
  late AppDatabase db;
  late SecurityStore store;
  setUp(() {
    db = AppDatabase.inMemory();
    store = SecurityStore(db);
  });
  tearDown(() => db.close());

  test(
    'délai de verrouillage : défaut 1 min, puis valeur enregistrée',
    () async {
      expect(await store.lockTimeout(), LockTimeout.m1);
      await store.setLockTimeout(LockTimeout.s30);
      expect(await store.lockTimeout(), LockTimeout.s30);
      await store.setLockTimeout(LockTimeout.m5);
      expect(await store.lockTimeout(), LockTimeout.m5);
    },
  );

  test('clé inconnue refusée par la base', () async {
    await expectLater(
      db.customStatement(
        "INSERT INTO app_settings VALUES ('lock_disabled', '1', 0)",
      ),
      throwsA(anything),
    );
  });

  test('clé de récupération : créée une fois, relue identique, confirmée une '
      'seule fois', () async {
    expect(await store.activeRecoveryKey(), isNull);
    final a = await store.ensureRecoveryKey();
    final b = await store.ensureRecoveryKey();
    expect(b.id, a.id);
    expect(b.key.hex, a.key.hex);
    expect(a.confirmed, isFalse);
    await store.confirmRecoveryKey(a.id);
    final c = (await store.activeRecoveryKey())!;
    expect(c.confirmed, isTrue);
    await expectLater(
      db.customStatement(
        'UPDATE recovery_keys SET confirmed_at = confirmed_at + 1',
      ),
      throwsA(anything),
      reason: 'confirmation figée',
    );
  });

  test('matériel de clé immuable et jamais supprimé ; une seule clé active', () async {
    final a = await store.ensureRecoveryKey();
    await expectLater(
      db.customStatement(
        "UPDATE recovery_keys SET key_material = zeroblob(32) WHERE id = ?",
        [a.id],
      ),
      throwsA(anything),
    );
    await expectLater(
      db.customStatement('DELETE FROM recovery_keys'),
      throwsA(anything),
    );
    await expectLater(
      db.customStatement(
        'INSERT INTO recovery_keys (id, key_material, fingerprint, created_at) '
        "VALUES ('${'b' * 36}', zeroblob(32), '${'0' * 16}', 0)",
      ),
      throwsA(anything),
      reason: 'deuxième clé active',
    );
  });
}
