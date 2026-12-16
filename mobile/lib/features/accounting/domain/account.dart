import 'package:financial_assistant/core/money/money.dart';

/// Familles comptables fondamentales (ADR-064).
enum AccountFamily {
  asset('ASSET', debitNormal: true),
  liability('LIABILITY', debitNormal: false),
  equity('EQUITY', debitNormal: false),
  income('INCOME', debitNormal: false),
  expense('EXPENSE', debitNormal: true);

  const AccountFamily(this.code, {required this.debitNormal});

  final String code;

  /// Sens normal du solde : débiteur (actif, charges) ou créditeur.
  final bool debitNormal;

  static AccountFamily fromCode(String code) =>
      values.firstWhere((f) => f.code == code);
}

/// Fonction particulière d'un compte, rattachée à une seule famille
/// (ADR-064). La liste est figée par migration (table `account_functions`).
enum AccountFunction {
  /// Portefeuille liquide (espèces, Mobile Money, banque…), solde borné.
  wallet('WALLET', AccountFamily.asset, singleton: false, bounded: true),
  generalIncome('GENERAL_INCOME', AccountFamily.income),
  generalExpense('GENERAL_EXPENSE', AccountFamily.expense),
  fees('FEES', AccountFamily.expense),
  openingEquity('OPENING_EQUITY', AccountFamily.equity),
  reconciliationGain('RECONCILIATION_GAIN', AccountFamily.income),
  reconciliationLoss('RECONCILIATION_LOSS', AccountFamily.expense),

  /// Un compte par dette et par créance (ADR-093) ; hors trésorerie.
  debt('DEBT', AccountFamily.liability, singleton: false),
  receivable('RECEIVABLE', AccountFamily.asset, singleton: false);

  const AccountFunction(
    this.code,
    this.family, {
    this.singleton = true,
    this.bounded = false,
  });

  final String code;
  final AccountFamily family;

  /// Compte générique : au plus un par propriétaire et par devise.
  final bool singleton;

  /// Solde opérationnel borné à 10^15 (ADR-063).
  final bool bounded;

  static AccountFunction fromCode(String code) =>
      values.firstWhere((f) => f.code == code);
}

final class Account {
  const Account({
    required this.id,
    required this.ownerId,
    required this.function,
    required this.currency,
    this.archived = false,
  });

  final String id;
  final String ownerId;
  final AccountFunction function;
  final Currency currency;
  final bool archived;

  AccountFamily get family => function.family;
}
