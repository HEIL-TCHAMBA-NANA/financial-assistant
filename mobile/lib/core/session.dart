import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Propriétaire local de l'appareil (V0.1 : un seul), créé à la première
/// ouverture. Implémenté par un module, fourni par la couche `app`.
abstract interface class OwnerSession {
  Future<String> bootstrap();
}

final ownerSessionProvider = Provider<OwnerSession>(
  (ref) => throw UnimplementedError('ownerSessionProvider non fourni'),
);

/// Identifiant du propriétaire local (hors ligne).
final ownerProvider = FutureProvider<String>(
  (ref) => ref.watch(ownerSessionProvider).bootstrap(),
);
