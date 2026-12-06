import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/accounting/domain/account.dart';
import 'package:financial_assistant/features/accounting/domain/commands.dart';
import 'package:financial_assistant/features/accounting/domain/transaction_kind.dart';

/// Port du grand livre (US-009 à US-014), public pour les autres modules
/// (règle d'architecture : entre modules, domaine seulement).
///
/// Chaque commande est atomique : tout ou rien, dans une transaction SQLite.
/// Appelée à l'intérieur d'une unité de travail englobante, elle en fait
/// partie (transaction imbriquée) : l'ensemble réussit ou échoue ensemble.
abstract interface class AccountingLedger {
  /// Crée le propriétaire local (V0.1 : un seul utilisateur par appareil).
  Future<String> createOwner();

  /// Propriétaire local existant, ou `null` à la première ouverture.
  Future<String?> findSoleOwner();

  /// Ouvre un compte ; les fonctions génériques passent par
  /// [ensureGenericAccounts].
  Future<Account> openAccount({
    required String ownerId,
    required AccountFunction function,
    required Currency currency,
  });

  /// Crée, si absents, les comptes génériques du propriétaire pour la
  /// devise ; idempotent.
  Future<Map<AccountFunction, Account>> ensureGenericAccounts(
    String ownerId,
    Currency currency,
  );

  /// Compte du propriétaire ; [AccountingErrorCode.accountNotFound] ou
  /// [AccountingErrorCode.ownerMismatch] sinon.
  Future<Account> account(String ownerId, String accountId);

  /// Comptes du propriétaire ayant cette fonction (lecture seule).
  Future<List<Account>> accountsWithFunction(
    String ownerId,
    AccountFunction function,
  );

  Future<void> archiveAccount(String ownerId, String accountId);

  /// Réactive un compte archivé (aucun effet s'il est actif).
  Future<void> reactivateAccount(String ownerId, String accountId);

  /// Résultat d'une commande déjà traitée avec cette clé, ou `null`.
  /// Permet à un appelant de laisser un rejeu passer avant ses propres
  /// vérifications préalables (le rejeu renvoie toujours l'original).
  Future<CommandResult?> findByIdempotencyKey(String ownerId, String key);

  /// Enregistre et valide une écriture équilibrée (US-010, US-013, US-014).
  Future<CommandResult> post(PostEntryCommand command);

  /// Contre-passe une transaction validée (US-012). Refusée si un compte
  /// concerné est archivé (décision du 6 décembre 2026).
  Future<CommandResult> reverse(ReverseTransactionCommand command);

  /// Solde exact, non borné, dans le sens normal du compte (US-011).
  Future<MoneyAggregate> balanceOf(String ownerId, String accountId);

  /// Solde opérationnel borné d'un compte à solde borné (portefeuille).
  Future<Money> operationalBalanceOf(String ownerId, String accountId);

  /// Marqueur d'activité : nombre de lignes validées (POSTED ou REVERSED)
  /// du compte. Il ne fait que croître : toute nouvelle écriture touchant
  /// le compte le change, même si le solde final est identique.
  Future<int> activityMarker(String ownerId, String accountId);

  /// Historique d'un compte, du plus ancien au plus récent (ordre
  /// déterministe : date métier, date d'enregistrement, identifiant).
  Future<List<LedgerHistoryItem>> history(String ownerId, String accountId);
}

final class CommandResult {
  const CommandResult({
    required this.transactionId,
    required this.entryId,
    required this.replayed,
  });

  final String transactionId;
  final String entryId;

  /// Vrai si la clé avait déjà été traitée avec la même charge : le
  /// résultat original est renvoyé, rien n'est écrit.
  final bool replayed;
}

/// Une transaction vue depuis un compte.
final class LedgerHistoryItem {
  const LedgerHistoryItem({
    required this.transactionId,
    required this.kind,
    required this.status,
    required this.occurredAt,
    required this.recordedAt,
    required this.postedAt,
    required this.amount,
    required this.balanceAfter,
    required this.counterpartAccountIds,
    this.occurredOn,
    this.reversalOf,
    this.reversedBy,
  });

  final String transactionId;
  final TransactionKind kind;

  /// `POSTED` ou `REVERSED`.
  final String status;

  /// Date réelle de l'opération (choisie par l'utilisateur).
  final DateTime occurredAt;

  /// Date de saisie (horloge de l'appareil, jamais fournie).
  final DateTime recordedAt;

  /// Date de validation comptable.
  final DateTime postedAt;

  /// Date civile figée (AAAA-MM-JJ, fuseau de référence).
  final String? occurredOn;

  /// Effet signé sur le solde du compte, dans son sens normal.
  final MoneyAggregate amount;

  /// Solde cumulé après cette transaction (exact, BigInt).
  final MoneyAggregate balanceAfter;

  /// Autres comptes de l'écriture (ex. portefeuille de destination).
  final List<String> counterpartAccountIds;

  /// Transaction annulée par celle-ci (contre-passation).
  final String? reversalOf;

  /// Contre-passation qui annule celle-ci.
  final String? reversedBy;
}
