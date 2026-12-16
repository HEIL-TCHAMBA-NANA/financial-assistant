import 'package:drift/drift.dart';
import 'package:drift/isolate.dart' show DriftRemoteException;
import 'package:drift/native.dart' show SqliteException;

import 'package:financial_assistant/core/database/app_database.dart'
    show AppDatabase;
import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/money/allocation.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/budget/application/budget_repository.dart';
import 'package:financial_assistant/features/budget/domain/adjustment.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';

typedef _Line = ({String walletId, String? envelopeId, int minor});

/// Registre budgétaire SQLite (schéma v6, ADR-083).
///
/// Les lignes d'un mouvement lié à une transaction sont **déduites de ses
/// écritures** : pour chaque portefeuille touché, la variation de son compte
/// WALLET est répartie selon la règle. La somme des lignes par portefeuille
/// est vérifiée égale à cette variation avant d'écrire : les positions d'un
/// portefeuille totalisent toujours son solde.
///
/// Chaque commande s'exécute dans une transaction (imbriquée dans l'unité de
/// travail de l'appelant) : un échec annule aussi l'écriture comptable
/// (INV-014).
final class SqliteBudgetStore implements BudgetRegister, BudgetRepository {
  SqliteBudgetStore(
    this._db, {
    this._ids = const SecureUuidGenerator(),
    DateTime Function()? clock,
  }) : _clock = clock ?? (() => DateTime.now().toUtc());

  final AppDatabase _db;
  final IdGenerator _ids;
  final DateTime Function() _clock;

