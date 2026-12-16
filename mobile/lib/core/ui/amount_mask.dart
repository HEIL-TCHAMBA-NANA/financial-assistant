import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/security/security_providers.dart';
import 'package:financial_assistant/core/ui/format.dart';

/// Enregistre puis applique le masquage des montants (US-113).
Future<void> setAmountsHidden(WidgetRef ref, {required bool hidden}) async {
  await ref.read(securityStoreProvider).setAmountsHidden(hidden);
  amountsHidden.value = hidden;
}

/// Bouton « œil » d'une barre de titre.
class AmountMaskButton extends ConsumerWidget {
  const AmountMaskButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hidden = amountsHidden.value;
    return IconButton(
      key: const Key('toggle-amounts'),
      tooltip: hidden ? 'Afficher les montants' : 'Masquer les montants',
      icon: Icon(
        hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
      ),
      onPressed: () => unawaited(setAmountsHidden(ref, hidden: !hidden)),
    );
  }
}

/// Entoure toute l'application : redessine chaque écran quand le réglage
/// change, sans perdre la navigation ni une saisie en cours, et garde
/// « Afficher » accessible partout, même au-dessus d'une boîte de dialogue.
class AmountMaskScope extends ConsumerStatefulWidget {
  const AmountMaskScope({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<AmountMaskScope> createState() => _AmountMaskScopeState();
}

class _AmountMaskScopeState extends ConsumerState<AmountMaskScope> {
  @override
  void initState() {
    super.initState();
    amountsHidden.addListener(_redraw);
  }

  @override
  void dispose() {
    amountsHidden.removeListener(_redraw);
    super.dispose();
  }

  void _redraw() {
    void mark(Element e) {
      e
        ..markNeedsBuild()
        ..visitChildren(mark);
    }

    mark(context as Element);
  }

  @override
  Widget build(BuildContext context) {
    final hidden = amountsHidden.value;
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        if (hidden)
          Material(
            key: const Key('amounts-hidden-banner'),
            color: colors.secondaryContainer,
            child: Semantics(
              container: true,
              button: true,
              child: SafeArea(
                bottom: false,
                child: InkWell(
                  onTap: () => unawaited(setAmountsHidden(ref, hidden: false)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Montants masqués',
                            style: TextStyle(
                              color: colors.onSecondaryContainer,
                            ),
                          ),
                        ),
                        Text(
                          'Afficher',
                          style: TextStyle(
                            color: colors.onSecondaryContainer,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        Expanded(
          // Même position dans l'arbre, masqué ou non : l'état est gardé.
          key: const ValueKey('amount-mask-child'),
          child: MediaQuery.removePadding(
            context: context,
            removeTop: hidden,
            // Une page ou une boîte de dialogue écarte de la lecture d'écran
            // ce qui la précède : sans cette limite, « Afficher » aussi.
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              child: widget.child,
            ),
          ),
        ),
      ],
    );
  }
}
