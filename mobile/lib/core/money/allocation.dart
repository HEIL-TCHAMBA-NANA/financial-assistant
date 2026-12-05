import 'package:financial_assistant/core/money/money.dart';

/// Répartition exacte d'un montant selon des points de base (US-015,
/// FINANCIAL_ALGORITHMS §1, INV-012, INV-017).
///
/// Algorithme (méthode des plus grands restes) :
/// 1. part_i = floor(montant × bps_i / 10000), calculé en BigInt
///    (10^15 × 10^4 dépasse un entier 64 bits);
/// 2. les unités restantes vont, une par une, aux plus grands restes
///    (montant × bps_i mod 10000), à égalité selon l'ordre stable de la
///    liste fournie.
///
/// Garanties : somme des parts = montant (conservation exacte), chaque part
/// ≥ 0, écart à la part exacte < 1 unité, résultat déterministe.
/// La compensation cumulative des arrondis entre répartitions (ADR-031)
/// n'est pas implémentée : elle reste à expérimenter.
///
/// Erreurs : [MoneyErrorCode.invalidBasisPoints] si la liste est vide, si
/// un taux est négatif ou si le total diffère de 10000;
/// [MoneyErrorCode.negativeAmount] si le montant est négatif.
List<Money> allocateByBasisPoints(Money amount, List<int> basisPoints) {
  if (basisPoints.isEmpty ||
      basisPoints.any((b) => b < 0) ||
      basisPoints.fold<int>(0, (t, b) => t + b) != totalBasisPoints) {
    throw const MoneyException(MoneyErrorCode.invalidBasisPoints);
  }
  if (amount.isNegative) {
    throw const MoneyException(MoneyErrorCode.negativeAmount);
  }

  final total = BigInt.from(amount.minor);
  final divisor = BigInt.from(totalBasisPoints);
  final shares = <int>[];
  final remainders = <int>[];
  var allocated = 0;
  for (final bps in basisPoints) {
    final product = total * BigInt.from(bps);
    // Chaque part est ≤ montant ≤ 10^15 : la conversion en int est sûre.
    final share = (product ~/ divisor).toInt();
    shares.add(share);
    remainders.add((product % divisor).toInt());
    allocated += share;
  }

  // Moins d'une unité perdue par part : leftover < nombre de parts.
  final leftover = amount.minor - allocated;
  final order = List<int>.generate(basisPoints.length, (i) => i)
    ..sort((a, b) {
      final byRemainder = remainders[b].compareTo(remainders[a]);
      return byRemainder != 0 ? byRemainder : a.compareTo(b);
    });
  for (var k = 0; k < leftover; k++) {
    shares[order[k]] += 1;
  }

  return [for (final share in shares) Money(share, amount.currency)];
}

/// 100 % exprimé en points de base.
const totalBasisPoints = 10000;
