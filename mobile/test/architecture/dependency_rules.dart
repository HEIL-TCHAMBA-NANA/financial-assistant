import 'dart:io';

/// Règles de dépendance (ARCHITECTURE : presentation -> application ->
/// domain; infrastructure implémente les ports; core transverse).
///
/// Les chemins sont relatifs à `lib/` (ex. `features/wallets/domain/x.dart`).
const _pkg = 'package:financial_assistant/';

/// Paquets interdits dans une couche `domain` : le domaine reste du Dart pur.
const _frameworkPrefixes = [
  'package:flutter/',
  'package:flutter_riverpod/',
  'package:riverpod/',
  'package:go_router/',
  'package:drift/',
  'package:drift_flutter/',
  'dart:io',
  'dart:ui',
];

const _layers = ['domain', 'application', 'infrastructure', 'presentation'];

/// Couches qu'une couche donnée n'a pas le droit d'importer.
const _forbiddenLayers = {
  'domain': ['application', 'infrastructure', 'presentation'],
  'application': ['infrastructure', 'presentation'],
  'infrastructure': ['presentation'],
  'presentation': <String>[],
};

/// Renvoie les violations sous forme lisible `fichier -> import (règle)`.
List<String> findViolations(Map<String, List<String>> importsByFile) {
  final violations = <String>[];
  importsByFile.forEach((file, imports) {
    final from = _locate(file);
    for (final import in imports) {
      if (!import.startsWith('package:') && !import.startsWith('dart:')) {
        violations.add('$file -> $import (import relatif interdit)');
        continue;
      }
      final target = import.startsWith(_pkg)
          ? _locate(import.substring(_pkg.length))
          : null;

      if (from.area == 'core' && target != null && target.area != 'core') {
        violations.add('$file -> $import (core ne dépend que de core)');
      }
      final isPure = from.layer == 'domain' || isPureDartPath(file);
      if (isPure && _frameworkPrefixes.any(import.startsWith)) {
        violations.add('$file -> $import (domain sans framework)');
      }
      if (from.area != 'features') continue;

      if (target == null) continue;
      if (target.area == 'app') {
        violations.add('$file -> $import (features ne dépend pas de app)');
      }
      if (target.area == 'features') {
        if (target.feature == from.feature) {
          if (_forbiddenLayers[from.layer]?.contains(target.layer) ?? false) {
            violations.add(
              '$file -> $import (${from.layer} ne dépend pas de ${target.layer})',
            );
          }
        } else if (target.layer != 'domain') {
          violations.add(
            '$file -> $import (entre modules : domain public seulement)',
          );
        }
      }
    }
  });
  return violations;
}

/// Code transverse soumis aux mêmes contraintes qu'un domaine (Dart pur).
const pureCorePrefixes = ['core/money/'];

bool isPureDartPath(String path) =>
    pureCorePrefixes.any(path.startsWith) || _locate(path).layer == 'domain';

final class _Location {
  const _Location(this.area, this.feature, this.layer);
  final String area;
  final String? feature;
  final String? layer;
}

_Location _locate(String path) {
  final parts = path.split('/');
  final area = parts.length > 1 ? parts.first : 'root';
  if (area != 'features' || parts.length < 3) {
    return _Location(area, null, null);
  }
  final layer = _layers.contains(parts[2]) ? parts[2] : null;
  return _Location(area, parts[1], layer);
}

final _importPattern = RegExp(
  r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);

/// Lit les imports réels de `lib/`, fichiers générés exclus.
Map<String, List<String>> readImports(Directory lib) {
  final result = <String, List<String>>{};
  for (final entity in lib.listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    if (entity.path.endsWith('.g.dart')) continue;
    final relative = entity.path
        .substring(lib.path.length + 1)
        .replaceAll(r'\', '/');
    result[relative] = _importPattern
        .allMatches(entity.readAsStringSync())
        .map((m) => m.group(1)!)
        .toList();
  }
  return result;
}
