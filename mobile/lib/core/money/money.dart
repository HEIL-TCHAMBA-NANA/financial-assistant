/// Montants monétaires exacts (US-007, US-008, ADR-052).
///
/// Règles :
/// - un montant est un entier en unités minimales (1 = 1 FCFA pour XAF);
/// - devise obligatoire (INV-002), aucune opération entre devises;
/// - toute valeur `Money` vérifie |minor| ≤ 10^15, soldes et totaux compris;
/// - aucun `double`; les agrégats sont calculés en `BigInt` puis revérifiés;
/// - un dépassement est une erreur, jamais une troncature;
/// - `Money` est immuable (INV-016).
library;

/// Code d'erreur stable, partagé avec les scénarios JSON (ADR-057).
enum MoneyErrorCode {
  currencyMismatch('CURRENCY_MISMATCH'),
  amountOutOfRange('AMOUNT_OUT_OF_RANGE'),
  invalidAmountFormat('INVALID_AMOUNT_FORMAT'),
  invalidCurrency('INVALID_CURRENCY'),
  invalidBasisPoints('INVALID_BASIS_POINTS'),
  negativeAmount('NEGATIVE_AMOUNT');

  const MoneyErrorCode(this.code);

  final String code;
}

final class MoneyException implements Exception {
  const MoneyException(this.code);

  final MoneyErrorCode code;

  /// Message sans aucune valeur : il peut finir dans un rapport d'erreur.
  @override
  String toString() => 'MoneyException(${code.code})';
}

/// Devise identifiée par son code ISO 4217 à trois lettres majuscules.
///
/// Le moteur accepte tout code bien formé; la prise en charge applicative
/// (XAF seule pour l'instant, AC-018-01) relève de la configuration.
final class Currency {
  factory Currency(String code) {
    if (!_codePattern.hasMatch(code)) {
      throw const MoneyException(MoneyErrorCode.invalidCurrency);
    }
    return code == xaf.code ? xaf : Currency._(code);
  }

  const Currency._(this.code);

  /// Franc CFA BEAC, sans subdivision : l'unité minimale est 1 FCFA.
  static const xaf = Currency._('XAF');

  static final _codePattern = RegExp(r'^[A-Z]{3}$');

  final String code;

  @override
  bool operator ==(Object other) => other is Currency && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => code;
}

final class Money implements Comparable<Money> {
  /// Crée un montant borné; lève [MoneyErrorCode.amountOutOfRange] sinon.
  factory Money(int minor, Currency currency) {
    _checkRange(minor);
    return Money._(minor, currency);
  }

  /// Lit une chaîne décimale entière stricte (`"537"`, `"-1000"`), format
  /// des scénarios et de la future API REST. Refuse espaces, `+`, zéros
  /// initiaux, décimales et `"-0"`.
  factory Money.parse(String decimal, Currency currency) {
    if (!_decimalPattern.hasMatch(decimal) || decimal == '-0') {
      throw const MoneyException(MoneyErrorCode.invalidAmountFormat);
    }
    // Longueur bornée par l'expression : la conversion BigInt est sûre,
    // et la borne est vérifiée avant toute conversion en int.
    return Money._fromBig(BigInt.parse(decimal), currency);
  }

  factory Money._fromBig(BigInt value, Currency currency) {
    if (value.abs() > _maxBig) {
      throw const MoneyException(MoneyErrorCode.amountOutOfRange);
    }
    return Money._(value.toInt(), currency);
  }

  const Money._(this.minor, this.currency);

  static Money zero(Currency currency) => Money._(0, currency);

  /// Plus grande valeur absolue autorisée : 10^15 unités minimales.
  static const maxAbsMinor = 1000000000000000;
  static final _maxBig = BigInt.from(maxAbsMinor);
  static final _decimalPattern = RegExp(r'^-?(0|[1-9][0-9]{0,15})$');

  /// Montant en unités minimales.
  final int minor;
  final Currency currency;

  bool get isZero => minor == 0;
  bool get isNegative => minor < 0;
  bool get isPositive => minor > 0;

  /// Somme exacte. Les deux opérandes sont bornés à 10^15, donc la somme
  /// tient dans un entier 64 bits avant la vérification de borne.
  Money operator +(Money other) {
    _checkSameCurrency(other);
    return Money(minor + other.minor, currency);
  }

  Money operator -(Money other) {
    _checkSameCurrency(other);
    return Money(minor - other.minor, currency);
  }

  Money operator -() => Money._(-minor, currency);

  Money abs() => Money._(minor.abs(), currency);

  /// Somme d'une collection, calculée en BigInt : un total intermédiaire
  /// peut dépasser la borne, seul le résultat final doit la respecter.
  /// Toutes les valeurs doivent être dans [currency].
  static Money sum(Iterable<Money> values, Currency currency) {
    var total = BigInt.zero;
    for (final value in values) {
      if (value.currency != currency) {
        throw const MoneyException(MoneyErrorCode.currencyMismatch);
      }
      total += BigInt.from(value.minor);
    }
    return Money._fromBig(total, currency);
  }

  /// Chaîne décimale entière, inverse exact de [Money.parse].
  String toDecimalString() => minor.toString();

  @override
  int compareTo(Money other) {
    _checkSameCurrency(other);
    return minor.compareTo(other.minor);
  }

  bool operator <(Money other) => compareTo(other) < 0;
  bool operator <=(Money other) => compareTo(other) <= 0;
  bool operator >(Money other) => compareTo(other) > 0;
  bool operator >=(Money other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) =>
      other is Money && other.minor == minor && other.currency == currency;

  @override
  int get hashCode => Object.hash(minor, currency);

  /// Lisible en développement uniquement; ne jamais journaliser (ADR-058).
  @override
  String toString() => '$minor ${currency.code}';

  void _checkSameCurrency(Money other) {
    if (other.currency != currency) {
      throw const MoneyException(MoneyErrorCode.currencyMismatch);
    }
  }

  static void _checkRange(int minor) {
    if (minor > maxAbsMinor || minor < -maxAbsMinor) {
      throw const MoneyException(MoneyErrorCode.amountOutOfRange);
    }
  }
}
