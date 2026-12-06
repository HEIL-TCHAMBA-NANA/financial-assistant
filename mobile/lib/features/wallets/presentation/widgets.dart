import 'package:flutter/material.dart';

import 'package:financial_assistant/features/wallets/domain/wallet.dart';

export 'package:financial_assistant/core/ui/widgets.dart';

IconData walletIcon(WalletType type) => switch (type) {
  WalletType.cash => Icons.payments_outlined,
  WalletType.mobileMoney => Icons.phone_android,
  WalletType.prepaidCard => Icons.credit_card,
  WalletType.bankAccount => Icons.account_balance_outlined,
  WalletType.other => Icons.wallet_outlined,
};