  static int _ms(DateTime t) => t.toUtc().millisecondsSinceEpoch;
  static DateTime _at(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

  // --- Valeurs par défaut ------------------------------------------------------

  @override
  Future<void> ensureDefaults(String ownerId) => _guard(
    () => _db.transaction(() async {
      final count = await _db
          .customSelect(
            'SELECT count(*) AS n FROM envelopes WHERE owner_id = ?',
            variables: [Variable(ownerId)],
          )
          .getSingle();
      if (count.read<int>('n') > 0) {
        await _ensureCycleDefaults(ownerId);
        return;
      }
      final now = _ms(_clock());
      final mainIds = <EnvelopeCode, String>{};
      var order = 0;
      for (final code in EnvelopeCode.main) {
        final id = _ids.newId();
        mainIds[code] = id;
        await _insertEnvelope(
          id,
          ownerId,
          code,
          null,
          code.defaultLabel,
          ++order,
          now,
        );
      }
      var subOrder = 0;
      for (final label in defaultSavingsSubEnvelopes) {
        await _insertEnvelope(
          _ids.newId(),
          ownerId,
          EnvelopeCode.savingsSub,
          mainIds[EnvelopeCode.savings],
          label,
          ++subOrder,
          now,
        );
      }
      await _insertPolicy(
        ownerId: ownerId,
        version: 1,
        rounding: RoundingMode.largestRemainder,
        rules: [
          for (final code in EnvelopeCode.main)
            (envelopeId: mainIds[code]!, basisPoints: code.defaultBasisPoints),
        ],
        now: now,
      );
      await _ensureCycleDefaults(ownerId);
    }),
  );

  /// Jour de début par défaut (9) et règles de report de la méthode
  /// (US-051) ; idempotent, aussi pour une base migrée en v7.
  Future<void> _ensureCycleDefaults(String ownerId) async {
    final settings = await _db
        .customSelect(
          'SELECT count(*) AS n FROM cycle_settings WHERE owner_id = ?',
          variables: [Variable(ownerId)],
        )
        .getSingle();
    if (settings.read<int>('n') == 0) {
      final d = CycleCalendar.defaultSetting;
      await _db.customStatement(
        'INSERT INTO cycle_settings (id, owner_id, start_day, effective_from, '
        'created_at) VALUES (?, ?, ?, ?, ?)',
        [
          _ids.newId(),
          ownerId,
          d.startDay,
          d.effectiveFrom.toString(),
          _ms(_clock()),
        ],
      );
    }
    for (final r
        in await _db
            .customSelect(
              'SELECT e.id, e.code FROM envelopes e '
              'LEFT JOIN envelope_carry_rules c ON c.envelope_id = e.id '
              "WHERE e.owner_id = ? AND e.code <> 'SAVINGS_SUB' "
              'AND c.envelope_id IS NULL',
              variables: [Variable(ownerId)],
            )
            .get()) {
      await _db.customStatement(
        'INSERT INTO envelope_carry_rules (envelope_id, owner_id, rule) '
        'VALUES (?, ?, ?)',
        [
          r.read<String>('id'),
          ownerId,
          CarryRule.defaultFor(r.read<String>('code')).code,
        ],
      );
    }
  }

  Future<void> _insertEnvelope(
    String id,
    String ownerId,
    EnvelopeCode code,
    String? parentId,
    String label,
    int sortOrder,
    int now,
  ) => _db.customStatement(
    'INSERT INTO envelopes (id, owner_id, code, parent_id, label, '
    'sort_order, created_at) VALUES (?, ?, ?, ?, ?, ?, ?)',
    [id, ownerId, code.code, parentId, label, sortOrder, now],
  );

  Future<String> _insertPolicy({
    required String ownerId,
    required int version,
    required RoundingMode rounding,
    required List<({String envelopeId, int basisPoints})> rules,
    required int now,
  }) async {
    final id = _ids.newId();
    await _db.customStatement(
      'INSERT INTO allocation_policies (id, owner_id, version, rounding, '
      'created_at) VALUES (?, ?, ?, ?, ?)',
      [id, ownerId, version, rounding.code, now],
    );
    var rank = 0;
    for (final r in rules) {
      await _db.customStatement(
        'INSERT INTO allocation_rules (policy_id, owner_id, envelope_id, '
        'sort_rank, basis_points) VALUES (?, ?, ?, ?, ?)',
        [id, ownerId, r.envelopeId, ++rank, r.basisPoints],
      );
    }
    return id;
  }

  // --- Registre : mouvements issus des écritures ------------------------------

  @override
  Future<void> recordTransaction({
    required String ownerId,
    required String transactionId,
    required BudgetRule rule,
    String? derogationReason,
  }) => _guard(
    () => _db.transaction(() async {
      final existing = await _movementOf(transactionId);
      if (existing != null) {
        await _checkReplay(ownerId, existing, rule);
        return;
      }
      await ensureDefaults(ownerId);
      final deltas = await _deltas(ownerId, transactionId);
      if (deltas.isEmpty) return;
      final movementId = _ids.newId();
      final List<_Line> lines;
      String kind;
      String? policyId;
      List<({String envelopeId, int residual})>? residuals;
      switch (rule) {
        case Unassigned():
          kind = 'UNASSIGNED';
          lines = [
            for (final d in deltas)
              (walletId: d.walletId, envelopeId: null, minor: d.minor),
          ];
        case ToEnvelope(:final envelopeId):
          kind = 'ENVELOPE';
          final e = await _usableEnvelope(ownerId, envelopeId);
          lines = [
            for (final d in deltas)
              (walletId: d.walletId, envelopeId: e, minor: d.minor),
          ];
        case LikeTransaction(transactionId: final original):
          kind = 'REFUND';
          final e = await _envelopeOfOriginal(ownerId, original);
          lines = [
            for (final d in deltas)
              (walletId: d.walletId, envelopeId: e, minor: d.minor),
          ];
        case LikeFees(transactionId: final original):
          kind = 'REFUND';
          final e = await _feeEnvelopeOfOriginal(ownerId, original);
          lines = [
            for (final d in deltas)
              (walletId: d.walletId, envelopeId: e, minor: d.minor),
          ];
        case TransferRule(:final envelopeId, :final feeEnvelopeId):
          kind = 'TRANSFER';
          lines = await _transferLines(
            ownerId,
            deltas,
            envelopeId,
            feeEnvelopeId,
          );
        case ByPolicy():
          kind = 'POLICY_ALLOCATION';
          if (deltas.length != 1 || deltas.single.minor <= 0) {
            throw const BudgetException(BudgetErrorCode.ruleMismatch);
          }
          final policy = await activePolicy(ownerId);
          if (policy == null) {
            throw const BudgetException(BudgetErrorCode.noActivePolicy);
          }
          policyId = policy.id;
          final d = deltas.single;
          final amount = Money(d.minor, d.currency);
          final bps = [for (final r in policy.rules) r.basisPoints];
          final List<Money> shares;
          if (policy.rounding == RoundingMode.carryRemainders) {
            final previous = await _lastResiduals(policy.id);
            final carry = allocateWithCarry(amount, bps, [
              for (final r in policy.rules) previous[r.envelope.id] ?? 0,
            ]);
            shares = carry.shares;
            residuals = [
              for (var i = 0; i < policy.rules.length; i++)
                (
                  envelopeId: policy.rules[i].envelope.id,
                  residual: carry.residuals[i],
                ),
            ];
          } else {
            shares = allocateByBasisPoints(amount, bps);
          }
          lines = [
            for (var i = 0; i < policy.rules.length; i++)
              (
                walletId: d.walletId,
                envelopeId: policy.rules[i].envelope.id,
                minor: shares[i].minor,
              ),
          ];
      }
      _checkBalanced(lines, deltas);
      await _insertMovement(
        id: movementId,
        ownerId: ownerId,
        transactionId: transactionId,
        kind: kind,
        policyId: policyId,
        lines: lines,
        derogationReason: derogationReason,
      );
      for (final r
          in residuals ?? const <({String envelopeId, int residual})>[]) {
        await _db.customStatement(
          'INSERT INTO allocation_residuals (movement_id, owner_id, '
          'envelope_id, residual) VALUES (?, ?, ?, ?)',
          [movementId, ownerId, r.envelopeId, r.residual],
        );
      }
    }),
  );

  @override
  Future<void> recordReversal({
    required String ownerId,
    required String reversalTransactionId,
    required String originalTransactionId,
  }) => _guard(
    () => _db.transaction(() async {
      final existing = await _movementOf(reversalTransactionId);
      if (existing != null) {
        if (existing.kind != 'REVERSAL') {
          throw const BudgetException(BudgetErrorCode.ruleMismatch);
        }
        return;
      }
      final deltas = await _deltas(ownerId, reversalTransactionId);
      if (deltas.isEmpty) return;
      final original = await _movementOf(originalTransactionId);
      final lines = original == null
          // Transaction antérieure au registre : son effet est dans la
          // position non affectée (initialisation v6).
          ? [
              for (final d in deltas)
                (walletId: d.walletId, envelopeId: null, minor: d.minor),
            ]
          : [
              for (final l in [
                ...await _lines(original.id),
                // Revenu réparti autrement (US-050) : cette réaffectation
                // est défaite avec lui. Ses lignes s'annulent par
                // portefeuille, l'équilibre est conservé.
                ...await _alternativeLines(original.id),
              ])
                (
                  walletId: l.walletId,
                  envelopeId: l.envelopeId,
                  minor: -l.minor,
                ),
            ];
      _checkBalanced(lines, deltas);
      await _insertMovement(
        id: _ids.newId(),
        ownerId: ownerId,
        transactionId: reversalTransactionId,
        kind: 'REVERSAL',
        reversalOf: original?.id,
        lines: lines,
      );
    }),
  );

  @override
  Future<BudgetRule?> ruleOf(String ownerId, String transactionId) async {
    final m = await _movementOf(transactionId);
    if (m == null || m.ownerId != ownerId) return null;
    final lines = await _lines(m.id);
    String? envelopeOfPositive() => lines
        .firstWhere((l) => l.minor > 0, orElse: () => lines.first)
        .envelopeId;
    return switch (m.kind) {
      'UNASSIGNED' => const Unassigned(),
      'POLICY_ALLOCATION' => const ByPolicy(),
      'ENVELOPE' || 'REFUND' =>
        lines.first.envelopeId == null
            ? const Unassigned()
            : ToEnvelope(lines.first.envelopeId),
      'TRANSFER' => TransferRule(
        envelopeId: envelopeOfPositive(),
        feeEnvelopeId: _feeEnvelope(lines) ?? envelopeOfPositive(),
      ),
      _ => null,
    };
  }

  static String? _feeEnvelope(List<_Line> lines) {
    final received = lines
        .where((l) => l.minor > 0)
        .fold<int>(0, (t, l) => t + l.minor);
    final sourceWallet = lines
        .firstWhere((l) => l.minor < 0, orElse: () => lines.first)
        .walletId;
    final source = lines.where((l) => l.walletId == sourceWallet).toList();
    final total = source.fold<int>(0, (t, l) => t - l.minor);
    if (total == received) return null;
    return source.length > 1 ? source.last.envelopeId : source.first.envelopeId;
  }

  /// Rejeu : la transaction a déjà son mouvement ; la règle redemandée doit
  /// être la même, sinon c'est une autre commande (conflit).
  Future<void> _checkReplay(
    String ownerId,
    ({String id, String ownerId, String kind}) existing,
    BudgetRule rule,
  ) async {
    final personalUsage = await _personalUsage(ownerId);
    final same = switch (rule) {
      Unassigned() => existing.kind == 'UNASSIGNED',
      ByPolicy() => existing.kind == 'POLICY_ALLOCATION',
      LikeTransaction() || LikeFees() => existing.kind == 'REFUND',
      ToEnvelope(:final envelopeId) =>
        existing.kind == 'ENVELOPE' &&
            (await _lines(existing.id))
                .every((l) => l.envelopeId == (envelopeId ?? personalUsage)),
      TransferRule(:final envelopeId) =>
        existing.kind == 'TRANSFER' &&
            (await _lines(existing.id)).any(
              (l) =>
                  l.minor > 0 && l.envelopeId == (envelopeId ?? personalUsage),
            ),
    };
    if (existing.ownerId != ownerId || !same) {
      throw const BudgetException(BudgetErrorCode.ruleMismatch);
    }
  }

  Future<List<_Line>> _transferLines(
    String ownerId,
    List<_Delta> deltas,
    String? envelopeId,
    String? feeEnvelopeId,
  ) async {
    final source = deltas.where((d) => d.minor < 0).toList();
    final destination = deltas.where((d) => d.minor > 0).toList();
    if (source.length != 1 || destination.length != 1) {
      throw const BudgetException(BudgetErrorCode.ruleMismatch);
    }
    final debited = -source.single.minor;
    final received = destination.single.minor;
    if (debited < received) {
      throw const BudgetException(BudgetErrorCode.ruleMismatch);
    }
    final e = await _usableEnvelope(ownerId, envelopeId);
    final f = feeEnvelopeId == null
        ? e
        : await _usableEnvelope(ownerId, feeEnvelopeId);
    return [
      (walletId: source.single.walletId, envelopeId: e, minor: -received),
      if (debited > received)
        (
          walletId: source.single.walletId,
          envelopeId: f,
          minor: -(debited - received),
        ),
      (walletId: destination.single.walletId, envelopeId: e, minor: received),
    ];
  }

  /// Enveloppe d'une dépense remboursée : celle de son mouvement. Position
  /// non affectée si la dépense est antérieure au registre ou si son
  /// enveloppe a été archivée depuis (l'argent n'est jamais rangé dans une
  /// enveloppe masquée ; l'utilisateur peut réaffecter).
  Future<String?> _envelopeOfOriginal(String ownerId, String original) async {
    final m = await _movementOf(original);
    if (m == null) return null;
    final envelopes = {for (final l in await _lines(m.id)) l.envelopeId};
    if (envelopes.length != 1 || envelopes.single == null) return null;
    return _activeOrNull(ownerId, envelopes.single);
  }

  /// Enveloppe qui a payé les frais de [original] : celle des frais d'un
  /// transfert peut différer de celle du montant.
  Future<String?> _feeEnvelopeOfOriginal(
    String ownerId,
    String original,
  ) async => switch (await ruleOf(ownerId, original)) {
    TransferRule(:final feeEnvelopeId) => _activeOrNull(ownerId, feeEnvelopeId),
    ToEnvelope(:final envelopeId) => _activeOrNull(ownerId, envelopeId),
    _ => null,
  };

  Future<String?> _activeOrNull(String ownerId, String? id) async {
    final e = id == null ? null : await envelope(ownerId, id);
    return e == null || e.archived ? null : e.id;
  }

  /// Enveloppe désignée (active, du propriétaire), ou Personal Usage.
  Future<String> _usableEnvelope(String ownerId, String? id) async {
    if (id == null) {
      final pu = await _personalUsage(ownerId);
      if (pu == null) {
        throw const BudgetException(BudgetErrorCode.envelopeNotFound);
      }
      return pu;
    }
    final e = await envelope(ownerId, id);
    if (e == null) {
      throw const BudgetException(BudgetErrorCode.envelopeNotFound);
    }
    if (e.archived) {
      throw const BudgetException(BudgetErrorCode.envelopeArchived);
    }
    return e.id;
  }

  /// Savings et ses sous-enveloppes (RM-018).
  Future<Set<String?>> _savingsFamily(String ownerId) async => {
    for (final r
        in await _db
            .customSelect(
              'SELECT id FROM envelopes WHERE owner_id = ? '
              "AND code IN ('SAVINGS', 'SAVINGS_SUB')",
              variables: [Variable(ownerId)],
            )
            .get())
      r.read<String>('id'),
  };

  Future<String?> _personalUsage(String ownerId) async =>
      (await _db
              .customSelect(
                'SELECT id FROM envelopes WHERE owner_id = ? '
                "AND code = 'PERSONAL_USAGE'",
                variables: [Variable(ownerId)],
              )
              .getSingleOrNull())
          ?.read<String>('id');

  /// Par portefeuille, la variation de son compte WALLET dans l'écriture.
  Future<List<_Delta>> _deltas(String ownerId, String transactionId) async {
    final rows = await _db
        .customSelect(
          'SELECT w.id AS wallet_id, w.currency, '
          "sum(CASE p.side WHEN 'DEBIT' THEN p.amount_minor "
          'ELSE -p.amount_minor END) AS delta '
          'FROM journal_entries e '
          'JOIN postings p ON p.entry_id = e.id '
          'JOIN wallets w ON w.account_id = p.account_id '
          'WHERE e.transaction_id = ? AND e.owner_id = ? '
          'GROUP BY w.id, w.currency HAVING delta <> 0 '
          'ORDER BY min(p.line_no)',
          variables: [Variable(transactionId), Variable(ownerId)],
        )
        .get();
    return [
      for (final r in rows)
        _Delta(
          r.read<String>('wallet_id'),
          Currency(r.read<String>('currency')),
          r.read<int>('delta'),
        ),
    ];
  }

  /// Fusionne les lignes de même position puis vérifie, portefeuille par
  /// portefeuille, l'égalité avec la variation comptable.
  static void _checkBalanced(List<_Line> lines, List<_Delta> deltas) {
    final byWallet = <String, int>{};
    for (final l in lines) {
      byWallet[l.walletId] = (byWallet[l.walletId] ?? 0) + l.minor;
    }
    final expected = {for (final d in deltas) d.walletId: d.minor};
    final wallets = {...byWallet.keys, ...expected.keys};
    for (final w in wallets) {
      if ((byWallet[w] ?? 0) != (expected[w] ?? 0)) {
        throw const BudgetException(BudgetErrorCode.inconsistent);
      }
    }
  }

  Future<void> _insertMovement({
    required String id,
    required String ownerId,
    String? transactionId,
    required String kind,
    String? policyId,
    String? reversalOf,
    String? note,
    String? derogationReason,
    required List<_Line> lines,
  }) async {
    // Fusion des lignes de même position ; les lignes nulles disparaissent.
    final merged = <(String, String?), int>{};
    for (final l in lines) {
      final k = (l.walletId, l.envelopeId);
      merged[k] = (merged[k] ?? 0) + l.minor;
    }
    merged.removeWhere((_, v) => v == 0);
    // Dérogation Savings (D-4) : sortie nette de la famille Savings par une
    // dépense, des frais, un transfert ou une réaffectation. Une
    // contre-passation, un remboursement ou une répartition n'en sont pas.
    var savingsOutflow = 0;
    if (const {'ENVELOPE', 'TRANSFER', 'REALLOCATION'}.contains(kind)) {
      final family = await _savingsFamily(ownerId);
      for (final MapEntry(key: (_, envelope), value: minor) in merged.entries) {
        if (family.contains(envelope)) savingsOutflow -= minor;
      }
    }
    final reason = derogationReason;
    if (savingsOutflow > 0) {
      if (reason == null || reason.trim().isEmpty) {
        throw const BudgetException(BudgetErrorCode.derogationRequired);
      }
      if (reason.runes.length > 280 || reason.length > 280) {
        throw const BudgetException(BudgetErrorCode.invalidReason);
      }
    }
    await _db.customStatement(
      'INSERT INTO budget_movements (id, owner_id, transaction_id, kind, '
      'policy_id, reversal_of, note, created_at) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
      [
        id,
        ownerId,
        transactionId,
        kind,
        policyId,
        reversalOf,
        note,
        _ms(_clock()),
      ],
    );
    var lineNo = 0;
    for (final MapEntry(key: (wallet, envelope), value: minor)
        in merged.entries) {
      await _db.customStatement(
        'INSERT INTO budget_lines (movement_id, line_no, owner_id, wallet_id, '
        'envelope_id, amount_minor) VALUES (?, ?, ?, ?, ?, ?)',
        [id, ++lineNo, ownerId, wallet, envelope, minor],
      );
    }
    if (savingsOutflow > 0) {
      await _db.customStatement(
        'INSERT INTO derogations (id, owner_id, movement_id, amount_minor, '
        'reason, created_at) VALUES (?, ?, ?, ?, ?, ?)',
        [_ids.newId(), ownerId, id, savingsOutflow, reason, _ms(_clock())],
      );
    }
  }

  Future<({String id, String ownerId, String kind})?> _movementOf(
    String transactionId,
  ) async {
    final r = await _db
        .customSelect(
          'SELECT id, owner_id, kind FROM budget_movements '
          'WHERE transaction_id = ?',
          variables: [Variable(transactionId)],
        )
        .getSingleOrNull();
    return r == null
        ? null
        : (
            id: r.read<String>('id'),
            ownerId: r.read<String>('owner_id'),
            kind: r.read<String>('kind'),
          );
  }

  Future<List<_Line>> _lines(String movementId) async => [
    for (final r
        in await _db
            .customSelect(
              'SELECT wallet_id, envelope_id, amount_minor FROM budget_lines '
              'WHERE movement_id = ? ORDER BY line_no',
              variables: [Variable(movementId)],
            )
            .get())
      (
        walletId: r.read<String>('wallet_id'),
        envelopeId: r.read<String?>('envelope_id'),
        minor: r.read<int>('amount_minor'),
      ),
  ];

  Future<List<_Line>> _alternativeLines(String incomeMovementId) async {
    final r = await _db
        .customSelect(
          'SELECT movement_id FROM allocation_alternatives '
          'WHERE income_movement_id = ?',
          variables: [Variable(incomeMovementId)],
        )
        .getSingleOrNull();
    return r == null ? const [] : _lines(r.read<String>('movement_id'));
  }

  /// Restes reportés après la dernière répartition de la politique.
  Future<Map<String, int>> _lastResiduals(String policyId) async {
    final rows = await _db
        .customSelect(
          'SELECT envelope_id, residual FROM allocation_residuals '
          'WHERE movement_id = (SELECT m.id FROM budget_movements m '
          'WHERE m.policy_id = ? AND EXISTS (SELECT 1 FROM '
          'allocation_residuals x WHERE x.movement_id = m.id) '
          'ORDER BY m.rowid DESC LIMIT 1)',
          variables: [Variable(policyId)],
        )
        .get();
    return {
      for (final r in rows)
        r.read<String>('envelope_id'): r.read<int>('residual'),
    };
  }

  // --- Lectures et commandes purement budgétaires -----------------------------

  Envelope _envelope(QueryRow r) => Envelope(
    id: r.read<String>('id'),
    code: EnvelopeCode.fromCode(r.read<String>('code')),
    label: r.read<String>('label'),
    sortOrder: r.read<int>('sort_order'),
    parentId: r.read<String?>('parent_id'),
    archived: r.read<int?>('archived_at') != null,
  );

  static const _envelopeSelect =
      'SELECT id, code, label, sort_order, parent_id, archived_at '
      'FROM envelopes ';

  @override
  Future<List<Envelope>> envelopes(String ownerId) async => [
    for (final r
        in await _db
            .customSelect(
              '$_envelopeSelect WHERE owner_id = ? '
              '''ORDER BY CASE WHEN parent_id IS NULL THEN sort_order
                  ELSE (SELECT p.sort_order FROM envelopes p
                        WHERE p.id = envelopes.parent_id) END,
                  parent_id IS NOT NULL, sort_order, id''',
              variables: [Variable(ownerId)],
            )
            .get())
      _envelope(r),
  ];

  @override
  Future<Envelope?> envelope(String ownerId, String envelopeId) async {
    final r = await _db
        .customSelect(
          '$_envelopeSelect WHERE owner_id = ? AND id = ?',
          variables: [Variable(ownerId), Variable(envelopeId)],
        )
        .getSingleOrNull();
    return r == null ? null : _envelope(r);
  }

  @override
  Future<AllocationPolicy?> activePolicy(String ownerId) async {
    final all = await _policies(ownerId, activeOnly: true);
    return all.isEmpty ? null : all.single;
  }

  @override
  Future<List<AllocationPolicy>> policies(String ownerId) =>
      _policies(ownerId, activeOnly: false);

  Future<List<AllocationPolicy>> _policies(
    String ownerId, {
    required bool activeOnly,
  }) async {
    final envelopesById = {for (final e in await envelopes(ownerId)) e.id: e};
    final out = <AllocationPolicy>[];
    for (final p
        in await _db
            .customSelect(
              'SELECT id, version, rounding, created_at FROM allocation_policies '
              'WHERE owner_id = ? '
              '${activeOnly ? 'AND superseded_at IS NULL ' : ''}'
              'ORDER BY version DESC',
              variables: [Variable(ownerId)],
            )
            .get()) {
      final id = p.read<String>('id');
      final rules = await _db
          .customSelect(
            'SELECT envelope_id, basis_points FROM allocation_rules '
            'WHERE policy_id = ? ORDER BY sort_rank',
            variables: [Variable(id)],
          )
          .get();
      out.add(
        AllocationPolicy(
          id: id,
          version: p.read<int>('version'),
          rounding: RoundingMode.fromCode(p.read<String>('rounding')),
          createdAt: _at(p.read<int>('created_at')),
          rules: [
            for (final r in rules)
              AllocationRule(
                envelopesById[r.read<String>('envelope_id')]!,
                r.read<int>('basis_points'),
              ),
          ],
        ),
      );
    }
    return out;
  }

  @override
  Future<List<PositionSum>> positions(String ownerId) async {
    // Sommes par paquets de lignes (ADR-069) additionnées en BigInt.
    final rows = await _db
        .customSelect(
          'SELECT wallet_id, envelope_id, sum(amount_minor) AS partial '
          'FROM budget_lines WHERE owner_id = ? '
          'GROUP BY wallet_id, envelope_id, rowid / 9000',
          variables: [Variable(ownerId)],
        )
        .get();
    final sums = <(String, String?), BigInt>{};
    for (final r in rows) {
      final k = (r.read<String>('wallet_id'), r.read<String?>('envelope_id'));
      sums[k] = (sums[k] ?? BigInt.zero) + BigInt.from(r.read<int>('partial'));
    }
    return [
      for (final MapEntry(key: (wallet, envelope), value: minor)
          in sums.entries)
        if (minor != BigInt.zero)
          (walletId: wallet, envelopeId: envelope, minor: minor),
    ];
  }

  @override
  Future<String> insertReallocation({
    required String ownerId,
    required String walletId,
    required String? fromEnvelopeId,
    required String? toEnvelopeId,
    required int amountMinor,
    String? note,
    String? derogationReason,
    required DateTime at,
  }) => _guard(() async {
    final id = _ids.newId();
    await _insertMovement(
      id: id,
      ownerId: ownerId,
      kind: 'REALLOCATION',
      note: note,
      derogationReason: derogationReason,
      lines: [
        (walletId: walletId, envelopeId: fromEnvelopeId, minor: -amountMinor),
        (walletId: walletId, envelopeId: toEnvelopeId, minor: amountMinor),
      ],
    );
    return id;
  });

  @override
  Future<String> insertMoves({
    required String ownerId,
    required List<EnvelopeMove> moves,
    required String note,
    String? derogationReason,
  }) => _guard(() async {
    final id = _ids.newId();
    await _insertMovement(
      id: id,
      ownerId: ownerId,
      kind: 'REALLOCATION',
      note: note,
      derogationReason: derogationReason,
      lines: [
        for (final m in moves) ...[
          (
            walletId: m.walletId,
            envelopeId: m.fromEnvelopeId,
            minor: -m.amountMinor,
          ),
          (
            walletId: m.walletId,
            envelopeId: m.toEnvelopeId,
            minor: m.amountMinor,
          ),
        ],
      ],
    );
    return id;
  });

  @override
  Future<IncomeAllocation?> incomeAllocation(
    String ownerId,
    String transactionId,
  ) async {
    final r = await _db
        .customSelect(
          'SELECT m.id, m.policy_id, '
          'EXISTS (SELECT 1 FROM allocation_alternatives a '
          '  WHERE a.income_movement_id = m.id) AS has_alternative, '
          'EXISTS (SELECT 1 FROM budget_movements r '
          '  WHERE r.reversal_of = m.id) AS cancelled '
          'FROM budget_movements m WHERE m.transaction_id = ? '
          "AND m.owner_id = ? AND m.kind = 'POLICY_ALLOCATION'",
          variables: [Variable(transactionId), Variable(ownerId)],
        )
        .getSingleOrNull();
    if (r == null) return null;
    final lines = await _lines(r.read<String>('id'));
    final rules = await _db
        .customSelect(
          'SELECT envelope_id, basis_points FROM allocation_rules '
          'WHERE policy_id = ? ORDER BY sort_rank',
          variables: [Variable(r.read<String>('policy_id'))],
        )
        .get();
    return IncomeAllocation(
      movementId: r.read<String>('id'),
      walletId: lines.first.walletId,
      shares: {
        for (final rule in rules)
          rule.read<String>('envelope_id'): lines
              .where((l) => l.envelopeId == rule.read<String>('envelope_id'))
              .fold(0, (t, l) => t + l.minor),
      },
      basisPoints: {
        for (final rule in rules)
          rule.read<String>('envelope_id'): rule.read<int>('basis_points'),
      },
      hasAlternative: r.read<int>('has_alternative') == 1,
      cancelled: r.read<int>('cancelled') == 1,
    );
  }

  @override
  Future<void> linkAlternative({
    required String ownerId,
    required String movementId,
    required String incomeMovementId,
  }) => _guard(
    () => _db.customStatement(
      'INSERT INTO allocation_alternatives (movement_id, owner_id, '
      'income_movement_id) VALUES (?, ?, ?)',
      [movementId, ownerId, incomeMovementId],
    ),
  );

  @override
  Future<String> insertPolicyVersion({
    required String ownerId,
    required RoundingMode rounding,
    required List<({String envelopeId, int basisPoints})> rules,
    required DateTime at,
  }) => _guard(() async {
    final now = _ms(at);
    final last = await _db
        .customSelect(
          'SELECT coalesce(max(version), 0) AS v FROM allocation_policies '
          'WHERE owner_id = ?',
          variables: [Variable(ownerId)],
        )
        .getSingle();
    await _db.customStatement(
      'UPDATE allocation_policies SET superseded_at = ? '
      'WHERE owner_id = ? AND superseded_at IS NULL',
      [now, ownerId],
    );
    return _insertPolicy(
      ownerId: ownerId,
      version: last.read<int>('v') + 1,
      rounding: rounding,
      rules: rules,
      now: now,
    );
  });

  @override
  Future<String> insertSubEnvelope({
    required String ownerId,
    required String label,
    required DateTime at,
  }) => _guard(() async {
    final savings = await _db
        .customSelect(
          "SELECT id FROM envelopes WHERE owner_id = ? AND code = 'SAVINGS'",
          variables: [Variable(ownerId)],
        )
        .getSingleOrNull();
    if (savings == null) {
      throw const BudgetException(BudgetErrorCode.envelopeNotFound);
    }
    final parent = savings.read<String>('id');
    final order = await _db
        .customSelect(
          'SELECT coalesce(max(sort_order), 0) + 1 AS o FROM envelopes '
          'WHERE parent_id = ?',
          variables: [Variable(parent)],
        )
        .getSingle();
    final id = _ids.newId();
    await _insertEnvelope(
      id,
      ownerId,
      EnvelopeCode.savingsSub,
      parent,
      label,
      order.read<int>('o'),
      _ms(at),
    );
    return id;
  });

  @override
  Future<void> renameEnvelope(String envelopeId, String label) => _guard(
    () => _db.customStatement('UPDATE envelopes SET label = ? WHERE id = ?', [
      label,
      envelopeId,
    ]),
  );

  @override
  Future<void> setArchived(String envelopeId, DateTime? at) => _guard(() async {
    // Même contrôle que le trigger, avec un message clair (ADR-095).
    final goal = await _db
        .customSelect(
          'SELECT 1 FROM goals g WHERE g.envelope_id = ? AND NOT EXISTS '
          '(SELECT 1 FROM goal_versions v WHERE v.goal_id = g.id '
          "AND v.status = 'CLOSED')",
          variables: [Variable(envelopeId)],
        )
        .getSingleOrNull();
    if (at != null && goal != null) {
      throw const BudgetException(BudgetErrorCode.goalOpen);
    }
    await _db.customStatement(
      'UPDATE envelopes SET archived_at = ? WHERE id = ?',
      [at == null ? null : _ms(at), envelopeId],
    );
  });

  // --- Reçus de commandes -------------------------------------------------------

  @override
  Future<({String command, String hash, String resultId})?> receipt(
    String ownerId,
    String key,
  ) async {
    final r = await _db
        .customSelect(
          'SELECT command, payload_hash, result_id FROM command_receipts '
          'WHERE owner_id = ? AND idempotency_key = ?',
          variables: [Variable(ownerId), Variable(key)],
        )
        .getSingleOrNull();
    return r == null
        ? null
        : (
            command: r.read<String>('command'),
            hash: r.read<String>('payload_hash'),
            resultId: r.read<String>('result_id'),
          );
  }

  @override
  Future<bool> claimReceipt({
    required String ownerId,
    required String key,
    required String command,
    required String hash,
    required String resultId,
    required DateTime at,
  }) async =>
      await _db.customUpdate(
        'INSERT INTO command_receipts (owner_id, idempotency_key, command, '
        'payload_hash, result_id, recorded_at) VALUES (?, ?, ?, ?, ?, ?) '
        'ON CONFLICT (owner_id, idempotency_key) DO NOTHING',
        variables: [
          Variable(ownerId),
          Variable(key),
          Variable(command),
          Variable(hash),
          Variable(resultId),
          Variable(_ms(at)),
        ],
        updateKind: UpdateKind.insert,
      ) ==
      1;

  /// Contrainte ou trigger SQLite : incohérence budgétaire, sans valeur.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on SqliteException {
      throw const BudgetException(BudgetErrorCode.inconsistent);
    } on DriftRemoteException catch (e) {
      // Base ouverte en arrière-plan : l'erreur SQLite arrive enveloppée.
      if (e.remoteCause is SqliteException) {
        throw const BudgetException(BudgetErrorCode.inconsistent);
      }
      rethrow;
    }
  }
}

final class _Delta {
  const _Delta(this.walletId, this.currency, this.minor);

  final String walletId;
  final Currency currency;
  final int minor;
}
