import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ids/id_generator.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/accounting/domain/account.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_error.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_ledger.dart';
import 'package:financial_assistant/features/accounting/domain/canonical_payload.dart';
import 'package:financial_assistant/features/accounting/domain/commands.dart';
import 'package:financial_assistant/features/accounting/domain/transaction_kind.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';
import 'package:financial_assistant/features/wallets/application/wallet_repository.dart';
import 'package:financial_assistant/features/wallets/domain/text_rules.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';
import 'package:financial_assistant/features/wallets/domain/wallet_error.dart';
import 'package:financial_assistant/features/wallets/domain/wallet_lookup.dart';

/// Service des portefeuilles (US-023 à US-031, ADR-072 à ADR-075).
///
/// Délègue au registre comptable tout ce qu'il fournit déjà : écritures,
/// idempotence des écritures, soldes, archivage des comptes,
/// contre-passations. Chaque commande s'exécute dans une unité de travail :
/// les écritures du registre et les données du module sont validées
/// ensemble ou pas du tout, registre budgétaire compris (INV-014).
final class WalletService implements WalletLookup, OwnerSession {
  WalletService({
    required this._ledger,
    required this._budget,
    required WalletRepository repository,
    required UnitOfWork unitOfWork,
    this._ids = const SecureUuidGenerator(),
    DateTime Function()? clock,
  }) : _repo = repository,
       _uow = unitOfWork,
       _clock = clock ?? (() => DateTime.now().toUtc());

  final AccountingLedger _ledger;
  final BudgetRegister _budget;
  final WalletRepository _repo;
  final UnitOfWork _uow;
  final IdGenerator _ids;
  final DateTime Function() _clock;

  static const currency = Currency.xaf;

  // --- Démarrage ------------------------------------------------------------

  /// Propriétaire local et comptes génériques XAF, créés à la première
  /// ouverture ; idempotent.
  @override
  Future<String> bootstrap() => _uow.run(() async {
    final owner = await _ledger.findSoleOwner() ?? await _ledger.createOwner();
    await _ledger.ensureGenericAccounts(owner, currency);
    await _budget.ensureDefaults(owner);
    return owner;
  });

  // --- US-023 / US-024 : création et ouverture -------------------------------

  /// Crée un portefeuille (et son compte WALLET) ; avec un solde d'ouverture
  /// strictement positif, l'écriture d'ouverture est passée dans la même
  /// transaction. Un solde nul ne crée aucune écriture.
  Future<Wallet> createWallet({
    required String ownerId,
    required String idempotencyKey,
    required String label,
    required WalletType type,
    required DateTime occurredAt,
    Money? opening,
  }) async {
    checkLabel(label);
    final openingMinor = opening?.minor ?? 0;
    if (opening != null && opening.currency != currency) {
      throw const WalletException(WalletErrorCode.currencyMismatch);
    }
    if (openingMinor < 0) {
      throw const WalletException(WalletErrorCode.openingNegativeForbidden);
    }
    final payload = <String, Object>{
      'command': 'create_wallet',
      'version': '1',
      'owner_id': ownerId,
      'label': CanonicalText(label),
      'type': type.code,
      'currency': currency.code,
      'opening': '$openingMinor',
      'occurred_at_ms': '${occurredAt.toUtc().millisecondsSinceEpoch}',
    };
    final id = await _idempotent(ownerId, idempotencyKey, payload, () async {
      final account = await _ledger.openAccount(
        ownerId: ownerId,
        function: AccountFunction.wallet,
        currency: currency,
      );
      final wallet = Wallet(
        id: _ids.newId(),
        ownerId: ownerId,
        accountId: account.id,
        label: label,
        type: type,
        currency: currency,
      );
      await _repo.insertWallet(wallet, _clock());
      if (openingMinor > 0) {
        await _postOpening(
          wallet,
          opening!,
          'opening:${wallet.id}',
          occurredAt,
        );
      }
      return wallet.id;
    });
    return (await _repo.wallet(ownerId, id))!;
  }

