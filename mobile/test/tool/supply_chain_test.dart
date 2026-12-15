import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/security/supply_chain.dart';

/// ADR-071 : politique de l'environnement de compilation et filtrage des
/// paquets Dart distribués. Données fictives.
String osv(List<(String id, String pkg, String severity)> vulns) => jsonEncode({
  'results': [
    {
      'packages': [
        for (final v in vulns)
          {
            'package': {'name': v.$2, 'version': '1.0', 'ecosystem': 'Maven'},
            'groups': [
              {
                'ids': [v.$1],
                'aliases': [v.$1],
                'max_severity': v.$3,
              },
            ],
          },
      ],
    },
  ],
});

String exception(String id, String until, {String pkg = 'a:b@1.0'}) =>
    jsonEncode([
      {
        'id': id,
        'packages': [pkg],
        'justification':
            'Outil non exécuté dans la chaîne de build, absent de l\'APK.',
        'exploitability': 'Aucun serveur ni entrée hostile dans la chaîne.',
        'compensating_measures': 'Scan bloquant des composants distribués.',
        'reevaluate_by': until,
      },
    ]);

final today = DateTime.utc(2026, 12, 6);

void main() {
  group('politique de compilation', () {
    test('critique sans exception : bloquant', () {
      final r = evaluateBuildPolicy(
        osvJson: osv([('GHSA-1', 'a:b', '9.3')]),
        exceptionsJson: '[]',
        today: today,
      );
      expect(r.blocking, hasLength(1));
    });

    test('critique avec exception valide : rapporté, non bloquant', () {
      final r = evaluateBuildPolicy(
        osvJson: osv([('GHSA-1', 'a:b', '9.3'), ('GHSA-2', 'c:d', '8.9')]),
        exceptionsJson: exception('GHSA-1', '2027-01-06'),
        today: today,
      );
      expect(r.blocking, isEmpty);
      expect(r.report, contains('GHSA-2'));
      expect(r.report, contains('jusqu\'au 2027-01-06'));
    });

    test('même avis dans un autre composant : bloquant', () {
      final r = evaluateBuildPolicy(
        osvJson: osv([('GHSA-1', 'x:y', '9.3')]),
        exceptionsJson: exception('GHSA-1', '2027-01-06'),
        today: today,
      );
      expect(r.blocking.single, contains('x:y@1.0'));
    });

    test('exception expirée : bloquant', () {
      final r = evaluateBuildPolicy(
        osvJson: osv([('GHSA-1', 'a:b', '9.3')]),
        exceptionsJson: exception('GHSA-1', '2026-12-05'),
        today: today,
      );
      expect(r.blocking.single, contains('expirée'));
    });

    test('exception valable jusqu\'au jour inclus', () {
      final r = evaluateBuildPolicy(
        osvJson: osv([('GHSA-1', 'a:b', '9.3')]),
        exceptionsJson: exception('GHSA-1', '2026-12-06'),
        today: today,
      );
      expect(r.blocking, isEmpty);
    });

    test('exception sans justification : bloquant', () {
      final r = evaluateBuildPolicy(
        osvJson: osv([('GHSA-1', 'a:b', '9.3')]),
        exceptionsJson: jsonEncode([
          {
            'id': 'GHSA-1',
            'justification': 'ok',
            'reevaluate_by': '2027-01-06',
          },
        ]),
        today: today,
      );
      // Exception rejetée, donc l'alerte critique n'est plus couverte.
      expect(r.blocking, hasLength(2));
      expect(r.blocking, contains(contains('mal formée')));
      expect(r.blocking, contains(contains('critique sans exception')));
    });

    test('exception sans mesures compensatoires : bloquant', () {
      final r = evaluateBuildPolicy(
        osvJson: osv([('GHSA-1', 'a:b', '9.3')]),
        exceptionsJson: jsonEncode([
          {
            'id': 'GHSA-1',
            'packages': ['a:b@1.0'],
            'justification': 'Outil non exécuté dans la chaîne de build.',
            'exploitability': 'Aucune entrée hostile dans la chaîne de build.',
            'reevaluate_by': '2027-01-06',
          },
        ]),
        today: today,
      );
      expect(r.blocking, contains(contains('mal formée')));
    });

    test('résumé : occurrences critiques distinguées des avis critiques', () {
      final r = evaluateBuildPolicy(
        osvJson: File('test/tool/osv_build_fixture.json').readAsStringSync(),
        exceptionsJson: File('tool/security/build-vuln-exceptions.json')
            .readAsStringSync(),
        today: today,
      );
      expect(r.summary, contains('4 occurrences critiques (3 avis critiques)'));
    });

    test('élevée (< 9.0) : rapportée sans bloquer', () {
      final r = evaluateBuildPolicy(
        osvJson: osv([('GHSA-3', 'e:f', '8.99')]),
        exceptionsJson: '[]',
        today: today,
      );
      expect(r.blocking, isEmpty);
      expect(r.summary, contains('1 alertes'));
    });

    test('résultat OSV illisible : erreur (fail closed)', () {
      expect(
        () => evaluateBuildPolicy(
          osvJson: '{"oops": 1}',
          exceptionsJson: '[]',
          today: today,
        ),
        throwsFormatException,
      );
    });

    test('fichier d\'exceptions réel : valide et justifié', () {
      final r = evaluateBuildPolicy(
        osvJson: File('test/tool/osv_build_used_fixture.json')
            .readAsStringSync(),
        exceptionsJson: File('tool/security/build-vuln-exceptions.json')
            .readAsStringSync(),
        today: today,
      );
      expect(r.blocking, isEmpty);
    });
  });

  group('paquets Dart distribués', () {
    const lock = '''
# Generated by pub
packages:
  drift:
    dependency: "direct main"
    description:
      name: drift
    version: "2.35.4"
  build_runner:
    dependency: "direct dev"
    version: "2.17.1"
  uuid:
    dependency: "direct main"
    version: "4.6.0"
sdks:
  dart: ">=3.13.2 <4.0.0"
''';

    test('liste --no-dev analysée, racine exclue', () {
      expect(
        parseDepsList(
          'Dart SDK 3.13.2\nfinancial_assistant 0.0.1+1\n\n'
          'dependencies:\n- drift 2.35.4\n- uuid 4.6.0\n',
        ),
        {'drift', 'uuid'},
      );
    });

    test('filtrage : dépendances de développement retirées', () {
      final out = filterPubspecLock(lock, {'drift', 'uuid'});
      expect(out, contains('  drift:'));
      expect(out, contains('  uuid:'));
      expect(out, isNot(contains('build_runner')));
      expect(out, contains('sdks:'));
      expect(out, contains('      name: drift'));
    });
  });
}
