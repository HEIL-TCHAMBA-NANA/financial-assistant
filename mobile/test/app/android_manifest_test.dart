import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Garde-fous du manifeste Android principal (ADR-059, ADR-062).
///
/// Limite : vérifie le manifeste source; les permissions ajoutées par des
/// plugins lors de la fusion se contrôlent sur l'APK release
/// (`aapt2 dump badging`, voir DEVSECOPS).
void main() {
  final manifest = File('android/app/src/main/AndroidManifest.xml')
      .readAsStringSync();

  test('sauvegarde automatique Android désactivée', () {
    expect(manifest, contains('android:allowBackup="false"'));
    expect(manifest, contains('android:fullBackupContent="false"'));
  });

  test('aucune permission déclarée (pas de réseau avant V1.1)', () {
    expect(manifest, isNot(contains('<uses-permission')));
  });

  test('identifiants provisoires ADR-055', () {
    expect(manifest, contains('android:label="Financial Assistant"'));
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    expect(
      gradle,
      contains('applicationId = "com.cloudnana.financialassistant"'),
    );
  });
}
