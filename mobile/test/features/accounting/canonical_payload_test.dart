import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/accounting/domain/canonical_payload.dart';
import 'package:financial_assistant/features/accounting/domain/commands.dart';

/// ADR-068 : représentation canonique et empreinte. Les vecteurs croisés
/// avec Python sont dans contracts/scenarios/canonical (CANON-001…003).
void main() {
  test('clés triées, JSON compact', () {
    expect(
      canonicalJson(<String, Object>{
        'b': 'x',
        'a': <Object>['1', '2'],
        'c': <String, Object>{'z': 'y', 'y': 'z'},
      }),
      '{"a":["1","2"],"b":"x","c":{"y":"z","z":"y"}}',
    );
  });

  test('seuls " et \\ sont échappés', () {
    expect(canonicalJson(r'a"b\c/d'), r'"a\"b\\c/d"');
  });

  test('valeurs non canoniques refusées', () {
    for (final bad in <Object>[
      1,
      1.5,
      true,
      'é',
      'tab\t',
      <String, Object>{'Bad': 'x'},
      <String, Object>{'1a': 'x'},
    ]) {
      expect(() => canonicalJson(bad), throwsArgumentError, reason: '$bad');
    }
  });

  test('empreinte : SHA-256 hexadécimal minuscule (vecteur connu)', () {
    // sha256("{}") calculé indépendamment.
    expect(
      payloadHash(<String, Object>{}),
      '44136fa355b3678a1146ad16f7e8649e94fb4fc21fe77e8310c060f61caaff8a',
    );
  });

  group('charge d\'une écriture', () {
    PostEntryCommand cmd({
      int amount = 537,
      String key = 'key-000001',
      DateTime? at,
      bool swap = false,
    }) {
      final lines = [
        PostingLine(
          accountId: 'a',
          side: PostingSide.debit,
          amount: Money(amount, Currency.xaf),
        ),
        PostingLine(
          accountId: 'b',
          side: PostingSide.credit,
          amount: Money(amount, Currency.xaf),
        ),
      ];
      return PostEntryCommand(
        ownerId: 'o',
        idempotencyKey: key,
        occurredAt: at ?? DateTime.utc(2026, 12, 6, 10),
        currency: Currency.xaf,
        lines: swap ? lines.reversed.toList() : lines,
      );
    }

    String hash(PostEntryCommand c) => payloadHash(c.canonicalPayload());

    test('la clé d\'idempotence n\'entre pas dans l\'empreinte', () {
      expect(hash(cmd(key: 'key-000002')), hash(cmd()));
    });

    test('montant, date et ordre des lignes changent l\'empreinte', () {
      final base = hash(cmd());
      expect(hash(cmd(amount: 538)), isNot(base));
      expect(hash(cmd(at: DateTime.utc(2026, 12, 6, 11))), isNot(base));
      expect(hash(cmd(swap: true)), isNot(base));
    });

    test('date : même instant en UTC ou en heure locale', () {
      final utc = DateTime.utc(2026, 12, 6, 10);
      expect(hash(cmd(at: utc.toLocal())), hash(cmd(at: utc)));
    });
  });
}
