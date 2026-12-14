import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/accounting/domain/transaction_kind.dart';
import 'package:financial_assistant/features/transactions/domain/operation.dart';
import 'package:financial_assistant/features/transactions/presentation/labels.dart';

/// Défaut R-1 (recette V0.2.1 sur téléphone) : un transfert MoMo → Caisse
/// s'affichait « Caisse → MoMo » selon l'ordre de lecture en base.
void main() {
  HistoryItem transfer(List<WalletMovement> movements) => HistoryItem(
    transactionId: 't',
    kind: TransactionKind.transfer,
    status: 'POSTED',
    occurredAt: DateTime.utc(2026, 12, 7),
    recordedAt: DateTime.utc(2026, 12, 7),
    postedAt: DateTime.utc(2026, 12, 7),
    occurredOn: '2026-12-07',
    movements: movements,
  );

  final out = WalletMovement('m', 'MoMo test', Money(-1000, Currency.xaf));
  final into = WalletMovement('c', 'Caisse test', Money(1000, Currency.xaf));

  test('transfert : toujours de la source vers la destination', () {
    expect(movementsText(transfer([out, into])), 'MoMo test → Caisse test');
    expect(movementsText(transfer([into, out])), 'MoMo test → Caisse test');
  });

  test('un seul portefeuille : son nom seul', () {
    expect(movementsText(transfer([out])), 'MoMo test');
  });
}
