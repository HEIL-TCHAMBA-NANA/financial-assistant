import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:financial_assistant/core/backup/backup_providers.dart';
import 'package:financial_assistant/core/backup/backup_reminder.dart';
import 'package:financial_assistant/core/database/database_provider.dart';
import 'package:financial_assistant/core/ui/data_revision.dart';
import 'package:financial_assistant/features/budget/presentation/dashboard_card.dart';
import 'package:financial_assistant/features/coach/domain/alert.dart';
import 'package:financial_assistant/features/coach/presentation/alert_texts.dart';
import 'package:financial_assistant/features/coach/presentation/coach_providers.dart';
import 'package:financial_assistant/features/obligations/presentation/obligations_card.dart';
import 'package:financial_assistant/features/planning/presentation/schedule_card.dart';
import 'package:financial_assistant/features/security/presentation/security_providers.dart';
import 'package:financial_assistant/features/transactions/presentation/operations_providers.dart';
import 'package:financial_assistant/features/wallets/presentation/wallet_providers.dart';

/// En-tête de l'accueil (ADR-100).
class HomeContent extends StatelessWidget {
  const HomeContent({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      FirstStepsCard(),
      PriorityCard(),
      DashboardCard(),
      ObligationsCard(),
      ScheduleCard(),
    ],
  );
}

/// Étape faite, déduite des données : rien n'est stocké.
typedef FirstSteps = ({
  bool wallet,
  bool operation,
  bool recoveryKey,
  bool backup,
});

final firstStepsProvider = FutureProvider<FirstSteps>((ref) async {
  ref.watch(dataRevisionProvider);
  // Une sauvegarde faite recalcule les étapes.
  ref.watch(backupReminderProvider);
  final owner = await ref.watch(ownerProvider.future);
  final key = await ref.watch(activeRecoveryKeyProvider.future);
  final operations = await ref
      .watch(operationsServiceProvider)
      .history(owner, limit: 1);
  return (
    wallet: (await ref.watch(activeWalletsProvider.future)).isNotEmpty,
    operation: operations.items.isNotEmpty,
    recoveryKey: key?.confirmed ?? false,
    backup: await lastBackupAt(ref.watch(appDatabaseProvider)) != null,
  );
});

/// Mise en route progressive (UI_UX) : la prochaine étape seulement.
/// Disparaît quand tout est fait.
class FirstStepsCard extends ConsumerWidget {
  const FirstStepsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(firstStepsProvider).value;
    if (s == null) return const SizedBox.shrink();
    final steps = [
      (s.wallet, 'Créer un portefeuille avec son solde réel', '/wallets/new'),
      (s.operation, 'Enregistrer un revenu ou une dépense', '/operations/new'),
      (s.recoveryKey, 'Noter la clé de récupération', '/settings'),
      (s.backup, 'Faire une sauvegarde', '/settings'),
    ];
    final next = steps.where((x) => !x.$1).firstOrNull;
    if (next == null) return const SizedBox.shrink();
    final done = steps.where((x) => x.$1).length;
    return Card(
      key: const Key('first-steps'),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: ListTile(
        dense: true,
        leading: const Icon(Icons.assistant_direction_outlined),
        title: Text('Premiers pas : $done sur ${steps.length}'),
        subtitle: Text(next.$2),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(next.$3),
      ),
    );
  }
}

/// Première alerte non lue, sauf celles que l'accueil affiche déjà.
class PriorityCard extends ConsumerWidget {
  const PriorityCard({super.key});

  static const _alreadyShown = {AlertRule.walletNegative, AlertRule.backupOld};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alert = ref
        .watch(alertReportProvider)
        .value
        ?.unread
        .where((a) => !_alreadyShown.contains(a.rule))
        .firstOrNull;
    if (alert == null) return const SizedBox.shrink();
    return Card(
      key: const Key('priority'),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: ListTile(
        leading: const Icon(Icons.priority_high),
        title: Text('À faire : ${ruleText(alert.rule).name}'),
        subtitle: Text(alertFinding(alert)),
        onTap: () => context.go('/alerts'),
      ),
    );
  }
}
