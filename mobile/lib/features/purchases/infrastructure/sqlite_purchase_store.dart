import 'package:drift/drift.dart';

import 'package:financial_assistant/core/database/app_database.dart'
    show AppDatabase;
import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/purchases/application/purchase_service.dart';
import 'package:financial_assistant/features/purchases/domain/purchase.dart';

/// Achats envisagés SQLite (schéma v16, ADR-098).
final class SqlitePurchaseStore implements PurchaseRepository {
  SqlitePurchaseStore(this._db, {this._ids = const SecureUuidGenerator()});

  final AppDatabase _db;
  final IdGenerator _ids;

  static int _ms(DateTime t) => t.toUtc().millisecondsSinceEpoch;
  static DateTime _time(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

  @override
  Future<List<Purchase>> purchases(String ownerId) async {
    final versions = <String, List<PurchaseVersion>>{};
    for (final r
        in await _db
            .customSelect(
              'SELECT * FROM purchase_versions WHERE owner_id = ? '
              'ORDER BY intent_id, version',
              variables: [Variable(ownerId)],
            )
            .get()) {
      (versions[r.read<String>('intent_id')] ??= []).add(
        PurchaseVersion(
          version: r.read<int>('version'),
          status: PurchaseStatus.fromCode(r.read<String>('status')),
          details: PurchaseDetails(
            label: r.read<String>('label'),
            amountMinor: r.read<int>('amount_minor'),
            envelopeId: r.read<String>('envelope_id'),
            categoryId: r.read<String?>('category_id'),
            priority: PurchasePriority.fromRank(r.read<int>('priority')),
            urgent: r.read<int>('urgent') == 1,
          ),
          at: _time(r.read<int>('created_at')),
          waitUntil: switch (r.read<int?>('wait_until')) {
            final int ms => _time(ms),
            null => null,
          },
          remindOn: switch (r.read<String?>('remind_on')) {
            final String s => CivilDay.parse(s),
            null => null,
          },
        ),
      );
    }
    return [
      for (final r
          in await _db
              .customSelect(
                'SELECT id, created_at FROM purchase_intents '
                'WHERE owner_id = ? ORDER BY created_at, id',
                variables: [Variable(ownerId)],
              )
              .get())
        Purchase(
          id: r.read<String>('id'),
          createdAt: _time(r.read<int>('created_at')),
          versions: versions[r.read<String>('id')]!,
        ),
    ];
  }

  @override
  Future<String> insertIntent(String ownerId, DateTime at) async {
    final id = _ids.newId();
    await _db.customStatement(
      'INSERT INTO purchase_intents (id, owner_id, created_at) '
      'VALUES (?, ?, ?)',
      [id, ownerId, _ms(at)],
    );
    return id;
  }

  @override
  Future<void> insertVersion(
    String ownerId,
    String intentId,
    PurchaseVersion version,
  ) {
    final d = version.details;
    return _db.customStatement(
      'INSERT INTO purchase_versions (intent_id, owner_id, version, status, '
      'label, amount_minor, envelope_id, category_id, priority, urgent, '
      'wait_until, remind_on, created_at) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [
        intentId,
        ownerId,
        version.version,
        version.status.code,
        d.label,
        d.amountMinor,
        d.envelopeId,
        d.categoryId,
        d.priority.rank,
        d.urgent ? 1 : 0,
        version.waitUntil == null ? null : _ms(version.waitUntil!),
        version.remindOn?.toString(),
        _ms(version.at),
      ],
    );
  }

  @override
  Future<ReflectionDelays?> delays(String ownerId) async {
    final r = await _db
        .customSelect(
          'SELECT * FROM reflection_delays WHERE owner_id = ?',
          variables: [Variable(ownerId)],
        )
        .getSingleOrNull();
    DelayTier tier(int n) =>
        (from: r!.read<int>('from_$n'), hours: r.read<int>('hours_$n'));
    return r == null ? null : ReflectionDelays(tier(1), tier(2), tier(3));
  }

  @override
  Future<void> saveDelays(String ownerId, ReflectionDelays d, DateTime at) =>
      _db.customStatement(
        'INSERT INTO reflection_delays (owner_id, from_1, hours_1, from_2, '
        'hours_2, from_3, hours_3, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?) '
        'ON CONFLICT (owner_id) DO UPDATE SET '
        'from_1 = excluded.from_1, hours_1 = excluded.hours_1, '
        'from_2 = excluded.from_2, hours_2 = excluded.hours_2, '
        'from_3 = excluded.from_3, hours_3 = excluded.hours_3, '
        'updated_at = excluded.updated_at',
        [
          ownerId,
          for (final t in d.tiers) ...[t.from, t.hours],
          _ms(at),
        ],
      );
}
