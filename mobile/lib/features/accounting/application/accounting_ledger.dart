import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/accounting/domain/account.dart';
import 'package:financial_assistant/features/accounting/domain/commands.dart';

/// Port du grand livre (US-009 à US-014). L'implémentation garantit que
/// chaque commande est atomique : tout ou rien, dans une transaction SQLite.
abstract interface class AccountingLedger {
  /// Crée le propriétaire local (V0.1 : un seul utilisateur par appareil).
  Future<String> createOwner();

  /// Ouvre un compte; les fonctions génériques passent par
  /// [ensureGenericAccounts].
  Future<Account> openAccount({
    required String ownerId,
    required AccountFunction function,
    required Currency currency,
  });

  /// Crée, si absents, les comptes génériques du propriétaire pour la
  /// devise; idempotent.
  Future<Map<AccountFunction, Account>> ensureGenericAccounts(
    String ownerId,
    Currency currency,
  );

  Future<void> archiveAccount(String ownerId, String accountId);

  /// Enregistre et valide une écriture équilibrée (US-010, US-013, US-014).
  Future<CommandResult> post(PostEntryCommand command);

  /// Contre-passe une transaction validée (US-012).
  Future<CommandResult> reverse(ReverseTransactionCommand command);

  /// Solde exact, non borné, dans le sens normal du compte (US-011) :
  /// débits − crédits pour actif et charges, l'inverse sinon. Toutes les
  /// écritures POSTED et REVERSED y participent.
  Future<MoneyAggregate> balanceOf(String ownerId, String accountId);

  /// Solde opérationnel borné d'un compte à solde borné (portefeuille).
  Future<Money> operationalBalanceOf(String ownerId, String accountId);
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