  /// Ouverture d'un portefeuille créé à solde nul, ou après correction.
  Future<CommandResult> recordOpening({
    required String ownerId,
    required String idempotencyKey,
    required String walletId,
    required Money amount,
    required DateTime occurredAt,
  }) => _ledgerCommand(ownerId, idempotencyKey, (replay) async {
    final wallet = await _wallet(ownerId, walletId);
    if (amount.isNegative) {
      throw const WalletException(WalletErrorCode.openingNegativeForbidden);
    }
    if (amount.isZero) {
      throw const WalletException(WalletErrorCode.invalidAmount);
    }
    if (!replay) {
      _requireActive(wallet);
      if (await _activeOpening(wallet) != null) {
        throw const WalletException(WalletErrorCode.openingAlreadyExists);
      }
    }
    return _postOpening(wallet, amount, idempotencyKey, occurredAt);
  });

  /// Correction d'une ouverture validée : contre-passation traçable ; une
  /// nouvelle ouverture peut ensuite être enregistrée.
  Future<CommandResult> reverseOpening({
    required String ownerId,
    required String idempotencyKey,
    required String walletId,
    required DateTime occurredAt,
  }) => _ledgerCommand(ownerId, idempotencyKey, (replay) async {
    if (replay) {
      // La cible n'est plus active (déjà contre-passée) : on renvoie le
      // résultat original enregistré sous cette clé.
      return (await _ledger.findByIdempotencyKey(ownerId, idempotencyKey))!;
    }
    final wallet = await _activeWallet(ownerId, walletId);
    final opening = await _activeOpening(wallet);
    if (opening == null) {
      throw const WalletException(WalletErrorCode.noActiveOpening);
    }
    final reversal = await _ledger.reverse(
      ReverseTransactionCommand(
        ownerId: ownerId,
        idempotencyKey: idempotencyKey,
        transactionId: opening,
        occurredAt: occurredAt,
      ),
    );
    await _budget.recordReversal(
      ownerId: ownerId,
      reversalTransactionId: reversal.transactionId,
      originalTransactionId: opening,
    );
    return reversal;
  });

  Future<CommandResult> _postOpening(
    Wallet wallet,
    Money amount,
    String key,
    DateTime occurredAt,
  ) async {
    final equity = await _generic(
      wallet.ownerId,
      AccountFunction.openingEquity,
    );
    // Ouverture : position non affectée (ADR-027), répartie ensuite par
    // l'utilisateur (US-148).
    return _withBudget(
      wallet.ownerId,
      const Unassigned(),
      _ledger.post(
        PostEntryCommand(
          ownerId: wallet.ownerId,
          idempotencyKey: key,
          occurredAt: occurredAt,
          currency: currency,
          kind: TransactionKind.openingBalance,
          lines: [
            PostingLine(
              accountId: wallet.accountId,
              side: PostingSide.debit,
              amount: amount,
            ),
            PostingLine(
              accountId: equity,
              side: PostingSide.credit,
              amount: amount,
            ),
          ],
        ),
      ),
    );
  }

  Future<String?> _activeOpening(Wallet wallet) async {
    final history = await _ledger.history(wallet.ownerId, wallet.accountId);
    for (final item in history) {
      if (item.kind == TransactionKind.openingBalance &&
          item.status == 'POSTED') {
        return item.transactionId;
      }
    }
    return null;
  }

  // --- US-027 / US-028 : transferts et frais ---------------------------------

