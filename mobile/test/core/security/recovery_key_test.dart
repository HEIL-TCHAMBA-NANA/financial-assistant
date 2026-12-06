import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/security/lock_policy.dart';
import 'package:financial_assistant/core/security/recovery_key.dart';

/// Clé de récupération (plan du lot 5, §3). Les vecteurs de référence,
/// calculés en Python, sont dans contracts/scenarios/recovery_key/.
void main() {
  final seq = RecoveryKey(Uint8List.fromList(List.generate(32, (i) => i)));

  test('format : 55 caractères, 11 groupes de 5, alphabet de Crockford', () {
    expect(seq.encoded, hasLength(55));
    expect(seq.groups, hasLength(11));
    expect(seq.groups.every((g) => g.length == 5), isTrue);
    expect(seq.display.split('-'), seq.groups);
    expect(RegExp(r'^[0-9A-HJKMNP-TV-Z]+$').hasMatch(seq.encoded), isTrue);
    expect(
      seq.display,
      '000G4-0R40M-30E20-9185G-R38E1-W8124-GK2GA-HC5RR-'
      '34D1P-70X3R-FP638',
    );
  });

  test('aller-retour sur 2 000 clés aléatoires (graine fixe)', () {
    final r = Random(20261206);
    for (var i = 0; i < 2000; i++) {
      final k = RecoveryKey.generate(r);
      expect(RecoveryKey.parse(k.display).hex, k.hex);
      expect(RecoveryKey.parse(k.encoded.toLowerCase()).hex, k.hex);
    }
  });

  test('toute faute de frappe sur un seul caractère est détectée '
      '(clé de référence, 55 × 31 substitutions)', () {
    var detected = 0;
    var total = 0;
    for (var pos = 0; pos < 55; pos++) {
      for (final c in RecoveryKey.alphabet.split('')) {
        if (c == seq.encoded[pos]) continue;
        total++;
        final typo = seq.encoded.replaceRange(pos, pos + 1, c);
        try {
          RecoveryKey.parse(typo);
        } on ChecksumMismatch {
          detected++;
        }
      }
    }
    // Probabilité de non-détection 1/65 536 par faute : sur 1 705 essais,
    // l'absence totale de faux positif est attendue pour ce vecteur.
    expect(detected, total);
  });

  test('erreurs de saisie : position, groupe, longueur', () {
    final bad = '${seq.encoded.substring(0, 12)}U${seq.encoded.substring(13)}';
    expect(
      () => RecoveryKey.parse(bad),
      throwsA(
        isA<InvalidCharacter>()
            .having((e) => e.position, 'position', 13)
            .having((e) => e.group, 'groupe', 3)
            .having((e) => e.character, 'caractère', 'U'),
      ),
    );
    expect(
      () => RecoveryKey.parse(seq.encoded.substring(0, 50)),
      throwsA(isA<WrongLength>().having((e) => e.actual, 'longueur', 50)),
    );
    expect(() => RecoveryKey.parse(''), throwsA(isA<WrongLength>()));
  });

  test('confirmation d\'un groupe : casse et substitutions tolérées', () {
    final g = seq.groups[3]; // 9185G
    expect(seq.groupMatches(4, g.toLowerCase()), isTrue);
    expect(seq.groupMatches(4, g.replaceAll('1', 'l')), isTrue);
    expect(seq.groupMatches(4, '00000'), isFalse);
  });

  test('empreinte stable, distincte de la clé ; toString masqué', () {
    expect(seq.fingerprint, '28ab460b44e560cf');
    expect(seq.toString(), isNot(contains(seq.hex)));
    expect(seq.toString(), isNot(contains(seq.encoded)));
  });

  group('délai de verrouillage', () {
    test('valeurs autorisées ; aucune valeur « jamais »', () {
      expect(LockTimeout.values.map((t) => t.seconds), [0, 30, 60, 120, 300]);
      expect(LockTimeout.defaultValue.seconds, 60);
    });

    test('valeur stockée inconnue ou altérée → défaut (jamais plus long)', () {
      expect(LockTimeout.fromStored('30'), LockTimeout.s30);
      expect(LockTimeout.fromStored(null), LockTimeout.m1);
      expect(LockTimeout.fromStored('999999'), LockTimeout.m1);
      expect(LockTimeout.fromStored('-1'), LockTimeout.m1);
      expect(LockTimeout.fromStored('abc'), LockTimeout.m1);
    });

    test('seuil inclusif', () {
      expect(
        LockTimeout.m1.shouldLockAfter(const Duration(seconds: 59)),
        isFalse,
      );
      expect(
        LockTimeout.m1.shouldLockAfter(const Duration(seconds: 60)),
        isTrue,
      );
      expect(LockTimeout.immediate.shouldLockAfter(Duration.zero), isTrue);
    });
  });
}
