import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/database/app_database.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/accounting/domain/account.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_error.dart';
import 'package:financial_assistant/features/accounting/domain/commands.dart';
import 'package:financial_assistant/features/accounting/infrastructure/sqlite_accounting_ledger.dart';

import '../../support/gen.dart';

/// US-016 (partiel) : sur des suites aléatoires d'écritures, de rejeux et
/// de contre-passations, la balance reste nulle (INV-001) et chaque solde
/// égale un modèle indépendant calculé en BigInt (INV-004, INV-031).
void main() {
  test(
    'propriété : balance nulle et soldes = modèle (graine $propertySeed)',
    () async {
      final gen = Gen(propertySeed);
      for (var run = 0; run < 15; run++) {
        final db = AppDatabase.inMemory();
        try {
          await _run(gen, db, run);
        } finally {
          await db.close();
        }
      }
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
}

Future<void> _run(Gen gen, AppDatabase db, int run) async {
  final ledger = SqliteAccountingLedger(db);
  const xaf = Currency.xaf;
  final owner = await ledger.createOwner();
  final generic = await ledger.ensureGenericAccounts(owner, xaf);
  final accounts = <Account>[
    ...generic.values,
    for (var i = 0; i < 3; i++)
      await ledger.openAccount(
        ownerId: owner,
        function: AccountFunction.wallet,
        currency: xaf,
      ),
  ];
  // Modèle : débits − crédits par compte, en BigInt.
  final model = {for (final a in accounts) a.id: BigInt.zero};
  final posted = <String, List<PostingLine>>{};
  final reversed = <String>{};
  final commands = <(PostEntryCommand, String)>[];
  var seq = 0;

  void apply(List<PostingLine> lines, {bool invert = false}) {
    for (final l in lines) {
      final debit = (l.side == PostingSide.debit) != invert;
      final v = BigInt.from(l.amount.minor);
      model[l.accountId] = model[l.accountId]! + (debit ? v : -v);
    }
  }

  for (var step = 0; step < 40; step++) {
    final choice = gen.intInRange(0, 9);
    if (choice < 6 || posted.isEmpty) {
      // Écriture équilibrée aléatoire : n débits répartis, 1 à 3 crédits.
      final total = gen.intInRange(1, 1000000);
      final debits = gen.intInRange(1, 3);
      final lines = <PostingLine>[];
      var left = total;
      for (var i = 0; i < debits; i++) {
        final part = i == debits - 1
            ? left
            : gen.intInRange(1, left - (debits - 1 - i));
        left -= part;
        lines.add(
          PostingLine(
            accountId: accounts[gen.intInRange(0, accounts.length - 1)].id,
            side: PostingSide.debit,
            amount: Money(part, xaf),
          ),
        );
      }
      lines.add(
        PostingLine(
          accountId: accounts[gen.intInRange(0, accounts.length - 1)].id,
          side: PostingSide.credit,
          amount: Money(total, xaf),
        ),
      );
      final cmd = PostEntryCommand(
        ownerId: owner,
        idempotencyKey: 'p-$run-${seq++}-key',
        occurredAt: DateTime.utc(2026, 12, 6),
        currency: xaf,
        lines: lines,
      );
      final r = await ledger.post(cmd);
      apply(lines);
      posted[r.transactionId] = lines;
      commands.add((cmd, r.transactionId));
    } else if (choice < 8) {
      // Rejeu d'une commande déjà traitée : aucun effet.
      final (cmd, tx) = commands[gen.intInRange(0, commands.length - 1)];
      final r = await ledger.post(cmd);
      expect(r.replayed, isTrue);
      expect(r.transactionId, tx);
    } else {
      final ids = posted.keys.toList();
      final target = ids[gen.intInRange(0, ids.length - 1)];
      final cmd = ReverseTransactionCommand(
        ownerId: owner,
        idempotencyKey: 'r-$run-${seq++}-key',
        transactionId: target,
        occurredAt: DateTime.utc(2026, 12, 6),
      );
      if (reversed.contains(target)) {
        await expectLater(
          ledger.reverse(cmd),
          throwsA(
            isA<AccountingException>().having(
              (e) => e.code,
              'code',
              AccountingErrorCode.alreadyReversed,
            ),
          ),
        );
      } else {
        await ledger.reverse(cmd);
        apply(posted[target]!, invert: true);
        reversed.add(target);
      }
    }
  }

  var trial = BigInt.zero;
  for (final a in accounts) {
    final normal = (await ledger.balanceOf(owner, a.id)).minor;
    final debitMinusCredit = a.family.debitNormal ? normal : -normal;
    expect(
      debitMinusCredit,
      model[a.id],
      reason: 'graine $propertySeed, exécution $run, compte ${a.function.code}',
    );
    trial += debitMinusCredit;
  }
  expect(trial, BigInt.zero, reason: 'balance (INV-001), exécution $run');
}
