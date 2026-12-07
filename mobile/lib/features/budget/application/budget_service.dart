import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/core/money/allocation.dart'
    show totalBasisPoints;
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_error.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_ledger.dart';
import 'package:financial_assistant/features/accounting/domain/canonical_payload.dart';
import 'package:financial_assistant/features/budget/application/budget_command.dart';
import 'package:financial_assistant/features/budget/application/budget_repository.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';
import 'package:financial_assistant/features/wallets/domain/wallet_lookup.dart';

/// Enveloppes, positions et politique de répartition (V0.2 lot 1 :
/// US-042 à US-045, US-049, US-148 ; ADR-083).
///
/// Les mouvements issus des écritures sont écrits par les modules
/// portefeuilles et opérations via `BudgetRegister`, dans leur propre unité
/// de travail. Ce service porte les commandes purement budgétaires
/// (réaffectation, politique, sous-enveloppes) et la consultation.
final class BudgetService {
  BudgetService({
    required BudgetRepository repository,
    required this._ledger,
    required this._wallets,
    required UnitOfWork unitOfWork,
    DateTime Function()? clock,
  }) : _repo = repository,
       _uow = unitOfWork,
       _clock = clock ?? (() => DateTime.now().toUtc());

  final BudgetRepository _repo;
  final AccountingLedger _ledger;
  final WalletLookup _wallets;
  final UnitOfWork _uow;
  final DateTime Function() _clock;

  static const currency = Currency.xaf;
  static const maxLabelChars = 60;

  Future<List<Envelope>> envelopes(String ownerId) => _repo.envelopes(ownerId);

  Future<AllocationPolicy?> activePolicy(String ownerId) =>
      _repo.activePolicy(ownerId);

  Future<List<AllocationPolicy>> policies(String ownerId) =>
      _repo.policies(ownerId);

  // --- Consultation (US-045) ---------------------------------------------------

  /// Positions par enveloppe et par portefeuille, position non affectée,
  /// et contrôle : pour chaque portefeuille, somme des positions = solde
  /// comptable (ADR-026). Un écart est signalé, jamais corrigé en silence.
  Future<BudgetOverview> overview(String ownerId) async {
    final envelopes = await _repo.envelopes(ownerId);
    final sums = await _repo.positions(ownerId);
    MoneyAggregate agg(BigInt v) => MoneyAggregate(v, currency);
    final byEnvelope = <String?, Map<String, BigInt>>{};
    for (final p in sums) {
      final m = byEnvelope.putIfAbsent(p.envelopeId, () => {});
      m[p.walletId] = (m[p.walletId] ?? BigInt.zero) + p.minor;
    }
    final wallets = <String, Wallet>{};
    final walletIds = {for (final p in sums) p.walletId};
    for (final w in await _wallets.activeWallets(ownerId)) {
      wallets[w.id] = w;
      walletIds.add(w.id);
    }
    for (final id in walletIds) {
      wallets[id] ??= await _wallets.wallet(ownerId, id);
    }
    final inconsistent = <String>[];
    final balances = <String, MoneyAggregate>{};
    for (final id in walletIds) {
      final ledger = await _ledger.balanceOf(ownerId, wallets[id]!.accountId);
      balances[id] = agg(ledger.minor);
      final budget = sums
          .where((p) => p.walletId == id)
          .fold(BigInt.zero, (t, p) => t + p.minor);
      if (ledger.minor != budget) inconsistent.add(id);
    }
    EnvelopeBalance balance(Envelope e) {
      final m = byEnvelope[e.id] ?? const {};
      return EnvelopeBalance(
        e,
        agg(m.values.fold(BigInt.zero, (t, v) => t + v)),
        {for (final MapEntry(:key, :value) in m.entries) key: agg(value)},
      );
    }

    final unassigned = byEnvelope[null] ?? const {};
    return BudgetOverview(
      envelopes: [for (final e in envelopes) balance(e)],
      unassigned: {
        for (final MapEntry(:key, :value) in unassigned.entries)
          key: agg(value),
      },
      wallets: wallets,
      inconsistentWallets: inconsistent,
      balances: balances,
    );
  }

  // --- Réaffectation et initialisation (US-148) --------------------------------

