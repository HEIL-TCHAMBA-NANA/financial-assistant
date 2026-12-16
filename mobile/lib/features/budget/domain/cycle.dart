/// Date civile (AAAA-MM-JJ), sans heure ni fuseau : les opérations portent
/// leur date civile figée à la saisie (ADR-077).
final class CivilDay implements Comparable<CivilDay> {
  CivilDay(this.year, this.month, this.day)
    : assert(month >= 1 && month <= 12 && day >= 1 && day <= 31);

  factory CivilDay.parse(String s) {
    final m = _format.firstMatch(s);
    if (m == null) throw FormatException('date civile invalide', s);
    final d = CivilDay(
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
    );
    if (d.toString() != s) throw FormatException('date civile invalide', s);
    return d;
  }

  static final _format = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  final int year;
  final int month;
  final int day;

  DateTime get _utc => DateTime.utc(year, month, day);

  static CivilDay _of(DateTime t) => CivilDay(t.year, t.month, t.day);

  CivilDay addDays(int n) => _of(_utc.add(Duration(days: n)));

  /// Même jour [d] du mois suivant (d ≤ 28 : toujours valide).
  CivilDay nextMonthOn(int d) =>
      month == 12 ? CivilDay(year + 1, 1, d) : CivilDay(year, month + 1, d);

  /// Même jour [d] du mois précédent.
  CivilDay previousMonthOn(int d) =>
      month == 1 ? CivilDay(year - 1, 12, d) : CivilDay(year, month - 1, d);

  bool operator <(CivilDay o) => compareTo(o) < 0;
  bool operator <=(CivilDay o) => compareTo(o) <= 0;
  bool operator >(CivilDay o) => compareTo(o) > 0;
  bool operator >=(CivilDay o) => compareTo(o) >= 0;

  @override
  int compareTo(CivilDay o) => year != o.year
      ? year.compareTo(o.year)
      : month != o.month
      ? month.compareTo(o.month)
      : day.compareTo(o.day);

  @override
  bool operator ==(Object other) => other is CivilDay && compareTo(other) == 0;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${year.toString().padLeft(4, '0')}-${two(month)}-${two(day)}';
  }
}

/// Période d'un cycle, bornes incluses (RM-014, INV-020).
final class Cycle {
  const Cycle(this.start, this.end);

  final CivilDay start;
  final CivilDay end;

  bool contains(CivilDay d) => d >= start && d <= end;

  @override
  bool operator ==(Object other) =>
      other is Cycle && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => '$start..$end';
}

/// Jour de début en vigueur à partir de [effectiveFrom] (premier jour d'un
/// cycle). Non rétroactif.
final class CycleSetting {
  const CycleSetting({required this.startDay, required this.effectiveFrom});

  final int startDay;
  final CivilDay effectiveFrom;
}

/// Calendrier des cycles : contigus, sans chevauchement (INV-020).
///
/// Avec un seul réglage (jour 9), les cycles vont du 9 au 8 du mois suivant,
/// y compris au changement d'année. Un nouveau réglage commence à sa date
/// d'effet ; le dernier cycle de l'ancien réglage s'arrête la veille (il
/// peut donc être plus court ou plus long qu'un mois, une seule fois).
/// Avant le premier réglage, le calendrier se prolonge avec son jour.
final class CycleCalendar {
  CycleCalendar(List<CycleSetting> settings)
    : _settings = [...settings]
        ..sort((a, b) => a.effectiveFrom.compareTo(b.effectiveFrom)) {
    if (_settings.isEmpty) {
      throw ArgumentError('au moins un réglage de cycle est requis');
    }
    for (final s in _settings) {
      if (s.startDay < 1 || s.startDay > 28) {
        throw ArgumentError.value(s.startDay, 'startDay');
      }
    }
  }

  /// Réglage par défaut de la méthode (cycle du 9 au 8) ; origine
  /// conventionnelle, prolongée vers le passé.
  static final defaultSetting = CycleSetting(
    startDay: 9,
    effectiveFrom: CivilDay(2000, 1, 9),
  );

  final List<CycleSetting> _settings;

  List<CycleSetting> get settings => List.unmodifiable(_settings);

  /// Cycle de chaque jour déjà demandé : les milliers d'opérations d'un
  /// historique tombent sur quelques centaines de jours.
  final _known = <CivilDay, Cycle>{};

  Cycle cycleOf(CivilDay d) => _known[d] ??= _cycleOf(d);

  Cycle _cycleOf(CivilDay d) {
    var index = 0;
    for (var i = 0; i < _settings.length; i++) {
      if (_settings[i].effectiveFrom <= d) index = i;
    }
    final s = _settings[index];
    final next = index + 1 < _settings.length
        ? _settings[index + 1].effectiveFrom
        : null;
    var start = d.day >= s.startDay
        ? CivilDay(d.year, d.month, s.startDay)
        : d.previousMonthOn(s.startDay);
    if (d >= s.effectiveFrom && start < s.effectiveFrom) {
      start = s.effectiveFrom;
    }
    final boundary = start.day < s.startDay
        ? CivilDay(start.year, start.month, s.startDay)
        : start.nextMonthOn(s.startDay);
    var end = boundary.addDays(-1);
    final limit = d < s.effectiveFrom ? s.effectiveFrom : next;
    if (limit != null && limit <= end) end = limit.addDays(-1);
    return Cycle(start, end);
  }

  Cycle next(Cycle c) => cycleOf(c.end.addDays(1));

  Cycle previous(Cycle c) => cycleOf(c.start.addDays(-1));
}

/// Règle de report d'une enveloppe principale (US-051, méthode de
/// référence ; D-1 pour TO_SAVINGS).
enum CarryRule {
  /// Savings, Help : l'enveloppe s'accumule.
  accumulate('ACCUMULATE'),

  /// Personal Usage, Personal Help : le reste positif est **proposé** vers
  /// Savings à la clôture ; le propriétaire valide et peut en conserver
  /// une part pour ses besoins immédiats.
  toSavings('TO_SAVINGS'),

  /// Tithe : réservée jusqu'au versement (RM-024).
  untilPaid('UNTIL_PAID');

  const CarryRule(this.code);

  final String code;

  static CarryRule fromCode(String c) => values.firstWhere((r) => r.code == c);

  /// Règle de la méthode pour une enveloppe principale.
  static CarryRule defaultFor(String envelopeCode) => switch (envelopeCode) {
    'PERSONAL_USAGE' || 'PERSONAL_HELP' => toSavings,
    'TITHE' => untilPaid,
    _ => accumulate,
  };
}