  /// Transfert entre deux portefeuilles, en une seule écriture : la source
  /// est créditée du montant débité, la destination débitée du montant
  /// reçu, FEES débité des frais (débité = reçu + frais).
  Future<CommandResult> transfer({
    required String ownerId,
    required String idempotencyKey,
    required String sourceWalletId,
    required String destinationWalletId,
    required Money amount,
    Money? fee,
    required DateTime occurredAt,
    TransferFeeMode feeMode = TransferFeeMode.addedAtSource,
    bool confirmNegativeBalance = false,
    String? envelopeId,
    String? feeEnvelopeId,
    String? derogationReason,
  }) => _ledgerCommand(ownerId, idempotencyKey, (replay) async {
    if (sourceWalletId == destinationWalletId) {
      throw const WalletException(WalletErrorCode.sameWallet);
    }
    final source = await _wallet(ownerId, sourceWalletId);
    final destination = await _wallet(ownerId, destinationWalletId);
    if (!replay) {
      _requireActive(source);
      _requireActive(destination);
    }
    if (source.currency != destination.currency ||
        amount.currency != source.currency ||
        (fee != null && fee.currency != source.currency)) {
      throw const WalletException(WalletErrorCode.currencyMismatch);
    }
    final feeMinor = fee?.minor ?? 0;
    if (!amount.isPositive || feeMinor < 0) {
      throw const WalletException(WalletErrorCode.invalidAmount);
    }
    final (debited, received) = switch (feeMode) {
      TransferFeeMode.addedAtSource => (amount.minor + feeMinor, amount.minor),
      TransferFeeMode.deductedAtDestination => (
        amount.minor,
        amount.minor - feeMinor,
      ),
    };
    if (received <= 0) {
      throw const WalletException(WalletErrorCode.invalidAmount);
    }
    final debitedMoney = Money(debited, currency);
    if (!replay) {
      await _checkNegative(source, debitedMoney, confirmNegativeBalance);
    }
    final fees = await _generic(ownerId, AccountFunction.fees);
    final rule = TransferRule(
      envelopeId: envelopeId,
      feeEnvelopeId: feeEnvelopeId,
    );
    return _withBudget(
      ownerId,
      rule,
      derogationReason: derogationReason,
      _ledger.post(
        PostEntryCommand(
          ownerId: ownerId,
          idempotencyKey: idempotencyKey,
          occurredAt: occurredAt,
          currency: currency,
          kind: TransactionKind.transfer,
          lines: [
            PostingLine(
              accountId: source.accountId,
              side: PostingSide.credit,
              amount: debitedMoney,
            ),
            PostingLine(
              accountId: destination.accountId,
              side: PostingSide.debit,
              amount: Money(received, currency),
            ),
            if (feeMinor > 0)
              PostingLine(
                accountId: fees,
                side: PostingSide.debit,
                amount: Money(feeMinor, currency),
              ),
          ],
        ),
      ),
    );
  });

  /// Frais isolés (tenue de compte, retrait…) : seule charge, FEES.
  Future<CommandResult> recordFee({
    required String ownerId,
    required String idempotencyKey,
    required String walletId,
    required Money fee,
    required DateTime occurredAt,
    bool confirmNegativeBalance = false,
    String? envelopeId,
    String? derogationReason,
  }) => _ledgerCommand(ownerId, idempotencyKey, (replay) async {
    final wallet = await _wallet(ownerId, walletId);
    if (!fee.isPositive || fee.currency != currency) {
      throw const WalletException(WalletErrorCode.invalidAmount);
    }
    if (!replay) {
      _requireActive(wallet);
      await _checkNegative(wallet, fee, confirmNegativeBalance);
    }
    final fees = await _generic(ownerId, AccountFunction.fees);
    return _withBudget(
      ownerId,
      ToEnvelope(envelopeId),
      derogationReason: derogationReason,
      _ledger.post(
        PostEntryCommand(
          ownerId: ownerId,
          idempotencyKey: idempotencyKey,
          occurredAt: occurredAt,
          currency: currency,
          kind: TransactionKind.fee,
          lines: [
            PostingLine(accountId: fees, side: PostingSide.debit, amount: fee),
            PostingLine(
              accountId: wallet.accountId,
              side: PostingSide.credit,
              amount: fee,
            ),
          ],
        ),
      ),
    );
  });

