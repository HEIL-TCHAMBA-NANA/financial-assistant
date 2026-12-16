import 'package:financial_assistant/core/commands/idempotent_command.dart';
import 'package:financial_assistant/core/commands/receipt_store.dart';
import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/core/time/civil_time_zone.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_error.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_ledger.dart';
import 'package:financial_assistant/features/accounting/domain/canonical_payload.dart';
import 'package:financial_assistant/features/accounting/domain/commands.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/purchases/domain/purchase.dart';
import 'package:financial_assistant/features/wallets/domain/text_rules.dart';
import 'package:financial_assistant/features/wallets/domain/wallet_error.dart';

typedef PurchaseContext = ({
  List<PurchaseEnvelope> envelopes,
  List<PurchaseCategory> categories,

  /// Enveloppe proposée d'office.
  String defaultEnvelopeId,
});

/// Budget et catégories, lus par la couche `app` dans leurs modules.
abstract interface class PurchaseContextSource {
  Future<PurchaseContext> context(String ownerId);
}

abstract interface class PurchaseRepository {
  Future<List<Purchase>> purchases(String ownerId);

  Future<String> insertIntent(String ownerId, DateTime at);

  Future<void> insertVersion(
    String ownerId,
    String intentId,
    PurchaseVersion version,
  );

  /// `null` : délais par défaut.
  Future<ReflectionDelays?> delays(String ownerId);

  Future<void> saveDelays(String ownerId, ReflectionDelays d, DateTime at);
}

/// Achats envisagés (V0.5 lot 2, ADR-098). N'écrit jamais dans les
/// registres comptable ou budgétaire (AC-090-01).
final class PurchaseService {
  PurchaseService({
    required this._repo,
    required this._context,
    required this._receipts,
    required this._ledger,
    required UnitOfWork unitOfWork,
    DateTime Function()? clock,
  }) : _uow = unitOfWork,
       _clock = clock ?? (() => DateTime.now().toUtc());

  final PurchaseRepository _repo;
  final PurchaseContextSource _context;
  final ReceiptStore _receipts;
  final AccountingLedger _ledger;
  final UnitOfWork _uow;
  final DateTime Function() _clock;

  static const _zone = CivilTimeZone.africaDouala;

  CivilDay _today() => CivilDay.parse(_zone.dateOf(_clock()));

  static Never _refuse(PurchaseErrorCode code) => throw PurchaseException(code);

  Future<ReflectionDelays> delays(String ownerId) async =>
      await _repo.delays(ownerId) ?? ReflectionDelays.standard;

  Future<PurchaseReport> report(String ownerId) async {
    final c = await _context.context(ownerId);
    final all = await _repo.purchases(ownerId);
    final now = _clock();
    final envelopes = {for (final e in c.envelopes) e.id: e};
    final essentials = {
      for (final k in c.categories)
        if (k.essential) k.id,
    };
    int byPriority(Purchase a, Purchase b) {
      final p = a.details.priority.rank - b.details.priority.rank;
      if (p != 0) return p;
      final t = a.createdAt.compareTo(b.createdAt);
      return t != 0 ? t : a.id.compareTo(b.id);
    }

    return PurchaseReport(
      today: _today(),
      now: now,
      context: c,
      open: all.where((p) => p.isOpen).toList()..sort(byPriority),
      decided: all.where((p) => !p.isOpen).toList()
        ..sort((a, b) => b.current.at.compareTo(a.current.at)),
      evaluations: {
        for (final p in all)
          if (p.isOpen)
            if (envelopes[p.details.envelopeId] case final e?)
              p.id: PurchaseEvaluation(
                details: p.details,
                envelope: e,
                essential: essentials.contains(p.details.categoryId),
                waitUntil: p.current.waitUntil,
                now: now,
              ),
      },
    );
  }

  Future<String> create({
    required String ownerId,
    required String idempotencyKey,
    required PurchaseDetails details,
  }) => _run(
    ownerId,
    idempotencyKey,
    'create_purchase_intent',
    _payload(details),
    () async {
      final at = _clock();
      final wait = await _check(ownerId, details, at);
      final id = await _repo.insertIntent(ownerId, at);
      await _repo.insertVersion(
        ownerId,
        id,
        PurchaseVersion(
          version: 1,
          status: PurchaseStatus.open,
          details: details,
          at: at,
          waitUntil: wait,
        ),
      );
      return id;
    },
  );

  /// Modifie l'intention ; un report garde sa date.
  Future<void> update({
    required String ownerId,
    required String idempotencyKey,
    required String purchaseId,
    required PurchaseDetails details,
  }) => _run(
    ownerId,
    idempotencyKey,
    'update_purchase_intent',
    {'purchase_id': purchaseId, ..._payload(details)},
    () async {
      final p = await _open(ownerId, purchaseId);
      final wait = await _check(ownerId, details, p.createdAt);
      await _next(
        ownerId,
        p,
        p.status,
        details,
        waitUntil: wait,
        remindOn: p.current.remindOn,
      );
      return purchaseId;
    },
  );

  /// Achète ou abandonne : décision définitive, sans aucune dépense
  /// enregistrée (AC-095-01). Permis avant la fin du délai (EF-100).
  Future<void> decide({
    required String ownerId,
    required String idempotencyKey,
    required String purchaseId,
    required bool buy,
  }) => _run(
    ownerId,
    idempotencyKey,
    'decide_purchase_intent',
    {'purchase_id': purchaseId, 'decision': buy ? 'CONFIRMED' : 'ABANDONED'},
    () async {
      final p = await _open(ownerId, purchaseId);
      await _next(
        ownerId,
        p,
        buy ? PurchaseStatus.confirmed : PurchaseStatus.abandoned,
        p.details,
        waitUntil: p.current.waitUntil,
      );
      return purchaseId;
    },
  );

