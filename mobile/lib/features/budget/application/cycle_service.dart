import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/core/time/civil_time_zone.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_ledger.dart';
import 'package:financial_assistant/features/budget/application/budget_command.dart';
import 'package:financial_assistant/features/budget/application/budget_repository.dart';
import 'package:financial_assistant/features/budget/application/cycle_repository.dart';
import 'package:financial_assistant/features/budget/domain/budget_register.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/budget/domain/cycle_ledger.dart';
import 'package:financial_assistant/features/budget/domain/envelope.dart';

/// Versement proposé ou décidé à la clôture : reste positif d'une enveloppe
/// TO_SAVINGS d'un portefeuille, vers Savings du même portefeuille (D-1).
typedef Sweep = ({String walletId, String envelopeId, int amountMinor});

/// Cycle financier (V0.2 lot 2, ADR-084) : bilans, clôtures dans l'ordre,
/// reports, opérations tardives, jour de début.
final class CycleService {
  CycleService({
    required this._cycles,
    required this._budget,
    required this._ledger,
    required UnitOfWork unitOfWork,
    DateTime Function()? clock,
  }) : _uow = unitOfWork,
       _clock = clock ?? (() => DateTime.now().toUtc());

  final CycleRepository _cycles;
  final BudgetRepository _budget;
  final AccountingLedger _ledger;
  final UnitOfWork _uow;
  final DateTime Function() _clock;

  static const zone = CivilTimeZone.africaDouala;

  CivilDay today() => CivilDay.parse(zone.dateOf(_clock()));

  Future<CycleCalendar> calendar(String ownerId) async {
    final s = await _cycles.settings(ownerId);
    return CycleCalendar(s.isEmpty ? [CycleCalendar.defaultSetting] : s);
  }

  Future<CycleLedger> _ledgerOf(String ownerId) async => CycleLedger(
    await calendar(ownerId),
    await _cycles.closures(ownerId),
    await _cycles.lineFacts(ownerId),
  );

  /// Bilan d'un cycle ([cycle] : par défaut le cycle en cours).
  Future<CycleReport> report(String ownerId, {Cycle? cycle}) async {
    final l = await _ledgerOf(ownerId);
    final c = cycle ?? l.calendar.cycleOf(today());
    final envelopes = await _budget.envelopes(ownerId);
    final closure = l.closures.where((k) => k.cycle == c).firstOrNull;
    final tithe = envelopes
        .where((e) => e.code == EnvelopeCode.tithe)
        .firstOrNull;
    final rows = l.summary(c);
    final titheRow = tithe == null ? null : rows[tithe.id];
    final tithePaid = l.facts.any(
      (f) =>
          f.envelopeId == tithe?.id &&
          f.minor < 0 &&
          f.kind == 'ENVELOPE' &&
          l.attributed(f) == c,
    );
    return CycleReport(
      cycle: c,
      envelopes: envelopes,
      rows: rows,
      closure: closure,
      revised: closure == null ? null : l.summary(c, assign: l.byDate),
      late: l.lateIn(c),
      titheReminder:
          titheRow != null && titheRow.closing > BigInt.zero && !tithePaid,
      firstOpen: l.firstOpen(),
      today: today(),
    );
  }

  /// Cycle à clôturer maintenant : le premier non clôturé, s'il est
  /// terminé ; sinon `null`.
  Future<Cycle?> closableCycle(String ownerId) async {
    final open = (await _ledgerOf(ownerId)).firstOpen();
    return open != null && open.end < today() ? open : null;
  }