  /// Une sortie réelle n'est jamais bloquée : si elle rend un portefeuille
  /// NON_NEGATIVE négatif, une confirmation explicite est exigée, puis
  /// l'alerte de rapprochement apparaît (ADR-051, ADR-072).
  Future<void> _checkNegative(
    Wallet wallet,
    Money outflow,
    bool confirmed,
  ) async {
    final balance = await _ledger.balanceOf(wallet.ownerId, wallet.accountId);
    final after = balance - MoneyAggregate.of(outflow);
    if (after.isNegative && !confirmed) {
      throw const WalletException(
        WalletErrorCode.negativeBalanceConfirmationRequired,
      );
    }
  }

  // --- US-029 / US-030 : rapprochement ----------------------------------------

  /// Contrôle du solde réel : aucun effet comptable (US-029).
  Future<Reconciliation> checkBalance({
    required String ownerId,
    required String idempotencyKey,
    required String walletId,
    required Money observed,
  }) async {
    if (observed.isNegative || observed.currency != currency) {
      throw const WalletException(WalletErrorCode.invalidAmount);
    }
    final payload = <String, Object>{
      'command': 'check_wallet_balance',
      'version': '1',
      'owner_id': ownerId,
      'wallet_id': walletId,
      'observed': observed.toDecimalString(),
    };
    final id = await _idempotent(ownerId, idempotencyKey, payload, () async {
      final wallet = await _activeWallet(ownerId, walletId);
      final expected = await _ledger.operationalBalanceOf(
        ownerId,
        wallet.accountId,
      );
      final r = Reconciliation(
        id: _ids.newId(),
        walletId: walletId,
        observed: observed,
        expected: expected,
        ledgerMarker: await _ledger.activityMarker(ownerId, wallet.accountId),
        checkedAt: _clock(),
        status: observed == expected
            ? ReconciliationStatus.matched
            : ReconciliationStatus.difference,
      );
      await _repo.insertReconciliation(ownerId, r);
      return r.id;
    });
    return (await _repo.reconciliation(ownerId, id))!;
  }

  /// Ajustement d'un écart (US-030), uniquement sur demande explicite :
  /// cause recherchée, confirmation et motif obligatoires. Refusé si une
  /// écriture a touché le portefeuille depuis le contrôle, même à solde
  /// final identique. Vérification de fraîcheur et ajustement sont dans la
  /// même transaction.
  Future<Reconciliation> adjustBalance({
    required String ownerId,
    required String idempotencyKey,
    required String reconciliationId,
    required AdjustmentReason reason,
    required bool causeReviewed,
    required bool confirmed,
    String? note,
  }) async {
    checkNote(note);
    final payload = <String, Object>{
      'command': 'adjust_wallet_balance',
      'version': '1',
      'owner_id': ownerId,
      'reconciliation_id': reconciliationId,
      'reason': reason.code,
      'note': CanonicalText(note ?? ''),
    };
    final id = await _idempotent(ownerId, idempotencyKey, payload, () async {
      if (!causeReviewed) {
        throw const WalletException(WalletErrorCode.causeReviewRequired);
      }
      if (!confirmed) {
        throw const WalletException(WalletErrorCode.adjustmentNotConfirmed);
      }
      final r = await _repo.reconciliation(ownerId, reconciliationId);
      if (r == null) {
        throw const WalletException(WalletErrorCode.reconciliationNotFound);
      }
      if (r.status != ReconciliationStatus.difference) {
        throw const WalletException(
          WalletErrorCode.reconciliationNotAdjustable,
        );
      }
      final wallet = await _activeWallet(ownerId, r.walletId);
      final marker = await _ledger.activityMarker(ownerId, wallet.accountId);
      if (marker != r.ledgerMarker) {
        throw const WalletException(WalletErrorCode.staleReconciliation);
      }
      final gain = r.observed > r.expected;
      final amount = Money(
        (r.observed.minor - r.expected.minor).abs(),
        currency,
      );
      final counterpart = await _generic(
        ownerId,
        gain
            ? AccountFunction.reconciliationGain
            : AccountFunction.reconciliationLoss,
      );
      final posted = await _ledger.post(
        PostEntryCommand(
          ownerId: ownerId,
          idempotencyKey: 'adjust:${r.id}',
          occurredAt: _clock(),
          currency: currency,
          kind: TransactionKind.reconciliationAdjustment,
          lines: [
            PostingLine(
              accountId: gain ? wallet.accountId : counterpart,
              side: PostingSide.debit,
              amount: amount,
            ),
            PostingLine(
              accountId: gain ? counterpart : wallet.accountId,
              side: PostingSide.credit,
              amount: amount,
            ),
          ],
        ),
      );
      // Écart de rapprochement : position non affectée (H-5).
      await _budget.recordTransaction(
        ownerId: ownerId,
        transactionId: posted.transactionId,
        rule: const Unassigned(),
      );
      await _repo.markAdjusted(
        reconciliationId: r.id,
        transactionId: posted.transactionId,
        reason: reason,
        note: note,
        at: _clock(),
      );
      return r.id;
    });
    return (await _repo.reconciliation(ownerId, id))!;
  }

