import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:financial_assistant/core/session.dart';
import 'package:financial_assistant/core/ui/data_revision.dart';
import 'package:financial_assistant/core/ui/format.dart';
import 'package:financial_assistant/features/accounting/domain/accounting_error.dart';
import 'package:financial_assistant/features/budget/domain/cycle.dart';
import 'package:financial_assistant/features/purchases/application/purchase_service.dart';
import 'package:financial_assistant/features/purchases/domain/purchase.dart';

/// Achats envisagés, fournis par la couche `app` (ou un test).
final purchaseServiceProvider = Provider<PurchaseService>(
  (ref) => throw UnimplementedError('purchaseServiceProvider non fourni'),
);

/// Catégories par défaut d'une base neuve, créées à l'ouverture de l'écran ;
/// fourni par la couche `app`. Le service, lui, ne fait que lire.
final purchaseSetupProvider = Provider<Future<void> Function(String ownerId)>(
  (ref) => (_) async {},
);

final purchaseReportProvider = FutureProvider<PurchaseReport>((ref) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(ownerProvider.future);
  await ref.watch(purchaseSetupProvider)(owner);
  return ref.watch(purchaseServiceProvider).report(owner);
});

final reflectionDelaysProvider = FutureProvider<ReflectionDelays>((ref) async {
  ref.watch(dataRevisionProvider);
  final owner = await ref.watch(ownerProvider.future);
  return ref.watch(purchaseServiceProvider).delays(owner);
});

String purchaseErrorMessage(Object error) => switch (error) {
  PurchaseException(:final code) => switch (code) {
    PurchaseErrorCode.notFound => 'Achat introuvable.',
    PurchaseErrorCode.closed => 'Une décision est déjà prise pour cet achat.',
    PurchaseErrorCode.invalidLabel =>
      'Le nom doit contenir de 1 à 60 caractères, sur une seule ligne.',
    PurchaseErrorCode.invalidAmount =>
      'Montant invalide : saisissez un nombre entier positif de FCFA.',
    PurchaseErrorCode.envelopeNotFound => 'Choisissez une enveloppe active.',
    PurchaseErrorCode.categoryNotFound => 'Choisissez une catégorie active.',
    PurchaseErrorCode.invalidDate =>
      'Choisissez une date à partir de demain, dans l\'année qui vient.',
    PurchaseErrorCode.invalidDelays =>
      'Les montants doivent augmenter, et les délais ne jamais diminuer '
          '(720 h au plus).',
    PurchaseErrorCode.idempotencyConflict =>
      'Cette demande a déjà servi à une autre opération. Recommencez.',
  },
  AccountingException() ||
  _ => 'Une erreur est survenue. Rien n\'a été modifié.',
};

String purchaseDay(CivilDay d) => d.toString().split('-').reversed.join('/');

String purchasePriorityText(PurchasePriority p) => switch (p) {
  PurchasePriority.high => 'haute',
  PurchasePriority.normal => 'normale',
  PurchasePriority.low => 'basse',
};

/// Conseil en une phrase, avec son calcul (AC-093-01).
String adviceText(PurchaseEvaluation e) => switch (e.advice) {
  PurchaseAdvice.notCovered =>
    'Il manque ${formatXaf(-e.remainingAfter)} dans cette enveloppe.'
        '${e.details.urgent ? ' C\'est une urgence : vous pouvez rééquilibrer vos enveloppes.' : ''}',
  PurchaseAdvice.wait =>
    'L\'argent est là. Prenez le temps de réfléchir jusqu\'au '
        '${formatDateTime(e.waitUntil!)}.',
  PurchaseAdvice.overPlan =>
    'L\'argent est là, mais cet achat dépasse de '
        '${formatXaf(e.overPlanBy!)} ce qui reste du budget prévu.',
  PurchaseAdvice.covered => 'Cette enveloppe couvre l\'achat.',
};

/// « 80 % » ou « Indéterminée ».
String capacityText(PurchaseEvaluation e) =>
    e.capacityPercent == null ? 'Indéterminée' : '${e.capacityPercent} %';
