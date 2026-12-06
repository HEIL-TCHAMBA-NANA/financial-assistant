import 'package:flutter/material.dart';

import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/features/wallets/domain/wallet.dart';
import 'package:financial_assistant/features/wallets/presentation/format.dart';

IconData walletIcon(WalletType type) => switch (type) {
  WalletType.cash => Icons.payments_outlined,
  WalletType.mobileMoney => Icons.phone_android,
  WalletType.prepaidCard => Icons.credit_card,
  WalletType.bankAccount => Icons.account_balance_outlined,
  WalletType.other => Icons.wallet_outlined,
};

/// Montant lisible ; négatif en couleur d'erreur et accompagné d'une icône
/// (la couleur n'est jamais le seul signal, UI_UX).
class AmountText extends StatelessWidget {
  const AmountText(
    this.amount, {
    super.key,
    this.style,
    this.isMovement = false,
  });

  final BigInt amount;
  final TextStyle? style;

  /// Mouvement de l'historique : une sortie est normale, pas une alerte.
  final bool isMovement;

  @override
  Widget build(BuildContext context) {
    if (isMovement) {
      return Text(
        '${amount.isNegative ? '' : '+'}${formatXaf(amount)}',
        style: (style ?? const TextStyle()).copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      );
    }
    final negative = amount.isNegative;
    final color = negative ? Theme.of(context).colorScheme.error : null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (negative) ...[
          Icon(Icons.warning_amber_rounded, size: 18, color: color),
          const SizedBox(width: 4),
        ],
        Text(
          formatXaf(amount),
          style: (style ?? const TextStyle()).copyWith(
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

AmountText moneyText(Money m, {TextStyle? style}) =>
    AmountText(BigInt.from(m.minor), style: style);

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    ) ??
    false;

/// Ferme l'écran puis affiche le message sur l'écran précédent (la
/// messagerie est capturée avant la fermeture : aucun contexte désactivé).
void popWithMessage(BuildContext context, String text) {
  final messenger = ScaffoldMessenger.of(context);
  Navigator.of(context).pop();
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// Bandeau fixe rappelant que l'application ne contient que des données
/// fictives (US-142 non validée).
class FictitiousDataBanner extends StatelessWidget {
  const FictitiousDataBanner({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    color: Theme.of(context).colorScheme.tertiaryContainer,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    child: Text(
      'Version de test — données fictives uniquement',
      textAlign: TextAlign.center,
      style: TextStyle(
        color: Theme.of(context).colorScheme.onTertiaryContainer,
        fontSize: 12,
      ),
    ),
  );
}

/// Saisie d'un montant dans une boîte de dialogue ; le contrôleur vit avec
/// la boîte (pas de libération pendant l'animation de fermeture).
class AmountPromptDialog extends StatefulWidget {
  const AmountPromptDialog({
    required this.title,
    required this.label,
    this.helper,
    super.key,
  });

  final String title;
  final String label;
  final String? helper;

  @override
  State<AmountPromptDialog> createState() => _AmountPromptDialogState();
}

class _AmountPromptDialogState extends State<AmountPromptDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      key: const Key('prompt-amount'),
      controller: _controller,
      keyboardType: TextInputType.number,
      autofocus: true,
      decoration: InputDecoration(
        labelText: widget.label,
        suffixText: 'FCFA',
        helperText: widget.helper,
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Annuler'),
      ),
      FilledButton(
        onPressed: () => Navigator.of(context).pop(_controller.text),
        child: const Text('Enregistrer'),
      ),
    ],
  );
}