  // --- US-031 : archivage et réactivation -------------------------------------

  /// Archivage à solde nul uniquement ; instruments désactivés ; trace.
  Future<void> archiveWallet({
    required String ownerId,
    required String idempotencyKey,
    required String walletId,
  }) => _idempotent(
    ownerId,
    idempotencyKey,
    {
      'command': 'archive_wallet',
      'version': '1',
      'owner_id': ownerId,
      'wallet_id': walletId,
    },
    () async {
      final wallet = await _activeWallet(ownerId, walletId);
      final balance = await _ledger.balanceOf(ownerId, wallet.accountId);
      if (!balance.isZero) {
        throw const WalletException(WalletErrorCode.balanceNotZero);
      }
      final now = _clock();
      await _ledger.archiveAccount(ownerId, wallet.accountId);
      for (final i in await _repo.instruments(walletId)) {
        if (i.active) await _repo.deactivateInstrument(i.id, now);
      }
      await _repo.insertStatusEvent(
        ownerId,
        walletId,
        WalletStatusAction.archived,
        now,
      );
      return walletId;
    },
  );

  /// Réactivation explicite et tracée ; les instruments restent désactivés.
  Future<void> reactivateWallet({
    required String ownerId,
    required String idempotencyKey,
    required String walletId,
  }) => _idempotent(
    ownerId,
    idempotencyKey,
    {
      'command': 'reactivate_wallet',
      'version': '1',
      'owner_id': ownerId,
      'wallet_id': walletId,
    },
    () async {
      final wallet = await _wallet(ownerId, walletId);
      if (!wallet.archived) {
        throw const WalletException(WalletErrorCode.walletNotArchived);
      }
      await _ledger.reactivateAccount(ownerId, wallet.accountId);
      await _repo.insertStatusEvent(
        ownerId,
        walletId,
        WalletStatusAction.reactivated,
        _clock(),
      );
      return walletId;
    },
  );

  // --- MNT-002 : renommage tracé ---------------------------------------------

  /// Change le libellé d'un portefeuille actif. Aucun effet comptable :
  /// écritures, soldes et enveloppes inchangés ; l'ancien libellé reste
  /// dans l'historique.
  Future<void> renameWallet({
    required String ownerId,
    required String idempotencyKey,
    required String walletId,
    required String label,
  }) async {
    checkLabel(label);
    await _idempotent(
      ownerId,
      idempotencyKey,
      {
        'command': 'rename_wallet',
        'version': '1',
        'owner_id': ownerId,
        'wallet_id': walletId,
        'label': CanonicalText(label),
      },
      () async {
        final wallet = await _activeWallet(ownerId, walletId);
        if (wallet.label == label) {
          throw const WalletException(WalletErrorCode.labelUnchanged);
        }
        await _repo.renameWallet(
          ownerId,
          walletId,
          wallet.label,
          label,
          _clock(),
        );
        return walletId;
      },
    );
  }

