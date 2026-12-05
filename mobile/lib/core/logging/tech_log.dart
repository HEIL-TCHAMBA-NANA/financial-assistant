import 'dart:developer' as developer;

/// Journalisation technique sur liste blanche (US-006, ADR-058).
///
/// Principe : on ne journalise jamais de texte libre. Un enregistrement est
/// un identifiant d'événement constant et des métadonnées dont les valeurs
/// sont limitées à des booléens, des énumérations et des compteurs
/// techniques. Montants, soldes, identités, SMS, secrets et messages
/// d'exception ne peuvent donc pas y figurer, même par erreur.
enum LogLevel { debug, info, warning, error }

/// Raison du rejet d'un enregistrement non conforme.
enum LogRejection {
  invalidEvent,
  invalidKey,
  forbiddenKey,
  forbiddenValue,
  tooManyKeys,
}

final class LogRecord {
  const LogRecord({
    required this.level,
    required this.event,
    required this.metadata,
    this.errorType,
  });

  final LogLevel level;
  final String event;

  /// Valeurs : `bool`, `Enum` ou `int` (clé de compteur uniquement).
  final Map<String, Object> metadata;

  /// Nom de classe de l'erreur, jamais son message.
  final String? errorType;

  @override
  String toString() {
    final parts = [
      level.name.toUpperCase(),
      event,
      for (final e in metadata.entries)
        '${e.key}=${e.value is Enum ? (e.value as Enum).name : e.value}',
      if (errorType != null) 'error_type=$errorType',
    ];
    return parts.join(' ');
  }
}

typedef LogSink = void Function(LogRecord record);

void _developerSink(LogRecord record) =>
    developer.log(record.toString(), name: 'financial_assistant');

final class TechLog {
  TechLog({this._sink = _developerSink});

  final LogSink _sink;

  static const maxKeys = 12;
  static final _eventPattern = RegExp(r'^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)*$');
  static final _keyPattern = RegExp(r'^[a-z][a-z0-9_]{0,39}$');

  /// Seules ces terminaisons de clé acceptent une valeur entière.
  static const _intKeySuffixes = ['_count', '_ms', '_version'];

  /// Fragments interdits dans une clé, quelle que soit la valeur.
  static const _forbiddenKeyFragments = [
    'amount',
    'montant',
    'balance',
    'solde',
    'money',
    'price',
    'prix',
    'pin',
    'otp',
    'password',
    'secret',
    'token',
    'key',
    'cle',
    'phone',
    'tel',
    'sms',
    'email',
    'name',
    'nom',
    'note',
    'iban',
    'card',
  ];

  void debug(String event, [Map<String, Object> metadata = const {}]) =>
      _emit(LogLevel.debug, event, metadata);

  void info(String event, [Map<String, Object> metadata = const {}]) =>
      _emit(LogLevel.info, event, metadata);

  void warning(String event, [Map<String, Object> metadata = const {}]) =>
      _emit(LogLevel.warning, event, metadata);

  /// Journalise une erreur par son type seulement : le message d'une
  /// exception peut contenir des données privées et n'est jamais écrit.
  void error(
    String event,
    Object error, [
    Map<String, Object> metadata = const {},
  ]) => _emit(LogLevel.error, event, metadata, error.runtimeType.toString());

  void _emit(
    LogLevel level,
    String event,
    Map<String, Object> metadata, [
    String? errorType,
  ]) {
    final rejection = check(event, metadata);
    if (rejection != null) {
      // Le contenu fautif n'est pas recopié : seule la raison est écrite.
      _sink(
        LogRecord(
          level: LogLevel.warning,
          event: 'log.rejected',
          metadata: {'reason': rejection},
        ),
      );
      return;
    }
    _sink(
      LogRecord(
        level: level,
        event: event,
        metadata: Map.unmodifiable(metadata),
        errorType: errorType,
      ),
    );
  }

  /// Renvoie la raison du refus, ou `null` si l'enregistrement est conforme.
  static LogRejection? check(String event, Map<String, Object> metadata) {
    if (!_eventPattern.hasMatch(event) || event.length > 80) {
      return LogRejection.invalidEvent;
    }
    if (metadata.length > maxKeys) return LogRejection.tooManyKeys;
    for (final MapEntry(:key, :value) in metadata.entries) {
      if (!_keyPattern.hasMatch(key)) return LogRejection.invalidKey;
      if (_forbiddenKeyFragments.any(key.contains)) {
        return LogRejection.forbiddenKey;
      }
      final allowed = switch (value) {
        bool() || Enum() => true,
        int() => _intKeySuffixes.any(key.endsWith),
        _ => false,
      };
      if (!allowed) return LogRejection.forbiddenValue;
    }
    return null;
  }
}
