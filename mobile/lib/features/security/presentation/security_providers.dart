import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/security/security_providers.dart';
import 'package:financial_assistant/core/security/security_store.dart';

/// Clé de récupération active (null : pas encore créée).
final activeRecoveryKeyProvider = FutureProvider<ActiveRecoveryKey?>(
  (ref) => ref.watch(securityStoreProvider).activeRecoveryKey(),
);
