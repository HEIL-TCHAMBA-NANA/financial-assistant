import 'package:flutter_test/flutter_test.dart';

import 'package:financial_assistant/core/logging/tech_log.dart';

enum _Phase { done }

/// AC-006-01 : les logs ne contiennent ni soldes ni secrets.
void main() {
  late List<LogRecord> records;
  late TechLog log;

  setUp(() {
    records = [];
    log = TechLog(sink: records.add);
  });

  test('un événement conforme est écrit avec ses métadonnées', () {
    log.info('db.open', {'in_memory': true, 'schema_version': 1});
    expect(records.single.event, 'db.open');
    expect(
      records.single.toString(),
      'INFO db.open in_memory=true '
      'schema_version=1',
    );
  });

  test('les énumérations sont écrites par leur nom', () {
    log.debug('sync.phase', {'phase': _Phase.done});
    expect(records.single.toString(), 'DEBUG sync.phase phase=done');
  });

  group('refus sans recopier le contenu fautif', () {
    void expectRejected(
      String event,
      Map<String, Object> metadata,
      LogRejection reason,
    ) {
      records.clear();
      log.info(event, metadata);
      final r = records.single;
      expect(r.event, 'log.rejected');
      expect(r.metadata, {'reason': reason});
      final text = r.toString();
      for (final v in metadata.values) {
        if (v is String || v is int) expect(text, isNot(contains('$v')));
      }
    }

    test('montants et soldes', () {
      expectRejected('tx.saved', {
        'amount_count': 40000,
      }, LogRejection.forbiddenKey);
      expectRejected('tx.saved', {'solde': true}, LogRejection.forbiddenKey);
      expectRejected('tx.saved', {'balance_ms': 1}, LogRejection.forbiddenKey);
      // Entier sous une clé non technique : pourrait être un montant.
      expectRejected('tx.saved', {'total': 537}, LogRejection.forbiddenValue);
    });

    test('secrets et identifiants personnels', () {
      for (final key in [
        'pin',
        'otp_code',
        'api_key',
        'token',
        'phone',
        'sms_body',
        'wallet_name',
        'email',
      ]) {
        expectRejected('auth.check', {key: true}, LogRejection.forbiddenKey);
      }
    });

    test('texte libre et valeurs non scalaires', () {
      expectRejected('tx.saved', {
        'status': 'Paiement Orange Money 5000',
      }, LogRejection.forbiddenValue);
      expectRejected('tx.saved', {'ratio': 0.8}, LogRejection.forbiddenValue);
      expectRejected('tx.saved', {
        'items': <int>[1],
      }, LogRejection.forbiddenValue);
    });

    test('événement ou clé mal formés', () {
      expectRejected('Solde: 40000 XAF', {}, LogRejection.invalidEvent);
      expectRejected('tx.saved', {'Bad Key': true}, LogRejection.invalidKey);
      expectRejected('tx.saved', {
        for (var i = 0; i <= TechLog.maxKeys; i++) 'flag$i': true,
      }, LogRejection.tooManyKeys);
    });
  });

  test("une erreur n'écrit que son type, jamais son message", () {
    log.error('tx.failed', StateError('solde 40000 XAF, PIN 1234'));
    final text = records.single.toString();
    expect(text, 'ERROR tx.failed error_type=StateError');
    expect(text, isNot(contains('40000')));
    expect(text, isNot(contains('1234')));
  });
}