  /// Déplace [amount] d'une position à une autre **dans le même
  /// portefeuille** ; `null` désigne la position non affectée. Mouvement
  /// purement budgétaire, lignes opposées (INV-008), aucun effet comptable.
  /// Une position peut devenir négative : le déficit est affiché, jamais
  /// compensé automatiquement (ADR-028).
  Future<String> reallocate({
    required String ownerId,
    required String idempotencyKey,
    required String walletId,
    required String? fromEnvelopeId,
    required String? toEnvelopeId,
    required Money amount,
    String? note,
    String? derogationReason,
  }) async {
    if (!amount.isPositive || amount.currency != currency) {
      throw const BudgetException(BudgetErrorCode.invalidAmount);
    }
    if (fromEnvelopeId == toEnvelopeId) {
      throw const BudgetException(BudgetErrorCode.sameEnvelope);
    }
    if (note != null && note.runes.length > 280) {
      throw const BudgetException(BudgetErrorCode.invalidAmount);
    }
    return _idempotent(
      ownerId,
      idempotencyKey,
      {
        'command': 'reallocate_budget',
        'version': '1',
        'owner_id': ownerId,
        'wallet_id': walletId,
        'from': fromEnvelopeId ?? '',
        'to': toEnvelopeId ?? '',
        'amount': amount.toDecimalString(),
        'note': CanonicalText(note ?? ''),
        'derogation_reason': ?(derogationReason == null
            ? null
            : CanonicalText(derogationReason)),
      },
      () async {
        final wallet = await _wallets.wallet(ownerId, walletId);
        if (wallet.archived) {
          throw const AccountingException(AccountingErrorCode.accountArchived);
        }
        if (fromEnvelopeId != null) await _envelope(ownerId, fromEnvelopeId);
        if (toEnvelopeId != null) {
          final to = await _envelope(ownerId, toEnvelopeId);
          if (to.archived) {
            throw const BudgetException(BudgetErrorCode.envelopeArchived);
          }
        }
        return _repo.insertReallocation(
          ownerId: ownerId,
          walletId: walletId,
          fromEnvelopeId: fromEnvelopeId,
          toEnvelopeId: toEnvelopeId,
          amountMinor: amount.minor,
          note: note,
          derogationReason: derogationReason,
          at: _clock(),
        );
      },
    );
  }

  // --- Politique (US-043, US-049, RM-020) --------------------------------------

  /// Nouvelle version de la politique : s'applique aux revenus enregistrés
  /// après elle ; les répartitions passées gardent leur version.
  /// [basisPoints] : une part par enveloppe principale, total 10 000.
  Future<String> changePolicy({
    required String ownerId,
    required String idempotencyKey,
    required Map<String, int> basisPoints,
    RoundingMode rounding = RoundingMode.largestRemainder,
  }) async {
    final total = basisPoints.values.fold<int>(0, (t, v) => t + v);
    if (total != totalBasisPoints ||
        basisPoints.values.any((v) => v < 0 || v > totalBasisPoints)) {
      throw const BudgetException(BudgetErrorCode.invalidPolicy);
    }
    final ordered = basisPoints.keys.toList()..sort();
    return _idempotent(
      ownerId,
      idempotencyKey,
      {
        'command': 'change_allocation_policy',
        'version': '1',
        'owner_id': ownerId,
        'rounding': rounding.code,
        'rules': [for (final k in ordered) '$k=${basisPoints[k]}'].join(','),
      },
      () async {
        final main = [
          for (final e in await _repo.envelopes(ownerId))
            if (e.isMain) e,
        ]..sort((a, b) => a.code.index.compareTo(b.code.index));
        if (main.length != EnvelopeCode.main.length ||
            basisPoints.length != main.length ||
            !main.every((e) => basisPoints.containsKey(e.id))) {
          throw const BudgetException(BudgetErrorCode.invalidPolicy);
        }
        return _repo.insertPolicyVersion(
          ownerId: ownerId,
          rounding: rounding,
          rules: [
            for (final e in main)
              (envelopeId: e.id, basisPoints: basisPoints[e.id]!),
          ],
          at: _clock(),
        );
      },
    );
  }

  // --- Enveloppes (US-042, RM-018) ---------------------------------------------

  Future<String> addSavingsSubEnvelope({
    required String ownerId,
    required String idempotencyKey,
    required String label,
  }) async {
    _checkLabel(label);
    return _idempotent(
      ownerId,
      idempotencyKey,
      {
        'command': 'add_savings_sub_envelope',
        'version': '1',
        'owner_id': ownerId,
        'label': CanonicalText(label),
      },
      () =>
          _repo.insertSubEnvelope(ownerId: ownerId, label: label, at: _clock()),
    );
  }

  Future<void> renameEnvelope({
    required String ownerId,
    required String idempotencyKey,
    required String envelopeId,
    required String label,
  }) async {
    _checkLabel(label);
    await _idempotent(
      ownerId,
      idempotencyKey,
      {
        'command': 'rename_envelope',
        'version': '1',
        'owner_id': ownerId,
        'envelope_id': envelopeId,
        'label': CanonicalText(label),
      },
      () async {
        await _envelope(ownerId, envelopeId);
        await _repo.renameEnvelope(envelopeId, label);
        return envelopeId;
      },
    );
  }

