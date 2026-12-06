import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Signal de révision des données : tout écran qui l'observe se recharge
/// après une commande, quel que soit le module qui l'a exécutée.
final class DataRevision extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final dataRevisionProvider = NotifierProvider<DataRevision, int>(
  DataRevision.new,
);