  /// Proposition de clôture (D-1, D-2) : versements vers Savings du reste
  /// positif de chaque enveloppe TO_SAVINGS, par portefeuille ; déficits.
  Future<ClosureProposal?> proposal(String ownerId) async {
    final c = await closableCycle(ownerId);
    if (c == null) return null;
    final l = await _ledgerOf(ownerId);
    final rules = await _cycles.carryRules(ownerId);
    final sweeps = <Sweep>[];
    l.positionsAtEnd(c).forEach((k, v) {
      final (wallet, envelope) = k;
      if (envelope != null &&
          rules[envelope] == CarryRule.toSavings &&
          v > BigInt.zero) {
        sweeps.add((
          walletId: wallet,
          envelopeId: envelope,
          amountMinor: v.toInt(),
        ));
      }
    });
    final summary = l.summary(c);
    return ClosureProposal(
      cycle: c,
      sweeps: sweeps,
      deficits: [
        for (final MapEntry(:key, :value) in summary.entries)
          if (key != null && value.closing < BigInt.zero) key,
      ],
      summary: summary,
    );
  }

  /// Clôture du cycle commençant à [cycleStart] (US-058, US-059).
  ///
  /// [sweeps] : versements validés par le propriétaire, chacun au plus égal
  /// au reste positif proposé (il peut en conserver une part, D-1).
  /// Les déficits sont reportés tels quels (D-2) ; [overrunCauses] les
  /// qualifie (AC-055-01). Aucun effet sur la trésorerie (INV-021) ;
  /// rejouée avec la même clé, sans double report (INV-032).
  Future<String> close({
    required String ownerId,
    required String idempotencyKey,
    required CivilDay cycleStart,
    required List<Sweep> sweeps,
    Map<String, OverrunCause> overrunCauses = const {},
  }) {
    final ordered = [...sweeps]
      ..sort(
        (a, b) => '${a.walletId}/${a.envelopeId}'.compareTo(
          '${b.walletId}/${b.envelopeId}',
        ),
      );
    final causes = overrunCauses.keys.toList()..sort();
    return runBudgetCommand(
      receipts: _budget,
      ledger: _ledger,
      unitOfWork: _uow,
      clock: _clock,
      ownerId: ownerId,
      key: idempotencyKey,
      payload: {
        'command': 'close_cycle',
        'version': '1',
        'owner_id': ownerId,
        'cycle_start': '$cycleStart',
        'sweeps': [
          for (final s in ordered)
            '${s.walletId}/${s.envelopeId}=${s.amountMinor}',
        ].join(','),
        'causes': [for (final k in causes) '$k=${overrunCauses[k]!.code}']
            .join(','),
      },
      action: () async {
        final c = await closableCycle(ownerId);
        if (c == null || c.start != cycleStart) {
          throw const BudgetException(BudgetErrorCode.cycleNotClosable);
        }
        final l = await _ledgerOf(ownerId);
        final rules = await _cycles.carryRules(ownerId);
        final ends = l.positionsAtEnd(c);
        final seen = <(String, String)>{};
        for (final s in sweeps) {
          final available = ends[(s.walletId, s.envelopeId)] ?? BigInt.zero;
          if (rules[s.envelopeId] != CarryRule.toSavings ||
              s.amountMinor < 0 ||
              BigInt.from(s.amountMinor) > available ||
              !seen.add((s.walletId, s.envelopeId))) {
            throw const BudgetException(BudgetErrorCode.invalidClosure);
          }
        }
        final summary = l.summary(c);
        for (final k in overrunCauses.keys) {
          if ((summary[k]?.closing ?? BigInt.zero) >= BigInt.zero) {
            throw const BudgetException(BudgetErrorCode.invalidClosure);
          }
        }
        final savings = (await _budget.envelopes(ownerId))
            .firstWhere((e) => e.code == EnvelopeCode.savings);
        BigInt positiveEnd(String envelope) => ends.entries
            .where((e) => e.key.$2 == envelope && e.value > BigInt.zero)
            .fold(BigInt.zero, (t, e) => t + e.value);
        BigInt swept(String envelope) => sweeps
            .where((s) => s.envelopeId == envelope)
            .fold(BigInt.zero, (t, s) => t + BigInt.from(s.amountMinor));
        final lines = [
          for (final MapEntry(:key, :value) in summary.entries)
            ClosureLine(
              envelopeId: key,
              opening: value.opening,
              inflows: value.inflows,
              outflows: value.outflows,
              toSavings: key != null && rules[key] == CarryRule.toSavings
                  ? swept(key)
                  : BigInt.zero,
              retained: key != null && rules[key] == CarryRule.toSavings
                  ? positiveEnd(key) - swept(key)
                  : BigInt.zero,
              overrunCause: key == null ? null : overrunCauses[key],
            ),
        ];
        final at = _clock();
        final closureId = await _cycles.insertClosure(
          ownerId: ownerId,
          cycle: c,
          closedAt: at,
          lines: lines,
        );
        for (final s in ordered) {
          if (s.amountMinor == 0) continue;
          final movement = await _budget.insertReallocation(
            ownerId: ownerId,
            walletId: s.walletId,
            fromEnvelopeId: s.envelopeId,
            toEnvelopeId: savings.id,
            amountMinor: s.amountMinor,
            note: 'Clôture du cycle ${c.start} – ${c.end} : reste vers Savings',
            at: at,
          );
          await _cycles.linkClosureMovement(
            ownerId: ownerId,
            closureId: closureId,
            movementId: movement,
          );
        }
        return closureId;
      },
    );
  }

