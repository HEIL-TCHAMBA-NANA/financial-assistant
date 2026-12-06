import 'dart:convert';
import 'dart:io';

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

  group('Unicode : refusé plutôt que normalisé', () {
    // Une normalisation (NFC/NFD) devrait être reproduite à l'identique en
    // Python ; le refus élimine cette source de divergence (ADR-068).
    for (final (label, value) in [
      ('é précomposé (NFC)', 'é'),
      ('e + accent combinant (NFD)', 'é'),
      ('espace insécable', 'a b'),
      ('espace de largeur nulle', 'a​b'),
      ('emoji (paire de substitution)', '\u{1F4B0}'),
      ('substitut isolé', String.fromCharCode(0xD800)),
      ('DEL (0x7F)', '\u007f'),
      ('retour à la ligne', 'a\nb'),
    ]) {
      test(label, () {
        expect(() => canonicalJson(value), throwsArgumentError);
        expect(
          () => canonicalJson(<String, Object>{'k': value}),
          throwsArgumentError,
        );
      });
    }

    test('clé non ASCII refusée', () {
      expect(
        () => canonicalJson(<String, Object>{'clé': 'x'}),
        throwsArgumentError,
      );
    });

    test('bornes ASCII imprimables acceptées : espace et ~', () {
      expect(canonicalJson(' ~'), '" ~"');
    });
  });

  group('dates et montants sérialisés', () {
    PostEntryCommand at(DateTime t, {int amount = 537}) => PostEntryCommand(
      ownerId: 'o',
      idempotencyKey: 'key-000001',
      occurredAt: t,
      currency: Currency.xaf,
      lines: [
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
      ],
    );

    String field(PostEntryCommand c, String name) =>
        c.canonicalPayload()[name]! as String;

    test('date : millisecondes UTC en chaîne décimale', () {
      expect(
        field(at(DateTime.utc(2026, 12, 6, 10)), 'occurred_at_ms'),
        '1796551200000',
      );
      expect(field(at(DateTime.utc(1970)), 'occurred_at_ms'), '0');
      expect(
        field(
          at(DateTime.utc(1969, 12, 31, 23, 59, 59, 999)),
          'occurred_at_ms',
        ),
        '-1',
      );
    });

    test('date : microsecondes tronquées (documenté), fuseau indifférent', () {
      final base = DateTime.utc(2026, 12, 6, 10, 0, 0, 123);
      final micro = DateTime.utc(2026, 12, 6, 10, 0, 0, 123, 999);
      expect(
        field(at(micro), 'occurred_at_ms'),
        field(at(base), 'occurred_at_ms'),
      );
      expect(
        payloadHash(at(base.toLocal()).canonicalPayload()),
        payloadHash(at(base).canonicalPayload()),
      );
    });

    test('montant : entier décimal sans exposant, zéro initial ni signe', () {
      final lines =
          (at(
                    DateTime.utc(2026),
                    amount: Money.maxAbsMinor,
                  ).canonicalPayload()['lines']!
                  as List<Object>)
              .cast<Map<String, Object>>();
      expect(lines.map((l) => l['amount']), [
        '1000000000000000',
        '1000000000000000',
      ]);
      final one =
          (at(DateTime.utc(2026), amount: 1).canonicalPayload()['lines']!
                  as List<Object>)
              .cast<Map<String, Object>>();
      expect(one.first['amount'], '1');
    });

    test('commande Dart = vecteur Python CANON-001, octet pour octet', () {
      final scenario = jsonDecode(
        File('../contracts/scenarios/canonical/CANON-001.json')
            .readAsStringSync(),
      ) as Map<String, Object?>;
      final expected = scenario['expected']! as Map<String, Object?>;
      final cmd = PostEntryCommand(
        ownerId: '11111111-1111-4111-8111-111111111111',
        idempotencyKey: 'any-key-01',
        occurredAt: DateTime.utc(2026, 12, 6, 10),
        currency: Currency.xaf,
        lines: [
          PostingLine(
            accountId: '22222222-2222-4222-8222-222222222222',
            side: PostingSide.debit,
            amount: Money(537, Currency.xaf),
          ),
          PostingLine(
            accountId: '33333333-3333-4333-8333-333333333333',
            side: PostingSide.credit,
            amount: Money(537, Currency.xaf),
          ),
        ],
      );
      expect(canonicalJson(cmd.canonicalPayload()), expected['canonical']);
      expect(payloadHash(cmd.canonicalPayload()), expected['sha256']);
    });
  });

  group('texte libre (CanonicalText, ADR-070)', () {
    String text(String v) => canonicalJson(CanonicalText(v));

    test('Unicode conservé sans normalisation, échappé comme Python', () {
      const nfc = '\u00e9';
      const nfd = 'e\u0301';
      expect(text(nfc), r'"\u00e9"');
      expect(text(nfd), r'"e\u0301"');
      expect(text('\u{1F4B0}'), r'"\ud83d\udcb0"');
      expect(text(nfc), isNot(text(nfd)), reason: 'NFC différent de NFD');
    });

    test('contrôles : formes courtes, DEL et U+2028 échappés', () {
      expect(text('\b\f\n\r\t'), r'"\b\f\n\r\t"');
      expect(text('\u0000\u001f\u007f\u2028'), r'"\u0000\u001f\u007f\u2028"');
      expect(text(r'a"b\c'), r'"a\"b\\c"');
    });

    test('sortie strictement ASCII', () {
      final out = text('\u00c9pargne \u2013 caisse \u{1F4B0} \u0645\u062d');
      expect(out.codeUnits.every((u) => u >= 0x20 && u <= 0x7E), isTrue);
    });

    test('substituts isolés refusés (haut, bas, inversés)', () {
      for (final bad in [
        String.fromCharCode(0xD800),
        String.fromCharCode(0xDC00),
        'a${String.fromCharCode(0xD800)}b',
        String.fromCharCodes([0xDC00, 0xD800]),
      ]) {
        expect(() => text(bad), throwsArgumentError);
      }
    });

    test('le texte n\'élargit pas les champs techniques', () {
      expect(() => canonicalJson('\u00e9'), throwsArgumentError);
      expect(
        canonicalJson(<String, Object>{
          'id': 'abc',
          'label': const CanonicalText('Caisse n\u00b01'),
        }),
        r'{"id":"abc","label":"Caisse n\u00b01"}',
      );
    });
  });
}
