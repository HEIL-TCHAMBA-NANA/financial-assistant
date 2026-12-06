// Outil de chaîne d'approvisionnement (ADR-071), sans dépendance externe.
//
//   dart run tool/security/supply_chain.dart distributed-lock \
//       <pubspec.lock> <deps-no-dev.txt> <sortie/pubspec.lock>
//     Filtre pubspec.lock pour ne garder que les paquets hors dépendances de
//     développement (`dart pub deps --no-dev --style=list`).
//
//   dart run tool/security/supply_chain.dart build-policy \
//       <osv.json> <exceptions.json> <rapport.md> [AAAA-MM-JJ]
//     Rapport des vulnérabilités de l'environnement de compilation. Code de
//     sortie 1 si une vulnérabilité critique (CVSS >= 9.0) n'a pas
//     d'exception valide, si une exception est expirée ou mal formée, ou si
//     le résultat OSV est illisible (fail closed).
import 'dart:convert';
import 'dart:io';

/// Seuil « critique » (CVSS v3/v4, échelle FIRST).
const criticalThreshold = 9.0;

Future<void> main(List<String> args) async {
  try {
    switch (args) {
      case ['distributed-lock', final lock, final deps, final out]:
        final names = parseDepsList(File(deps).readAsStringSync());
        final filtered = filterPubspecLock(
          File(lock).readAsStringSync(),
          names,
        );
        File(out)
          ..createSync(recursive: true)
          ..writeAsStringSync(filtered);
        stdout.writeln('Paquets Dart distribués : ${names.length}');
      case ['build-policy', final osv, final exceptions, final report, ...]:
        final today = args.length > 4
            ? DateTime.parse(args[4])
            : DateTime.now().toUtc();
        final result = evaluateBuildPolicy(
          osvJson: File(osv).readAsStringSync(),
          exceptionsJson: File(exceptions).readAsStringSync(),
          today: today,
        );
        File(report)
          ..createSync(recursive: true)
          ..writeAsStringSync(result.report);
        stdout.write(result.summary);
        exitCode = result.blocking.isEmpty ? 0 : 1;
      default:
        stderr.writeln(
          'Usage : voir l\'en-tête de tool/security/supply_chain.dart',
        );
        exitCode = 2;
    }
  } on Object catch (e) {
    stderr.writeln('Échec (fail closed) : $e');
    exitCode = 1;
  }
}

/// Noms des paquets d'une sortie `dart pub deps --style=list` (lignes
/// `- nom version`). Le paquet racine (première ligne sans tiret) est exclu.
Set<String> parseDepsList(String text) => {
  for (final line in const LineSplitter().convert(text))
    if (RegExp(r'^- ([a-z0-9_]+) ').firstMatch(line) case final m?) m[1]!,
};

/// Garde dans un pubspec.lock les seules entrées de [names] ; le reste du
/// fichier (en-tête, section `sdks`) est conservé à l'identique.
String filterPubspecLock(String lock, Set<String> names) {
  final out = StringBuffer();
  var inPackages = false;
  var keep = true;
  for (final line in const LineSplitter().convert(lock)) {
    if (!line.startsWith(' ')) {
      inPackages = line == 'packages:';
      keep = true;
    } else if (inPackages && RegExp(r'^  [^ ]').hasMatch(line)) {
      keep = names.contains(line.trim().replaceAll(':', ''));
    }
    if (keep) out.writeln(line);
  }
  return out.toString();
}

final class Finding {
  const Finding(
    this.id,
    this.package,
    this.version,
    this.severity,
    this.aliases,
  );

  final String id;
  final String package;
  final String version;
  final double severity;
  final List<String> aliases;
}

final class PolicyResult {
  const PolicyResult(this.findings, this.blocking, this.report, this.summary);

  final List<Finding> findings;

  /// Motifs bloquants (vide si la politique est respectée).
  final List<String> blocking;
  final String report;
  final String summary;
}

