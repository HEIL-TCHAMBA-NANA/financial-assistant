import 'dart:math';

import 'package:financial_assistant/core/money/allocation.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';

/// Déplacement entre deux positions d'un même portefeuille ; `null` :
/// position non affectée.
typedef EnvelopeMove = ({
  String walletId,
  String? fromEnvelopeId,
  String toEnvelopeId,
  int amountMinor,
});

/// Proposition de couverture des déficits (US-056). Calcul pur : aucun
/// solde n'est modifié avant l'accord du propriétaire (AC-056-01).
final class RebalanceProposal {
  const RebalanceProposal({required this.moves, required this.uncovered});

  /// [positions] : solde par (portefeuille, enveloppe) des portefeuilles
  /// actifs. Une source ne devient jamais déficitaire, ni au total, ni dans
  /// le portefeuille utilisé.
  factory RebalanceProposal.of(
    List<Envelope> envelopes,
    Map<(String, String?), BigInt> positions,
  ) {
    final left = {...positions};
    final totals = <String?, BigInt>{};
    for (final MapEntry(key: (_, e), :value) in positions.entries) {
      totals[e] = (totals[e] ?? BigInt.zero) + value;
    }
    final wallets = {for (final k in positions.keys) k.$1}.toList()..sort();
    final sources = <String?>[
      null,
      for (final code in sourceCodes)
        for (final e in envelopes)
          if (e.code == code) e.id,
    ];
    BigInt least(BigInt a, BigInt b) => a < b ? a : b;
    final moves = <EnvelopeMove>[];
    final uncovered = <String, BigInt>{};
    for (final target in envelopes) {
      var need = -(totals[target.id] ?? BigInt.zero);
      if (need <= BigInt.zero) continue;
      for (final w in wallets) {
        var room = least(need, -(left[(w, target.id)] ?? BigInt.zero));
        for (final s in sources) {
          if (room <= BigInt.zero) break;
          if (s == target.id) continue;
          final free = least(
            left[(w, s)] ?? BigInt.zero,
            totals[s] ?? BigInt.zero,
          );
          final v = least(least(room, free), BigInt.from(Money.maxAbsMinor));
          if (v <= BigInt.zero) continue;
          moves.add((
            walletId: w,
            fromEnvelopeId: s,
            toEnvelopeId: target.id,
            amountMinor: v.toInt(),
          ));
          left[(w, s)] = left[(w, s)]! - v;
          totals[s] = totals[s]! - v;
          left[(w, target.id)] = left[(w, target.id)]! + v;
          totals[target.id] = totals[target.id]! + v;
          room -= v;
          need -= v;
        }
      }
      if (need > BigInt.zero) uncovered[target.id] = need;
    }
    return RebalanceProposal(moves: moves, uncovered: uncovered);
  }

  final List<EnvelopeMove> moves;

  /// Part de chaque déficit qu'aucune source autorisée ne couvre dans le
  /// même portefeuille.
  final Map<String, BigInt> uncovered;

  /// Sources autorisées (DM-05), dans l'ordre d'utilisation : d'abord
  /// l'argent non affecté. Ni Savings ni Tithe n'y figurent jamais.
  static const sourceCodes = [
    EnvelopeCode.personalUsage,
    EnvelopeCode.personalHelp,
    EnvelopeCode.help,
  ];
}

/// Répartition d'un revenu par la politique, base d'une alternative (US-050).
final class IncomeAllocation {
  const IncomeAllocation({
    required this.movementId,
    required this.walletId,
    required this.shares,
    required this.basisPoints,
    required this.hasAlternative,
    required this.cancelled,
  });

  final String movementId;
  final String walletId;

  /// Montant par enveloppe principale, dans l'ordre stable de répartition ;
  /// 0 si l'enveloppe n'a rien reçu.
  final Map<String, int> shares;

  /// Parts de la politique appliquée au revenu.
  final Map<String, int> basisPoints;
  final bool hasAlternative;
  final bool cancelled;

  int get total => shares.values.fold(0, (t, v) => t + v);

  /// Montants avec d'autres parts ; la somme reste exactement celle du
  /// revenu (INV-037, AC-050-01).
  Map<String, int> sharesWith(Map<String, int> alternative) {
    final ids = shares.keys.toList();
    final result = allocateByBasisPoints(Money(total, Currency.xaf), [
      for (final id in ids) alternative[id] ?? 0,
    ]);
    return {for (final (i, id) in ids.indexed) id: result[i].minor};
  }

  /// Déplacements menant des parts actuelles à [target].
  List<EnvelopeMove> movesTo(Map<String, int> target) {
    final moves = <EnvelopeMove>[];
    final delta = {for (final id in shares.keys) id: target[id]! - shares[id]!};
    for (final to in shares.keys) {
      for (final from in shares.keys) {
        final v = min(delta[to]!, -delta[from]!);
        if (v <= 0) continue;
        moves.add((
          walletId: walletId,
          fromEnvelopeId: from,
          toEnvelopeId: to,
          amountMinor: v,
        ));
        delta[to] = delta[to]! - v;
        delta[from] = delta[from]! + v;
      }
    }
    return moves;
  }
}
