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

/// Résultat d'une répartition avec report des restes (US-144).
final class CarryAllocation {
  const CarryAllocation(this.shares, this.residuals, {required this.fellBack});

  final List<Money> shares;

  /// Restes reportés, en dix-millièmes d'unité : |reste| < 10000 et somme
  /// nulle.
  final List<int> residuals;

  /// Vrai si les garanties ne pouvaient pas être tenues : la répartition
  /// simple a été appliquée et les restes remis à zéro.
  final bool fellBack;
}

/// Compensation cumulative des arrondis par report des restes (US-144,
/// ADR-031, ADR-083) — **expérimentale, désactivée par défaut** jusqu'à la
/// validation du propriétaire (AC-144-01).
///
/// Chaque enveloppe garde son reste exact r_i (dix-millièmes d'unité). Pour
/// un nouveau montant, sa part exacte devient e_i = montant × bps_i + r_i ;
/// part de base = floor(e_i / 10000), ramenée à 0 si négative ; les unités
/// restantes vont aux plus grands restes, ordre stable ; nouveau reste
/// r_i = e_i − 10000 × part_i.
///
/// Garanties : somme des parts = montant ; parts ≥ 0 ; |r_i| < 10000 et
/// Σ r_i = 0, donc l'écart cumulé de chaque enveloppe à sa part exacte
/// reste strictement inférieur à 1 unité. Si une garantie ne peut pas être
/// tenue (cas limites), repli sur [allocateByBasisPoints] et restes à zéro
/// ([CarryAllocation.fellBack]).
CarryAllocation allocateWithCarry(
  Money amount,
  List<int> basisPoints,
  List<int> residuals,
) {
  final plain = allocateByBasisPoints(amount, basisPoints);
  CarryAllocation fallback() => CarryAllocation(
    plain,
    List<int>.filled(basisPoints.length, 0),
    fellBack: true,
  );
  if (residuals.length != basisPoints.length ||
      residuals.any((r) => r <= -totalBasisPoints || r >= totalBasisPoints) ||
      residuals.fold<int>(0, (t, r) => t + r) != 0) {
    return fallback();
  }
  final unit = BigInt.from(totalBasisPoints);
  final exact = [
    for (var i = 0; i < basisPoints.length; i++)
      BigInt.from(amount.minor) * BigInt.from(basisPoints[i]) +
          BigInt.from(residuals[i]),
  ];
  final shares = <int>[];
  for (final e in exact) {
    final f = e.isNegative ? -((-e + unit - BigInt.one) ~/ unit) : e ~/ unit;
    shares.add(f.isNegative ? 0 : f.toInt());
  }
  final leftover = amount.minor - shares.fold<int>(0, (t, s) => t + s);
  if (leftover < 0 || leftover > basisPoints.length) return fallback();
  int remainderOf(int i) => (exact[i] - unit * BigInt.from(shares[i])).toInt();
  final order = List<int>.generate(basisPoints.length, (i) => i)
    ..sort((a, b) {
      final byRemainder = remainderOf(b).compareTo(remainderOf(a));
      return byRemainder != 0 ? byRemainder : a.compareTo(b);
    });
  for (var k = 0; k < leftover; k++) {
    shares[order[k]] += 1;
  }
  final next = [for (var i = 0; i < shares.length; i++) remainderOf(i)];
  if (next.any((r) => r <= -totalBasisPoints || r >= totalBasisPoints) ||
      next.fold<int>(0, (t, r) => t + r) != 0) {
    return fallback();
  }
  return CarryAllocation(
    [for (final s in shares) Money(s, amount.currency)],
    next,
    fellBack: false,
  );
}
