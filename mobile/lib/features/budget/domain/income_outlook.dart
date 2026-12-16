import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/income.dart';

/// Ce que l'on sait des revenus d'un cycle (ADR-096) : inconnu n'est pas
/// absent.
enum IncomeSignal {
  /// Revenu à venir enregistré, ou déjà reçu dans le cycle en cours.
  recorded,

  /// Source régulière ou saison ouverte : montant inconnu.
  possible,

  /// Seulement des sources saisonnières, toutes fermées.
  none,

  /// Aucune source régulière ou saisonnière.
  unknown,
}

final class CycleOutlook {
  const CycleOutlook(this.cycle, this.signal, this.upcoming);

  final Cycle cycle;
  final IncomeSignal signal;

  /// Revenus enregistrés encore à venir ; jamais de l'argent disponible.
  final BigInt upcoming;

  /// Un revenu peut encore arriver dans ce cycle.
  bool get mayBringIncome =>
      upcoming > BigInt.zero || signal == IncomeSignal.possible;
}

typedef UpcomingIncome = ({CivilDay on, int minor});

/// Revenus prévisibles, cycle par cycle, à partir d'aujourd'hui.
final class IncomeOutlook {
  IncomeOutlook({
    required this.today,
    required this.calendar,
    required List<IncomeSource> sources,
    required List<UpcomingIncome> upcoming,
    required this._receivedInCycle,
  }) : _regular = sources.any(
         (s) => !s.archived && s.nature == IncomeNature.regular,
       ),
       _seasons = [
         for (final s in sources)
           if (!s.archived && s.season != null) s.season!,
       ] {
    for (final i in upcoming) {
      if (i.on < today) continue;
      final start = calendar.cycleOf(i.on).start;
      _upcoming[start] =
          (_upcoming[start] ?? BigInt.zero) + BigInt.from(i.minor);
    }
  }

  final CivilDay today;
  final CycleCalendar calendar;
  final bool _receivedInCycle;
  final bool _regular;
  final List<Season> _seasons;
  final _upcoming = <CivilDay, BigInt>{};

  CycleOutlook of(Cycle c) {
    final current = c.contains(today);
    final minor = _upcoming[c.start] ?? BigInt.zero;
    // Un cycle touche au plus deux mois civils : ses bornes suffisent.
    final from = current ? today : c.start;
    final signal = minor > BigInt.zero || (current && _receivedInCycle)
        ? IncomeSignal.recorded
        : _regular || _seasons.any((s) => s.contains(from) || s.contains(c.end))
        ? IncomeSignal.possible
        : _seasons.isNotEmpty
        ? IncomeSignal.none
        : IncomeSignal.unknown;
    return CycleOutlook(c, signal, minor);
  }

  /// Les [count] prochains cycles, celui en cours compris.
  List<CycleOutlook> next(int count) {
    final out = <CycleOutlook>[];
    for (
      var c = calendar.cycleOf(today);
      out.length < count;
      c = calendar.next(c)
    ) {
      out.add(of(c));
    }
    return out;
  }

  /// Cycles d'aujourd'hui à [day], bornes comprises.
  List<CycleOutlook> until(CivilDay day) => [
    for (var c = calendar.cycleOf(today); c.start <= day; c = calendar.next(c))
      of(c),
  ];
}

/// Revenus prévisibles, pour les objectifs et l'autonomie.
abstract interface class IncomeOutlookSource {
  /// [to] : dernier jour pour les revenus récurrents.
  Future<IncomeOutlook> outlook(String ownerId, {required CivilDay to});
}
