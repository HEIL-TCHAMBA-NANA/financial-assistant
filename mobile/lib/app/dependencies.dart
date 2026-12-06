import 'package:financial_assistant/core/database/database_provider.dart';
import 'package:financial_assistant/core/database/unit_of_work.dart';
import 'package:financial_assistant/features/accounting/infrastructure/sqlite_accounting_ledger.dart';
import 'package:financial_assistant/features/wallets/application/wallet_service.dart';
import 'package:financial_assistant/features/wallets/infrastructure/sqlite_wallet_repository.dart';
import 'package:financial_assistant/features/wallets/presentation/wallet_providers.dart';

/// Câblage des modules (seule la couche `app` connaît les implémentations).
final appOverrides = [
  walletServiceProvider.overrideWith((ref) {
    final db = ref.watch(appDatabaseProvider);
    return WalletService(
      ledger: SqliteAccountingLedger(db),
      repository: SqliteWalletRepository(db),
      unitOfWork: DriftUnitOfWork(db),
    );
  }),
];
