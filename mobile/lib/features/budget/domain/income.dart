import 'package:financial_assistant/features/budget/domain/cycle.dart';

/// Nature d'une source de revenus (EF-005).
enum IncomeNature {
  regular('REGULAR'),
  seasonal('SEASONAL'),
  occasional('OCCASIONAL');

  const IncomeNature(this.code);

  final String code;

  static IncomeNature fromCode(String c) =>
      values.firstWhere((n) => n.code == c);
}

/// Fenêtre saisonnière en mois civils, bornes comprises (US-076). Elle peut
/// passer l'année : 9 à 5 va de septembre à mai.
final class Season {
  const Season(this.from, this.to);

  final int from;
  final int to;

  bool get valid => from >= 1 && from <= 12 && to >= 1 && to <= 12;

  bool contains(CivilDay d) => from <= to
      ? d.month >= from && d.month <= to
      : d.month >= from || d.month <= to;

  /// Premier jour de la saison en cours à la date [d] (dans la saison).
  CivilDay startFor(CivilDay d) =>
      CivilDay(d.month >= from ? d.year : d.year - 1, from, 1);
}

final class IncomeSource {
  const IncomeSource({
    required this.id,
    required this.label,
    required this.nature,
    required this.archived,
    this.season,
  });

  final String id;
  final String label;
  final IncomeNature nature;

  /// Présente pour une source saisonnière seulement.
  final Season? season;
  final bool archived;
}

/// État d'une source saisonnière : le début de la saison ne garantit pas la
/// reprise (AC-076-01), seul un revenu réel la confirme.
enum SeasonState { closed, resumptionUnconfirmed, resumed }

/// Attente enregistrée. [receivedTransactionId] : revenu réel lié.
final class ExpectedIncome {
  const ExpectedIncome({
    required this.id,
    required this.sourceId,
    required this.amountMinor,
    required this.expectedOn,
    required this.cancelled,
    this.receivedTransactionId,
  });

  final String id;
  final String sourceId;
  final int amountMinor;
  final CivilDay expectedOn;
  final bool cancelled;
  final String? receivedTransactionId;
}

/// Revenu réel du registre, y compris annulé ou corrigé.
final class RealIncome {
  const RealIncome({
    required this.transactionId,
    required this.amountMinor,
    required this.date,
    required this.recordedAt,
    required this.active,
    this.corrects,
    this.reversedOn,
    this.reversedAt,
    this.sourceId,
    this.sourceSet = false,
  });

  final String transactionId;
  final int amountMinor;
  final CivilDay date;
  final DateTime recordedAt;

  /// Validé et non annulé.
  final bool active;

  /// Opération remplacée par celle-ci.
  final String? corrects;

  /// Date civile et enregistrement de son annulation.
  final CivilDay? reversedOn;
  final DateTime? reversedAt;

  /// Source choisie sur cette opération ; [sourceSet] distingue « aucune
  /// source choisie » de « source retirée ».
  final String? sourceId;
  final bool sourceSet;
}

/// Revenus réels reliés à leurs corrections : une source ou une attente
/// liée à une opération suit sa correction.
final class IncomeBook {
  IncomeBook(List<RealIncome> incomes)
    : _byId = {for (final i in incomes) i.transactionId: i},
      _correctionOf = {
        for (final i in incomes)
          if (i.corrects != null) i.corrects!: i.transactionId,
      };

  final Map<String, RealIncome> _byId;
  final Map<String, String> _correctionOf;

  Iterable<RealIncome> get all => _byId.values;

  /// Version active de l'opération [id], ou `null` si elle est annulée.
  RealIncome? activeVersion(String id) {
    String? current = id;
    while (current != null) {
      final i = _byId[current];
      if (i == null) return null;
      if (i.active) return i;
      current = _correctionOf[current];
    }
    return null;
  }

  /// Source de [i] : la sienne, sinon celle de l'opération corrigée.
  String? sourceOf(RealIncome i) {
    RealIncome? current = i;
    while (current != null) {
      if (current.sourceSet) return current.sourceId;
      current = current.corrects == null ? null : _byId[current.corrects];
    }
    return null;
  }
}

/// Échéance d'un revenu récurrent non ignorée (ADR-094).
typedef RecurringIncome = ({CivilDay dueOn, int minor, bool received});

/// Revenus récurrents attendus, fournis par le module de planification.
abstract interface class RecurringIncomeLookup {
  /// Échéances jusqu'à [to], retards et déjà reçues compris.
  Future<List<RecurringIncome>> recurringIncomes(
    String ownerId, {
    required CivilDay today,
    required CivilDay to,
  });
}

/// Sources de revenus, publiées pour les autres modules.
abstract interface class IncomeSourceRegister {
  Future<List<IncomeSource>> sources(String ownerId);

  Future<void> setIncomeSource({
    required String ownerId,
    required String idempotencyKey,
    required String transactionId,
    required String? sourceId,
  });
}

enum ExpectedStatus { upcoming, late, received }

final class ExpectedView {
  const ExpectedView({
    required this.expected,
    required this.status,
    required this.outOfSeason,
    this.received,
  });

  final ExpectedIncome expected;
  final ExpectedStatus status;

  /// Date prévue hors de la saison de sa source.
  final bool outOfSeason;

  /// Revenu réel lié, dans sa version active.
  final RealIncome? received;

  /// Écart entre le reçu et l'attendu (EF-048) ; `null` avant réception.
  int? get gap =>
      received == null ? null : received!.amountMinor - expected.amountMinor;
}

/// Estimation de fin de cycle. Ce n'est jamais de l'argent disponible
/// (INV-007, INV-039).
final class CycleForecast {
  const CycleForecast({
    required this.treasury,
    required this.plannedRemaining,
    required this.upcoming,
    this.spent,
    this.atCurrentPace,
  });

  /// Jours écoulés avant de projeter un rythme : plus tôt, une seule
  /// dépense fausserait tout.
  static const minPaceDays = 7;

  /// Dépenses du cycle si le rythme observé continue ; `null` trop tôt.
  static BigInt? pace(
    BigInt spent, {
    required int elapsed,
    required int total,
  }) => elapsed < minPaceDays || spent.isNegative
      ? null
      : spent * BigInt.from(total) ~/ BigInt.from(elapsed);

  /// Dépenses nettes du cycle à ce jour.
  final BigInt? spent;

  /// Voir [pace].
  final BigInt? atCurrentPace;

  /// Argent réel aujourd'hui.
  final BigInt treasury;

  /// Dépenses prévues non encore faites ; `null` sans budget de cycle.
  final BigInt? plannedRemaining;

  /// Revenus attendus d'aujourd'hui à la fin du cycle. Ceux en retard n'y
  /// sont pas : plus rien n'indique quand ils arriveront.
  final BigInt upcoming;

  /// Estimation prudente : sans aucun revenu attendu. `null` :
  /// indéterminée, faute de budget (une inconnue ne vaut pas zéro).
  BigInt? get withoutExpected =>
      plannedRemaining == null ? null : treasury - plannedRemaining!;

  BigInt? get withExpected =>
      withoutExpected == null ? null : withoutExpected! + upcoming;
}
