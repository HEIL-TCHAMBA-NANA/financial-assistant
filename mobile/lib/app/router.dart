import 'package:go_router/go_router.dart';

import 'package:financial_assistant/features/wallets/presentation/archived_wallets_screen.dart';
import 'package:financial_assistant/features/wallets/presentation/create_wallet_screen.dart';
import 'package:financial_assistant/features/wallets/presentation/instruments_screen.dart';
import 'package:financial_assistant/features/wallets/presentation/move_money_screen.dart';
import 'package:financial_assistant/features/wallets/presentation/reconcile_screen.dart';
import 'package:financial_assistant/features/wallets/presentation/wallet_detail_screen.dart';
import 'package:financial_assistant/features/wallets/presentation/wallets_screen.dart';

/// Routes de l'application. V0.1 lot 3 : portefeuilles (écrans minimaux).
GoRouter buildRouter() => GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const WalletsScreen()),
    GoRoute(
      path: '/wallets/new',
      builder: (context, state) => const CreateWalletScreen(),
    ),
    GoRoute(
      path: '/wallets/archived',
      builder: (context, state) => const ArchivedWalletsScreen(),
    ),
    GoRoute(
      path: '/wallets/:id',
      builder: (context, state) =>
          WalletDetailScreen(walletId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/wallets/:id/move',
      builder: (context, state) =>
          MoveMoneyScreen(walletId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/wallets/:id/reconcile',
      builder: (context, state) =>
          ReconcileScreen(walletId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/wallets/:id/instruments',
      builder: (context, state) =>
          InstrumentsScreen(walletId: state.pathParameters['id']!),
    ),
  ],
);
