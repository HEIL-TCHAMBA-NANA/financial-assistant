import 'package:flutter/foundation.dart';

import 'package:financial_assistant/core/money/money.dart';

/// Masquage des montants (US-113, ADR-101), lu par [formatXaf] : aucun écran
/// ne peut l'oublier. Écrit seulement par `core/ui/amount_mask.dart`.
final ValueNotifier<bool> amountsHidden = ValueNotifier(false);

const hiddenAmount = '•••• FCFA';

/// Montants en francs CFA, sans décimale : « 12 500 FCFA », « −525 FCFA ».
/// Espace fine insécable entre milliers, vrai signe moins (lisibilité).
String formatXaf(BigInt minor) {
  if (amountsHidden.value) return hiddenAmount;
  final negative = minor.isNegative;
  final digits = minor.abs().toString();
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write(' ');
    out.write(digits[i]);
  }
  return '${negative ? '−' : ''}$out FCFA';
}

String formatMoney(Money m) => formatXaf(BigInt.from(m.minor));

/// Saisie d'un montant XAF : chiffres seulement (espaces tolérés), sans
/// décimale ni signe ; `null` si invalide ou au-delà de 10^15.
Money? parseXafInput(String text) {
  final cleaned = text.replaceAll(RegExp(r'[\s  ]'), '');
  if (!RegExp(r'^[0-9]{1,16}$').hasMatch(cleaned)) return null;
  final value = BigInt.parse(cleaned);
  if (value > BigInt.from(Money.maxAbsMinor)) return null;
  return Money(value.toInt(), Currency.xaf);
}

String formatDateTime(DateTime utc) {
  final t = utc.toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(t.day)}/${two(t.month)}/${t.year} ${two(t.hour)}:${two(t.minute)}';
}

/// Taille de fichier : « 472 Ko », « 1,4 Mo ».
String formatFileSize(int bytes) {
  if (bytes < 1024 * 1024) return '${(bytes / 1024).ceil()} Ko';
  final mb = (bytes / (1024 * 1024)).toStringAsFixed(1);
  return '${mb.replaceAll('.', ',')} Mo';
}
