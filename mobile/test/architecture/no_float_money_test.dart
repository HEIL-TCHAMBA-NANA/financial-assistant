import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'dependency_rules.dart';

/// ADR-052 : aucun flottant dans le code monétaire et les domaines.
/// En Dart, `/` produit toujours un double : seule `~/` est autorisée.
final _forbidden = <String, RegExp>{
  'double': RegExp(r'\bdouble\b'),
  'num': RegExp(r'\bnum\b'),
  'toDouble': RegExp(r'\btoDouble\('),
  'division /': RegExp(r'(?<![~/*])/(?![/*=])'),
  'arrondi flottant': RegExp(r'\.(round|floor|ceil|truncate)\('),
};

/// Retire commentaires et chaînes simples pour ne scanner que le code.
String _codeOnly(String source) => source
    .split('\n')
    .map((l) => l.replaceFirst(RegExp(r'//.*$'), ''))
    .join('\n')
    .replaceAll(RegExp(r"r?'[^'\n]*'"), "''");

List<String> findFloatUsages(Map<String, String> sources) => [
  for (final MapEntry(key: file, value: src) in sources.entries)
    for (final MapEntry(key: label, value: re) in _forbidden.entries)
      if (re.hasMatch(_codeOnly(src))) '$file : $label',
];

void main() {
  test('aucun flottant dans core/money et les couches domain', () {
    final sources = <String, String>{};
    final lib = Directory('lib');
    for (final f in lib.listSync(recursive: true).whereType<File>()) {
      final rel = f.path.substring(lib.path.length + 1).replaceAll(r'\', '/');
      if (rel.endsWith('.dart') && isPureDartPath(rel)) {
        sources[rel] = f.readAsStringSync();
      }
    }
    expect(sources, isNotEmpty);
    expect(findFloatUsages(sources), isEmpty);
  });

  test('le détecteur repère chaque forme interdite', () {
    for (final snippet in [
      'double x = 1;',
      'num y = 2;',
      'final z = a.toDouble();',
      'final r = a / b;',
      'final q = (a * b).round();',
    ]) {
      expect(findFloatUsages({'f.dart': snippet}), isNotEmpty, reason: snippet);
    }
    expect(
      findFloatUsages({
        'f.dart': "final q = a ~/ b; // a / b\n/// doc / x\nfinal s = 'a/b';",
      }),
      isEmpty,
    );
  });
}