  /// Archivage d'une sous-enveloppe, seulement si toutes ses positions sont
  /// nulles : aucun montant n'est jamais masqué. Les enveloppes principales
  /// ne s'archivent pas.
  Future<void> archiveSubEnvelope({
    required String ownerId,
    required String idempotencyKey,
    required String envelopeId,
  }) => _idempotent(
    ownerId,
    idempotencyKey,
    {
      'command': 'archive_sub_envelope',
      'version': '1',
      'owner_id': ownerId,
      'envelope_id': envelopeId,
    },
    () async {
      final e = await _envelope(ownerId, envelopeId);
      if (e.isMain) {
        throw const BudgetException(BudgetErrorCode.envelopeArchived);
      }
      final nonZero = (await _repo.positions(ownerId))
          .any((p) => p.envelopeId == envelopeId);
      if (nonZero) {
        throw const BudgetException(BudgetErrorCode.envelopeNotEmpty);
      }
      if (!e.archived) await _repo.setArchived(envelopeId, _clock());
      return envelopeId;
    },
  );

  Future<void> reactivateSubEnvelope({
    required String ownerId,
    required String idempotencyKey,
    required String envelopeId,
  }) => _idempotent(
    ownerId,
    idempotencyKey,
    {
      'command': 'reactivate_sub_envelope',
      'version': '1',
      'owner_id': ownerId,
      'envelope_id': envelopeId,
    },
    () async {
      final e = await _envelope(ownerId, envelopeId);
      if (e.archived) await _repo.setArchived(envelopeId, null);
      return envelopeId;
    },
  );

  // --- Outils internes -----------------------------------------------------------

  void _checkLabel(String label) {
    if (label.trim().isEmpty ||
        label.runes.length > maxLabelChars ||
        label.contains('\n')) {
      throw const BudgetException(BudgetErrorCode.invalidLabel);
    }
  }

  Future<Envelope> _envelope(String ownerId, String id) async {
    final e = await _repo.envelope(ownerId, id);
    if (e == null) {
      throw const BudgetException(BudgetErrorCode.envelopeNotFound);
    }
    return e;
  }

  Future<String> _idempotent(
    String ownerId,
    String key,
    Map<String, Object> payload,
    Future<String> Function() action,
  ) => runBudgetCommand(
    receipts: _repo,
    ledger: _ledger,
    unitOfWork: _uow,
    clock: _clock,
    ownerId: ownerId,
    key: key,
    payload: payload,
    action: action,
  );
}

/// Solde d'une enveloppe : total et détail par portefeuille.
final class EnvelopeBalance {
  const EnvelopeBalance(this.envelope, this.total, this.byWallet);

  final Envelope envelope;
  final MoneyAggregate total;
  final Map<String, MoneyAggregate> byWallet;

  bool get isDeficit => total.isNegative;
}

final class BudgetOverview {
  const BudgetOverview({
    required this.envelopes,
    required this.unassigned,
    required this.wallets,
    required this.inconsistentWallets,
    this.balances = const {},
  });

  /// Solde comptable de chaque portefeuille ayant des positions ou actif.
  final Map<String, MoneyAggregate> balances;

  /// Trésorerie comptable : somme des soldes des portefeuilles (RM-022).
  MoneyAggregate get treasury => MoneyAggregate(
    balances.values.fold(BigInt.zero, (t, v) => t + v.minor),
    BudgetService.currency,
  );

  MoneyAggregate _sumOf(Set<EnvelopeCode> codes) => MoneyAggregate(
    envelopes
        .where((b) => codes.contains(b.envelope.code))
        .fold(BigInt.zero, (t, b) => t + b.total.minor),
    BudgetService.currency,
  );

  /// Disponible courant (RM-022, décision D-5 du 7 décembre 2026) :
  /// Personal Usage + Personal Help + Help, déficits compris. Savings
  /// (protégé, INV-038), Tithe (réservée) et le non affecté en sont exclus.
  MoneyAggregate get available => _sumOf(const {
    EnvelopeCode.personalUsage,
    EnvelopeCode.personalHelp,
    EnvelopeCode.help,
  });

  /// Dîme réservée jusqu'au versement (RM-024).
  MoneyAggregate get tithe => _sumOf(const {EnvelopeCode.tithe});

  /// Dans l'ordre d'affichage : principales, sous-enveloppes après Savings.
  final List<EnvelopeBalance> envelopes;

  /// Position non affectée par portefeuille (non nulle).
  final Map<String, MoneyAggregate> unassigned;

  final Map<String, Wallet> wallets;

  /// Portefeuilles dont la somme des positions diffère du solde comptable
  /// (ne doit jamais arriver ; signalé s'il arrive).
  final List<String> inconsistentWallets;

  MoneyAggregate get unassignedTotal => MoneyAggregate(
    unassigned.values.fold(BigInt.zero, (t, v) => t + v.minor),
    BudgetService.currency,
  );

  /// Savings au sens large : position propre + sous-enveloppes (RM-018).
  MoneyAggregate get savingsTotal {
    final savings = envelopes
        .firstWhere((b) => b.envelope.code == EnvelopeCode.savings)
        .envelope;
    return MoneyAggregate(
      envelopes
          .where(
            (b) =>
                b.envelope.id == savings.id ||
                b.envelope.parentId == savings.id,
          )
          .fold(BigInt.zero, (t, b) => t + b.total.minor),
      BudgetService.currency,
    );
  }
}