/// Applique la politique de l'environnement de compilation (ADR-071).
PolicyResult evaluateBuildPolicy({
  required String osvJson,
  required String exceptionsJson,
  required DateTime today,
}) {
  final osv = jsonDecode(osvJson);
  if (osv is! Map<String, Object?> || osv['results'] is! List<Object?>) {
    throw const FormatException('résultat OSV illisible');
  }
  final findings = <Finding>[];
  for (final r
      in (osv['results']! as List<Object?>).cast<Map<String, Object?>>()) {
    final packages = (r['packages'] as List<Object?>? ?? const [])
        .cast<Map<String, Object?>>();
    for (final p in packages) {
      final pkg = p['package']! as Map<String, Object?>;
      for (final g
          in (p['groups'] as List<Object?>? ?? const [])
              .cast<Map<String, Object?>>()) {
        final ids = (g['ids']! as List<Object?>).cast<String>();
        findings.add(
          Finding(
            ids.first,
            pkg['name']! as String,
            pkg['version']! as String,
            double.tryParse('${g['max_severity'] ?? ''}') ?? 0,
            (g['aliases'] as List<Object?>? ?? const []).cast<String>(),
          ),
        );
      }
    }
  }

  final blocking = <String>[];
  final exceptions = <String, Map<String, Object?>>{};
  final rawExceptions = jsonDecode(exceptionsJson);
  if (rawExceptions is! List<Object?>) {
    throw const FormatException('fichier d\'exceptions illisible');
  }
  for (final e in rawExceptions.cast<Map<String, Object?>>()) {
    final id = e['id'];
    final until = DateTime.tryParse('${e['reevaluate_by']}');
    // Justification, analyse d'exploitabilité et mesures compensatoires
    // sont toutes exigées (décision du 6 décembre 2026).
    final texts = [
      for (final k in [
        'justification',
        'exploitability',
        'compensating_measures',
      ])
        '${e[k] ?? ''}'.trim(),
    ];
    final packages = e['packages'];
    if (id is! String ||
        until == null ||
        texts.any((t) => t.length < 20) ||
        packages is! List<Object?> ||
        packages.isEmpty) {
      blocking.add('exception mal formée : $e');
      continue;
    }
    if (!today.isBefore(until.add(const Duration(days: 1)))) {
      blocking.add('exception expirée le ${e['reevaluate_by']} : $id');
    }
    exceptions[id] = e;
  }

  final unique = <String, Finding>{};
  for (final f in findings) {
    unique.putIfAbsent('${f.id}|${f.package}@${f.version}', () => f);
  }
  for (final f in unique.values) {
    if (f.severity >= criticalThreshold && !_covers(exceptions[f.id], f)) {
      blocking.add(
        'critique sans exception : ${f.id} '
        '(${f.package}@${f.version}, ${f.severity})',
      );
    }
  }
  final unused = exceptions.keys.where(
    (id) => !findings.any((f) => f.id == id),
  );

  final report = StringBuffer()
    ..writeln('# Vulnérabilités de l\'environnement de compilation')
    ..writeln()
    ..writeln(
      'Date : ${today.toIso8601String().substring(0, 10)} — '
      'seuil bloquant : CVSS ≥ $criticalThreshold sans exception valide.',
    )
    ..writeln()
    ..writeln('| Avis | Paquet | Version | CVSS | Exception |')
    ..writeln('|---|---|---|---|---|');
  final sorted = findings.toList()
    ..sort((a, b) => b.severity.compareTo(a.severity));
  for (final f in sorted) {
    final ex = _covers(exceptions[f.id], f) ? exceptions[f.id] : null;
    report.writeln(
      '| ${f.id} | ${f.package} | ${f.version} | ${f.severity} | '
      '${ex == null ? '-' : 'jusqu\'au ${ex['reevaluate_by']}'} |',
    );
  }
  if (unused.isNotEmpty) {
    report
      ..writeln()
      ..writeln('Exceptions sans objet (à retirer) : ${unused.join(', ')}');
  }
  if (blocking.isNotEmpty) {
    report
      ..writeln()
      ..writeln('## Motifs bloquants');
    for (final b in blocking) {
      report.writeln('- $b');
    }
  }
  final distinct = {for (final f in findings) f.id}.length;
  // Une « occurrence » = un avis sur une version de paquet ; plusieurs
  // occurrences peuvent relever du même avis (ex. 2 versions de netty).
  final criticalFindings = unique.values
      .where((f) => f.severity >= criticalThreshold)
      .toList();
  final critical = criticalFindings.length;
  final criticalAdvisories = {for (final f in criticalFindings) f.id}.length;
  final summary =
      'Environnement de compilation : ${findings.length} alertes, '
      '$distinct avis distincts, $critical occurrences critiques '
      '($criticalAdvisories avis critiques), '
      '${exceptions.length} exceptions, '
      '${blocking.isEmpty ? 'aucun motif bloquant' : '${blocking.length} motif(s) bloquant(s)'}.\n'
      '${blocking.map((b) => '  - $b\n').join()}';
  return PolicyResult(findings, blocking, report.toString(), summary);
}

/// Une exception couvre un avis pour des versions de paquets précises
/// (`nom@version`) : la même faille dans un autre composant reste bloquante.
bool _covers(Map<String, Object?>? exception, Finding f) =>
    exception != null &&
    (exception['packages']! as List<Object?>).contains(
      '${f.package}@${f.version}',
    );