  Future<List<WalletLabelChange>> labelChanges(String walletId) =>
      _repo.labelChanges(walletId);

  // --- Instruments d'accès -----------------------------------------------------

  Future<AccessInstrument> addInstrument({
    required String ownerId,
    required String idempotencyKey,
    required String walletId,
    required InstrumentKind kind,
    required String label,
  }) async {
    checkLabel(label);
    final id = await _idempotent(
      ownerId,
      idempotencyKey,
      {
        'command': 'add_access_instrument',
        'version': '1',
        'owner_id': ownerId,
        'wallet_id': walletId,
        'kind': kind.code,
        'label': CanonicalText(label),
      },
      () async {
        await _activeWallet(ownerId, walletId);
        final instrument = AccessInstrument(
          id: _ids.newId(),
          walletId: walletId,
          kind: kind,
          label: label,
          active: true,
          createdAt: _clock(),
        );
        await _repo.insertInstrument(ownerId, instrument);
        return instrument.id;
      },
    );
    return (await _repo.instrument(ownerId, id))!;
  }

  Future<void> deactivateInstrument({
    required String ownerId,
    required String idempotencyKey,
    required String instrumentId,
  }) => _idempotent(
    ownerId,
    idempotencyKey,
    {
      'command': 'deactivate_access_instrument',
      'version': '1',
      'owner_id': ownerId,
      'instrument_id': instrumentId,
    },
    () async {
      final i = await _repo.instrument(ownerId, instrumentId);
      if (i == null) {
        throw const WalletException(WalletErrorCode.instrumentNotFound);
      }
      if (!i.active) {
        throw const WalletException(WalletErrorCode.instrumentNotActive);
      }
      await _repo.deactivateInstrument(instrumentId, _clock());
      return instrumentId;
    },
  );

  // --- US-025 / US-026 : consultation -----------------------------------------

  /// Portefeuilles (actifs ou archivés) avec leur solde dérivé.
  Future<List<WalletSummary>> walletSummaries(
    String ownerId, {
    bool archived = false,
  }) async {
    final out = <WalletSummary>[];
    for (final w in await _repo.wallets(ownerId)) {
      if (w.archived != archived) continue;
      out.add(
        WalletSummary(
          w,
          await _ledger.operationalBalanceOf(ownerId, w.accountId),
        ),
      );
    }
    return out;
  }

  /// Trésorerie : somme exacte des portefeuilles actifs. Les instruments
  /// d'accès n'ont pas de solde et n'y entrent jamais (AC-025-01).
  Future<MoneyAggregate> treasury(String ownerId) async => MoneyAggregate.sum([
    for (final s in await walletSummaries(ownerId)) s.balance,
  ], currency);

  /// Portefeuilles actifs dont le solde est négatif : alerte et demande de
  /// rapprochement (dérivée, jamais stockée).
  Future<List<WalletSummary>> walletsNeedingReconciliation(
    String ownerId,
  ) async => [
    for (final s in await walletSummaries(ownerId))
      if (s.balance.isNegative) s,
  ];

  @override
  Future<Wallet> wallet(String ownerId, String walletId) =>
      _wallet(ownerId, walletId);

  /// Enveloppes proposées à la saisie (port du module Budget).
  Future<List<Envelope>> envelopes(String ownerId) =>
      _budget.envelopes(ownerId);

  @override
  Future<List<Wallet>> activeWallets(String ownerId) async => [
    for (final w in await _repo.wallets(ownerId))
      if (!w.archived) w,
  ];

