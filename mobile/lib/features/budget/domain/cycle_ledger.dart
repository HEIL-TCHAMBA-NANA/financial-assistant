import 'package:financial_assistant/features/budget/domain/cycle.dart';

/// Ligne budgétaire vue par le cycle financier.
final class LineFact {
  const LineFact({
    required this.movementId,
    required this.kind,
    required this.walletId,
    required this.envelopeId,
    required this.minor,
    required this.date,
    required this.recordedAt,
    this.sweepOf,
  });

  final String movementId;
  final String kind;
  final String walletId;

  /// `null` : position non affectée.
  final String? envelopeId;
  final int minor;

  /// Date civile de l'opération (date réelle figée ; à défaut, date de
  /// création du mouvement).
  final CivilDay date;
  final DateTime recordedAt;

  /// Début du cycle clôturé dont ce mouvement est le report (D-1).
  final CivilDay? sweepOf;
}

/// Clôture enregistrée (bilan figé).
final class ClosureRecord {
  const ClosureRecord({
    required this.id,
    required this.cycle,
    required this.closedAt,
    required this.lines,
  });

  final String id;
  final Cycle cycle;
  final DateTime closedAt;
  final List<ClosureLine> lines;
}

enum OverrunCause {
  urgency('URGENCY'),
  insufficientBudget('INSUFFICIENT_BUDGET');

  const OverrunCause(this.code);

  final String code;

  static OverrunCause fromCode(String c) =>
      values.firstWhere((v) => v.code == c);
}

/// Ligne de bilan d'un cycle pour une enveloppe (`null` : non affecté),
/// tous portefeuilles confondus. Montants exacts (BigInt, ADR-069).
final class ClosureLine {
  ClosureLine({
    required this.envelopeId,
    required this.opening,
    required this.inflows,
    required this.outflows,
    BigInt? toSavings,
    BigInt? retained,
    this.overrunCause,
  }) : toSavings = toSavings ?? BigInt.zero,
       retained = retained ?? BigInt.zero;

  final String? envelopeId;
  final BigInt opening;
  final BigInt inflows;

  /// Valeur absolue des sorties.
  final BigInt outflows;
  final BigInt toSavings;
  final BigInt retained;
  final OverrunCause? overrunCause;

  BigInt get closing => opening + inflows - outflows;
}

/// Rattachement des mouvements aux cycles et bilans (plan V0.2 lot 2,
/// décisions D-1 à D-3). Les clôtures ont lieu dans l'ordre.
final class CycleLedger {
  CycleLedger(this.calendar, List<ClosureRecord> closures, this.facts)
    : closures = [...closures]
        ..sort((a, b) => a.cycle.start.compareTo(b.cycle.start));

  final CycleCalendar calendar;
  final List<ClosureRecord> closures;
  final List<LineFact> facts;

  /// Cycle auquel la ligne compte :
  /// - report de clôture : le cycle qui suit le cycle clôturé ;
  /// - sinon le cycle de sa date, sauf s'il était déjà clôturé quand la
  ///   ligne a été enregistrée : elle compte alors dans le premier cycle non
  ///   clôturé à ce moment (opération tardive, D-3). Un bilan figé ne
  ///   change donc jamais.
  Cycle attributed(LineFact f) {
    if (f.sweepOf != null) {
      return calendar.next(calendar.cycleOf(f.sweepOf!));
    }
    final c = calendar.cycleOf(f.date);
    ClosureRecord? lastClosed;
    for (final k in closures) {
      if (!k.closedAt.isAfter(f.recordedAt)) lastClosed = k;
    }
    if (lastClosed != null && c.start <= lastClosed.cycle.end) {
      return calendar.next(lastClosed.cycle);
    }
    return c;
  }

  /// Cycle de la date réelle, sans tenir compte des clôtures (bilan révisé).
  Cycle byDate(LineFact f) => f.sweepOf != null
      ? calendar.next(calendar.cycleOf(f.sweepOf!))
      : calendar.cycleOf(f.date);

  bool isLate(LineFact f) => f.sweepOf == null && attributed(f) != byDate(f);

  /// Bilan du cycle [c] par enveloppe, selon [assign] (rattachement réel ou
  /// par date). Seules les enveloppes ayant un montant figurent.
  Map<String?, ClosureLine> summary(
    Cycle c, {
    Cycle Function(LineFact)? assign,
  }) {
    final of = assign ?? attributed;
    final opening = <String?, BigInt>{};
    final inflows = <String?, BigInt>{};
    final outflows = <String?, BigInt>{};
    for (final f in facts) {
      final a = of(f);
      final v = BigInt.from(f.minor);
      if (a.start < c.start) {
        opening[f.envelopeId] = (opening[f.envelopeId] ?? BigInt.zero) + v;
      } else if (a == c) {
        if (f.minor > 0) {
          inflows[f.envelopeId] = (inflows[f.envelopeId] ?? BigInt.zero) + v;
        } else {
          outflows[f.envelopeId] = (outflows[f.envelopeId] ?? BigInt.zero) - v;
        }
      }
    }
    final keys = {...opening.keys, ...inflows.keys, ...outflows.keys};
    return {
      for (final k in keys)
        k: ClosureLine(
          envelopeId: k,
          opening: opening[k] ?? BigInt.zero,
          inflows: inflows[k] ?? BigInt.zero,
          outflows: outflows[k] ?? BigInt.zero,
        ),
    };
  }

  /// Positions par portefeuille à la fin du cycle [c] (rattachement réel).
  Map<(String, String?), BigInt> positionsAtEnd(Cycle c) {
    final out = <(String, String?), BigInt>{};
    for (final f in facts) {
      if (attributed(f).start <= c.start) {
        final k = (f.walletId, f.envelopeId);
        out[k] = (out[k] ?? BigInt.zero) + BigInt.from(f.minor);
      }
    }
    return out;
  }

  /// Premier cycle non clôturé : celui qui suit la dernière clôture, ou, à
  /// défaut, le cycle de la plus ancienne ligne. `null` sans activité.
  Cycle? firstOpen() {
    if (closures.isNotEmpty) return calendar.next(closures.last.cycle);
    if (facts.isEmpty) return null;
    var earliest = facts.first.date;
    for (final f in facts) {
      if (f.date < earliest) earliest = f.date;
    }
    return calendar.cycleOf(earliest);
  }

  /// Lignes tardives rattachées au cycle [c] (opérations datées d'un cycle
  /// déjà clôturé à leur saisie).
  List<LineFact> lateIn(Cycle c) => [
    for (final f in facts)
      if (isLate(f) && attributed(f) == c) f,
  ];
}
