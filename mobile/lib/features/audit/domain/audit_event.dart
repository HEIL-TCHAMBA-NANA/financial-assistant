import 'package:financial_assistant/features/accounting/domain/transaction_kind.dart';

/// Nature d'une modification (US-115).
enum AuditKind {
  correction('CORRECTION'),
  cancellation('CANCELLATION'),
  category('CATEGORY'),
  note('NOTE'),
  adjustment('ADJUSTMENT'),
  derogation('DEROGATION'),
  walletLabel('WALLET_LABEL'),
  walletStatus('WALLET_STATUS');

  const AuditKind(this.code);

  final String code;

  static AuditKind fromCode(String code) =>
      values.firstWhere((k) => k.code == code);
}

/// Modification tracée, lue dans les registres existants.
final class AuditEvent {
  const AuditEvent({
    required this.kind,
    required this.at,
    this.transactionId,
    this.walletId,
    this.operation,
    this.oldText,
    this.newText,
    this.oldMinor,
    this.minor,
  });

  final AuditKind kind;
  final DateTime at;

  /// Opération à ouvrir pour le détail.
  final String? transactionId;
  final String? walletId;

  /// Type de l'opération corrigée ou annulée.
  final TransactionKind? operation;

  /// Anciennes et nouvelles valeurs. Dérogation : justification dans
  /// [newText]. Portefeuille archivé ou réactivé : code dans [newText],
  /// libellé dans [oldText].
  final String? oldText;
  final String? newText;

  /// Montants déplacés avant et après ; ajustement : montant signé.
  final int? oldMinor;
  final int? minor;
}

abstract interface class AuditRepository {
  /// Les [limit] modifications les plus récentes, d'un seul type si [kind].
  Future<List<AuditEvent>> events(
    String ownerId, {
    required int limit,
    AuditKind? kind,
  });
}