  Future<void> postpone({
    required String ownerId,
    required String idempotencyKey,
    required String purchaseId,
    required CivilDay until,
  }) => _run(
    ownerId,
    idempotencyKey,
    'postpone_purchase_intent',
    {'purchase_id': purchaseId, 'until': '$until'},
    () async {
      final p = await _open(ownerId, purchaseId);
      final today = _today();
      if (until <= today || until > today.addDays(365)) {
        _refuse(PurchaseErrorCode.invalidDate);
      }
      await _next(
        ownerId,
        p,
        PurchaseStatus.postponed,
        p.details,
        waitUntil: p.current.waitUntil,
        remindOn: until,
      );
      return purchaseId;
    },
  );

  /// S'applique aux achats saisis ou modifiés ensuite.
  Future<void> saveDelays(String ownerId, ReflectionDelays d) async {
    if (!d.valid || d.large.from > Money.maxAbsMinor) {
      _refuse(PurchaseErrorCode.invalidDelays);
    }
    await _repo.saveDelays(ownerId, d, _clock());
  }

  // --- Outils internes -----------------------------------------------------

  Future<Purchase> _open(String ownerId, String id) async {
    final p = (await _repo.purchases(ownerId))
        .where((p) => p.id == id)
        .firstOrNull;
    if (p == null) _refuse(PurchaseErrorCode.notFound);
    if (!p.isOpen) _refuse(PurchaseErrorCode.closed);
    return p;
  }

  /// Vérifie la saisie et rend la fin du délai compté depuis [since].
  Future<DateTime?> _check(
    String ownerId,
    PurchaseDetails d,
    DateTime since,
  ) async {
    try {
      checkLabel(d.label);
    } on WalletException {
      _refuse(PurchaseErrorCode.invalidLabel);
    }
    if (d.amountMinor < 1 || d.amountMinor > Money.maxAbsMinor) {
      _refuse(PurchaseErrorCode.invalidAmount);
    }
    final c = await _context.context(ownerId);
    if (!c.envelopes.any((e) => e.id == d.envelopeId)) {
      _refuse(PurchaseErrorCode.envelopeNotFound);
    }
    final category = c.categories
        .where((k) => k.id == d.categoryId)
        .firstOrNull;
    if (d.categoryId != null && category == null) {
      _refuse(PurchaseErrorCode.categoryNotFound);
    }
    return (await delays(ownerId))
        .waitUntil(since, d, essential: category?.essential ?? false);
  }

  Future<void> _next(
    String ownerId,
    Purchase p,
    PurchaseStatus status,
    PurchaseDetails details, {
    required DateTime? waitUntil,
    CivilDay? remindOn,
  }) => _repo.insertVersion(
    ownerId,
    p.id,
    PurchaseVersion(
      version: p.current.version + 1,
      status: status,
      details: details,
      at: _clock(),
      waitUntil: waitUntil,
      remindOn: remindOn,
    ),
  );

  static Map<String, Object> _payload(PurchaseDetails d) => {
    'label': CanonicalText(d.label),
    'amount': '${d.amountMinor}',
    'envelope_id': d.envelopeId,
    'category_id': d.categoryId ?? '',
    'priority': '${d.priority.rank}',
    'urgent': d.urgent ? '1' : '0',
  };

  Future<String> _run(
    String ownerId,
    String key,
    String command,
    Map<String, Object> payload,
    Future<String> Function() action,
  ) async {
    if (!idempotencyKeyPattern.hasMatch(key)) {
      throw const AccountingException(
        AccountingErrorCode.invalidIdempotencyKey,
      );
    }
    return runWithReceipt(
      receipts: _receipts,
      unitOfWork: _uow,
      clock: _clock,
      ownerId: ownerId,
      key: key,
      command: command,
      hash: payloadHash({
        'command': command,
        'version': '1',
        'owner_id': ownerId,
        ...payload,
      }),
      keyTaken: () async =>
          await _ledger.findByIdempotencyKey(ownerId, key) != null,
      conflict: const PurchaseException(PurchaseErrorCode.idempotencyConflict),
      action: action,
    );
  }
}

final class PurchaseReport {
  const PurchaseReport({
    required this.today,
    required this.now,
    required this.context,
    required this.open,
    required this.decided,
    required this.evaluations,
  });

  final CivilDay today;
  final DateTime now;
  final PurchaseContext context;

  /// À décider, par priorité puis ancienneté ; reportés compris.
  final List<Purchase> open;

  /// Les plus récents d'abord.
  final List<Purchase> decided;

  /// Par achat à décider ; absente si l'enveloppe a été archivée.
  final Map<String, PurchaseEvaluation> evaluations;

  BigInt get openTotal =>
      open.fold(BigInt.zero, (t, p) => t + BigInt.from(p.details.amountMinor));

  Purchase? purchase(String id) =>
      [...open, ...decided].where((p) => p.id == id).firstOrNull;

  /// Délai terminé ou date de report atteinte : à décider maintenant. Un
  /// achat sans délai n'a pas besoin de rappel.
  bool ready(Purchase p) => switch (p.status) {
    PurchaseStatus.postponed => p.current.remindOn! <= today,
    PurchaseStatus.open =>
      p.current.waitUntil != null && !now.isBefore(p.current.waitUntil!),
    _ => false,
  };
}
