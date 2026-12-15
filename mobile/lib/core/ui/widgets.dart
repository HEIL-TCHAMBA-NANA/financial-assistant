import 'package:flutter/material.dart';

import 'package:financial_assistant/core/config/app_environment.dart';
import 'package:financial_assistant/core/money/money.dart';
import 'package:financial_assistant/core/ui/format.dart';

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

/// Bandeau rappelant que la variante de développement ne contient que des
/// données fictives. Masqué en production, qui reçoit des données réelles
/// depuis la mise en service du 15 décembre 2026 (MNT-001, V0.2.2).
class FictitiousDataBanner extends StatelessWidget {
  const FictitiousDataBanner({super.key, this.environment});

  /// Environnement imposé (tests) ; sinon celui de la variante compilée.
  final AppEnvironment? environment;

  @override
  Widget build(BuildContext context) {
    final env = environment ?? AppEnvironment.current();
    if (env == AppEnvironment.prod) return const SizedBox.shrink();
    return Container(
      key: const Key('fictitious-data-banner'),
      width: double.infinity,
      color: Theme.of(context).colorScheme.tertiaryContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Text(
        'Version de développement — données fictives uniquement',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onTertiaryContainer,
          fontSize: 12,
        ),
      ),
    );
  }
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
        helperMaxLines: 4,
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

/// Saisie d'un texte court dans une boîte de dialogue (justification,
/// nombre) ; renvoie le texte ou `null` si annulé.
class TextPromptDialog extends StatefulWidget {
  const TextPromptDialog({
    required this.title,
    required this.label,
    this.helper,
    this.number = false,
    this.maxLength,
    this.confirmLabel = 'Valider',
    this.initialText = '',
    this.singleLine = false,
    super.key,
  });

  final String title;
  final String label;
  final String? helper;
  final bool number;
  final int? maxLength;
  final String confirmLabel;

  /// Texte proposé à l'ouverture (ex. nom actuel à modifier).
  final String initialText;

  /// Une seule ligne (libellés) : la touche Entrée valide.
  final bool singleLine;

  @override
  State<TextPromptDialog> createState() => _TextPromptDialogState();
}

class _TextPromptDialogState extends State<TextPromptDialog> {
  late final _controller = TextEditingController(text: widget.initialText);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      key: const Key('prompt-text'),
      controller: _controller,
      autofocus: true,
      maxLength: widget.maxLength,
      minLines: 1,
      maxLines: widget.number || widget.singleLine ? 1 : 3,
      keyboardType: widget.number ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: widget.helper,
        helperMaxLines: 4,
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Annuler'),
      ),
      FilledButton(
        onPressed: () => Navigator.of(context).pop(_controller.text),
        child: Text(widget.confirmLabel),
      ),
    ],
  );
}

/// Justification d'une sortie de Savings (dérogation tracée, RM-017) :
/// `null` si l'utilisateur renonce.
Future<String?> askDerogationReason(BuildContext context) async {
  final text = await showDialog<String>(
    context: context,
    builder: (_) => const TextPromptDialog(
      title: 'Sortie de Savings',
      label: 'Justification',
      helper:
          'Savings est protégé : cette sortie sera enregistrée avec votre '
          'justification. Ce n\'est pas une dette à rembourser.',
      maxLength: 280,
      confirmLabel: 'Confirmer la sortie',
    ),
  );
  if (text == null || text.trim().isEmpty) return null;
  return text;
}