  /// Nouveau jour de début (1 à 28), appliqué à partir du cycle suivant le
  /// cycle en cours ; un seul changement en attente (RM-014).
  Future<CivilDay> changeStartDay({
    required String ownerId,
    required String idempotencyKey,
    required int startDay,
  }) async {
    if (startDay < 1 || startDay > 28) {
      throw const BudgetException(BudgetErrorCode.invalidStartDay);
    }
    final result = await runBudgetCommand(
      receipts: _budget,
      ledger: _ledger,
      unitOfWork: _uow,
      clock: _clock,
      ownerId: ownerId,
      key: idempotencyKey,
      payload: {
        'command': 'change_cycle_start_day',
        'version': '1',
        'owner_id': ownerId,
        'start_day': '$startDay',
      },
      action: () async {
        final cal = await calendar(ownerId);
        final now = today();
        if (cal.settings.any((s) => s.effectiveFrom > now)) {
          throw const BudgetException(BudgetErrorCode.cycleChangePending);
        }
        final from = cal.next(cal.cycleOf(now)).start;
        await _cycles.insertSetting(
          ownerId: ownerId,
          startDay: startDay,
          effectiveFrom: from,
          at: _clock(),
        );
        return '$from';
      },
    );
    return CivilDay.parse(result);
  }

  Future<List<ClosureRecord>> closures(String ownerId) =>
      _cycles.closures(ownerId);

  Future<List<DerogationRecord>> derogations(String ownerId) =>
      _cycles.derogations(ownerId);
}

final class CycleReport {
  const CycleReport({
    required this.cycle,
    required this.envelopes,
    required this.rows,
    required this.closure,
    required this.revised,
    required this.late,
    required this.titheReminder,
    required this.firstOpen,
    required this.today,
  });

  final Cycle cycle;
  final List<Envelope> envelopes;

  /// Par enveloppe (`null` : non affecté).
  final Map<String?, ClosureLine> rows;

  /// Bilan figé si le cycle est clôturé.
  final ClosureRecord? closure;

  /// Bilan révisé par date réelle (opérations tardives comprises), à
  /// afficher à côté du bilan figé (D-3).
  final Map<String?, ClosureLine>? revised;

  /// Lignes tardives comptées dans ce cycle.
  final List<LineFact> late;

  /// Dîme réservée et non versée pendant ce cycle (rappel, RM-024).
  final bool titheReminder;
  final Cycle? firstOpen;
  final CivilDay today;

  bool get isCurrent => cycle.contains(today);

  MoneyAggregate total(Iterable<BigInt> v) =>
      MoneyAggregate(v.fold(BigInt.zero, (t, x) => t + x), Currency.xaf);
}

final class ClosureProposal {
  const ClosureProposal({
    required this.cycle,
    required this.sweeps,
    required this.deficits,
    required this.summary,
  });

  final Cycle cycle;
  final List<Sweep> sweeps;

  /// Enveloppes en déficit à la fin du cycle (reportées telles quelles).
  final List<String> deficits;
  final Map<String?, ClosureLine> summary;
}
