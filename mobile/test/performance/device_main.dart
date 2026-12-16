import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

import 'package:financial_assistant/core/security/database_key.dart';
import 'package:financial_assistant/core/security/recovery_key.dart';

import 'measures.dart';

/// Mesure sur téléphone (critère V1.0 n° 4), variante dev, base fictive :
/// `flutter build apk --profile --flavor dev -t test/performance/device_main.dart`,
/// après `adb push perf_20000.sqlite /data/local/tmp/fa_perf.sqlite`.
/// Résultats dans logcat (étiquette `flutter`). Jamais avec la variante prod.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SizedBox());
  final dir = Directory('${(await getTemporaryDirectory()).path}/fa_perf');
  try {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
    dir.createSync();
    final file = File('${dir.path}/perf.sqlite');
    await File('/data/local/tmp/fa_perf.sqlite').copy(file.path);
    for (var run = 1; run <= 2; run++) {
      debugPrint('PERF passage $run');
      final close = <Future<void> Function()>[];
      await measureReads(
        file: file,
        deviceKey: DatabaseKey(Uint8List.fromList(List.filled(32, 7))),
        recovery: RecoveryKey(Uint8List.fromList(List.filled(32, 9))),
        workDir: dir,
        onDispose: close.add,
      );
      for (final c in close) {
        await c();
      }
    }
    debugPrint('PERF fin');
  } on Object catch (e) {
    debugPrint('PERF échec : $e');
  } finally {
    dir.deleteSync(recursive: true);
  }
}
