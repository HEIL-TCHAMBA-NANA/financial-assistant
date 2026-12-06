import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Garde-fous du manifeste et de la configuration Android (ADR-059,
/// ADR-062, ADR-081, REAL_DATA_READINESS S10, S12).
///
/// Limite : vérifie les sources ; les permissions ajoutées par les plugins
/// lors de la fusion se contrôlent sur l'APK release (`aapt2 dump badging`,
/// voir DEVSECOPS).
void main() {
  final manifest = File('android/app/src/main/AndroidManifest.xml')
      .readAsStringSync();
  final gradle = File('android/app/build.gradle.kts').readAsStringSync();
  final activity = File(
    'android/app/src/main/kotlin/com/cloudnana/financialassistant/MainActivity.kt',
  ).readAsStringSync();

  test('sauvegarde automatique et transfert d\'appareil désactivés', () {
    expect(manifest, contains('android:allowBackup="false"'));
    expect(manifest, contains('android:fullBackupContent="false"'));
    expect(
      manifest,
      contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
    );
    final rules = File('android/app/src/main/res/xml/data_extraction_rules.xml')
        .readAsStringSync();
    for (final section in ['cloud-backup', 'device-transfer']) {
      final body = RegExp(
        '<$section>(.*?)</$section>',
        dotAll: true,
      ).firstMatch(rules)!.group(1)!;
      for (final domain in ['root', 'file', 'database', 'sharedpref']) {
        expect(
          body,
          contains('<exclude domain="$domain" path="." />'),
          reason: '$section/$domain',
        );
      }
      expect(body, isNot(contains('<include')));
    }
  });

  test('aucune permission déclarée par l\'application (pas de réseau)', () {
    expect(manifest, isNot(contains('<uses-permission')));
  });

  test('variantes dev et prod : identifiants distincts (ADR-081)', () {
    expect(
      gradle,
      contains('applicationId = "com.cloudnana.financialassistant"'),
    );
    expect(gradle, contains('applicationIdSuffix = ".dev"'));
    expect(gradle, contains('"Financial Assistant DEV"'));
    expect(manifest, contains(r'android:label="${appLabel}"'));
  });

  test('FLAG_SECURE pour toute variante autre que dev ; activité '
      'compatible local_auth', () {
    expect(activity, contains('FlutterFragmentActivity'));
    expect(activity, contains('if (!packageName.endsWith(".dev"))'));
    expect(activity, contains('WindowManager.LayoutParams.FLAG_SECURE'));
    expect(activity, contains('Intent.ACTION_SCREEN_OFF'));
  });

  test('dépendances des deux variantes release verrouillées', () {
    expect(gradle, contains('"devReleaseRuntimeClasspath"'));
    expect(gradle, contains('"prodReleaseRuntimeClasspath"'));
    expect(gradle, contains('activateDependencyLocking()'));
  });
}