  @override
  Future<Wallet?> walletOfAccount(String ownerId, String accountId) =>
      _repo.walletByAccount(ownerId, accountId);

  Future<Money> balance(Wallet wallet) =>
      _ledger.operationalBalanceOf(wallet.ownerId, wallet.accountId);

  /// Historique du portefeuille, avec contrepartie lisible.
  Future<List<WalletHistoryEntry>> history(
    String ownerId,
    String walletId,
  ) async {
    final wallet = await _wallet(ownerId, walletId);
    final generic = {
      for (final e in (await _ledger.ensureGenericAccounts(
        ownerId,
        currency,
      )).entries)
        e.value.id: e.key,
    };
    final out = <WalletHistoryEntry>[];
    for (final item in await _ledger.history(ownerId, wallet.accountId)) {
      final wallets = <String>[];
      final others = <String>[];
      for (final id in item.counterpartAccountIds) {
        final other = await _repo.walletByAccount(ownerId, id);
        if (other != null) {
          wallets.add(other.label);
        } else {
          others.add(_functionLabel(generic[id]));
        }
      }
      // Un transfert se décrit par le portefeuille de contrepartie ; les
      // frais ne concernent que la source (débitée du montant + frais).
      final includesFees = item.counterpartAccountIds.any(
        (id) => generic[id] == AccountFunction.fees,
      );
      out.add(
        WalletHistoryEntry(
          item,
          wallets.isNotEmpty ? wallets : others,
          includesFees: includesFees && item.amount.isNegative,
        ),
      );
    }
    return out;
  }

  /// Comptes WALLET sans portefeuille (créés par un ancien schéma, ex. v2) :
  /// signalés avec leur solde pour qu'aucun fonds ne disparaisse en silence
  /// de l'interface. Rien n'est converti ni modifié automatiquement.
  Future<List<OrphanWalletAccount>> orphanWalletAccounts(String ownerId) async {
    final out = <OrphanWalletAccount>[];
    for (final a in await _ledger.accountsWithFunction(
      ownerId,
      AccountFunction.wallet,
    )) {
      if (await _repo.walletByAccount(ownerId, a.id) != null) continue;
      out.add(
        OrphanWalletAccount(
          a.id,
          await _ledger.balanceOf(ownerId, a.id),
          archived: a.archived,
        ),
      );
    }
    return out;
  }

  Future<List<AccessInstrument>> instruments(String walletId) =>
      _repo.instruments(walletId);

  Future<List<Reconciliation>> reconciliations(String walletId) =>
      _repo.reconciliations(walletId);

  Future<List<WalletStatusEvent>> statusEvents(String walletId) =>
      _repo.statusEvents(walletId);

  /// Un contrôle à écart reste ajustable tant qu'aucune écriture n'a
  /// touché le portefeuille depuis.
  Future<bool> isFresh(String ownerId, Reconciliation r) async {
    final wallet = await _wallet(ownerId, r.walletId);
    return await _ledger.activityMarker(ownerId, wallet.accountId) ==
        r.ledgerMarker;
  }

  Future<bool> hasActiveOpening(Wallet wallet) async =>
      await _activeOpening(wallet) != null;

  // --- Outils internes -----------------------------------------------------------

  static String _functionLabel(AccountFunction? f) => switch (f) {
    AccountFunction.fees => 'Frais',
    AccountFunction.openingEquity => 'Solde d\'ouverture',
    AccountFunction.reconciliationGain => 'Ajustement (gain)',
    AccountFunction.reconciliationLoss => 'Ajustement (perte)',
    AccountFunction.generalIncome => 'Revenus',
    AccountFunction.generalExpense => 'Dépenses',
    _ => 'Autre compte',
  };

  Future<Wallet> _wallet(String ownerId, String walletId) async {
    final w = await _repo.wallet(ownerId, walletId);
    if (w == null) throw const WalletException(WalletErrorCode.walletNotFound);
    return w;
  }

  Future<Wallet> _activeWallet(String ownerId, String walletId) async =>
      _requireActive(await _wallet(ownerId, walletId));

  Wallet _requireActive(Wallet w) {
    if (w.archived) throw const WalletException(WalletErrorCode.walletArchived);
    return w;
  }

  Future<String> _generic(String ownerId, AccountFunction f) async =>
      (await _ledger.ensureGenericAccounts(ownerId, currency))[f]!.id;

  /// Écriture comptable puis son mouvement budgétaire, dans l'unité de
  /// travail en cours (idempotent en rejeu).
  Future<CommandResult> _withBudget(
    String ownerId,
    BudgetRule rule,
    Future<CommandResult> posting, {
    String? derogationReason,
  }) async {
    final posted = await posting;
    await _budget.recordTransaction(
      ownerId: ownerId,
      transactionId: posted.transactionId,
      rule: rule,
      derogationReason: derogationReason,
    );
    return posted;
  }

  /// Commande réalisée par une écriture du registre. En rejeu (clé déjà
  /// connue du registre), les vérifications dépendant de l'état courant
  /// (portefeuille archivé depuis, solde, ouverture existante) sont sautées :
  /// la commande est reconstruite et le registre compare les empreintes
  /// (même contenu → résultat original ; contenu différent → conflit).
  /// Une clé déjà prise par une commande du module est un conflit.
  Future<CommandResult> _ledgerCommand(
    String ownerId,
    String key,
    Future<CommandResult> Function(bool replay) action,
  ) => _uow.run(() async {
    if (await _repo.receipt(ownerId, key) != null) {
      throw const WalletException(WalletErrorCode.idempotencyConflict);
    }
    final replay = await _ledger.findByIdempotencyKey(ownerId, key) != null;
    return action(replay);
  });

  /// Commande propre au module : reçu (clé, empreinte de la charge
  /// canonique, résultat) écrit dans la même transaction que l'effet.
  Future<String> _idempotent(
    String ownerId,
    String key,
    Map<String, Object> payload,
    Future<String> Function() action,
  ) {
    if (!idempotencyKeyPattern.hasMatch(key)) {
      throw const AccountingException(
        AccountingErrorCode.invalidIdempotencyKey,
      );
    }
    final hash = payloadHash(payload);
    final command = payload['command']! as String;
    return _uow.run(() async {
      final existing = await _repo.receipt(ownerId, key);
      if (existing != null) {
        if (existing.hash == hash && existing.command == command) {
          return existing.resultId;
        }
        throw const WalletException(WalletErrorCode.idempotencyConflict);
      }
      if (await _ledger.findByIdempotencyKey(ownerId, key) != null) {
        throw const WalletException(WalletErrorCode.idempotencyConflict);
      }
      final result = await action();
      final claimed = await _repo.claimReceipt(
        ownerId: ownerId,
        key: key,
        command: command,
        hash: hash,
        resultId: result,
        at: _clock(),
      );
      if (!claimed) {
        throw const WalletException(WalletErrorCode.idempotencyConflict);
      }
      return result;
    });
  }
}

final class WalletSummary {
  const WalletSummary(this.wallet, this.balance);

  final Wallet wallet;
  final Money balance;
}

final class WalletHistoryEntry {
  const WalletHistoryEntry(
    this.item,
    this.counterpartLabels, {
    this.includesFees = false,
  });

  final LedgerHistoryItem item;

  /// Portefeuilles de contrepartie, sinon comptes génériques lisibles.
  final List<String> counterpartLabels;

  /// Sortie d'un transfert dont le montant débité inclut des frais.
  final bool includesFees;
}

/// Compte WALLET hérité, sans portefeuille : solde exact, jamais masqué.
final class OrphanWalletAccount {
  const OrphanWalletAccount(
    this.accountId,
    this.balance, {
    this.archived = false,
  });

  final String accountId;
  final MoneyAggregate balance;
  final bool archived;
}
