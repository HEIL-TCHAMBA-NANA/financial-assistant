import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'dependency_rules.dart';

/// AC-002-01 : les modules respectent le sens des dépendances.
void main() {
  test('le code réel de lib/ respecte les règles de dépendance', () {
    final imports = readImports(Directory('lib'));
    expect(imports, isNotEmpty, reason: 'lib/ doit être analysé');
    expect(findViolations(imports), isEmpty);
  });

  // Le vérificateur est testé sur des cas fictifs : sans ces tests, il
  // pourrait passer sans rien vérifier tant qu'aucun module n'existe.
  group('vérificateur de règles', () {
    void expectViolation(String file, String import) => expect(
      findViolations({
        file: [import],
      }),
      hasLength(1),
      reason: '$file -> $import doit être refusé',
    );

    void expectAllowed(String file, String import) => expect(
      findViolations({
        file: [import],
      }),
      isEmpty,
      reason: '$file -> $import doit être accepté',
    );

    const p = 'package:financial_assistant/';

    test('domain sans framework ni couche supérieure', () {
      const f = 'features/wallets/domain/wallet.dart';
      expectViolation(f, 'package:flutter/material.dart');
      expectViolation(f, 'package:drift/drift.dart');
      expectViolation(f, 'dart:io');
      expectViolation(f, '${p}features/wallets/application/create.dart');
      expectViolation(f, '${p}features/wallets/infrastructure/repo.dart');
      expectViolation(f, '${p}features/wallets/presentation/page.dart');
      expectAllowed(f, '${p}features/wallets/domain/wallet_id.dart');
      expectAllowed(f, '${p}core/money/money.dart');
      expectAllowed(f, 'dart:core');
    });

    test('application ne dépend ni de infrastructure ni de presentation', () {
      const f = 'features/wallets/application/create.dart';
      expectViolation(f, '${p}features/wallets/infrastructure/repo.dart');
      expectViolation(f, '${p}features/wallets/presentation/page.dart');
      expectAllowed(f, '${p}features/wallets/domain/wallet.dart');
    });

    test('entre modules, seul le domain est accessible', () {
      const f = 'features/budget/application/allocate.dart';
      expectViolation(f, '${p}features/wallets/application/create.dart');
      expectViolation(f, '${p}features/wallets/infrastructure/repo.dart');
      expectAllowed(f, '${p}features/wallets/domain/wallet.dart');
    });

    test('core ne dépend ni de app ni de features', () {
      const f = 'core/database/app_database.dart';
      expectViolation(f, '${p}app/app.dart');
      expectViolation(f, '${p}features/wallets/domain/wallet.dart');
      expectAllowed(f, '${p}core/config/app_environment.dart');
      expectAllowed(f, 'package:drift/drift.dart');
    });

    test('features ne dépend pas de app; imports relatifs interdits', () {
      expectViolation(
        'features/wallets/presentation/page.dart',
        '${p}app/router.dart',
      );
      expectViolation('core/x.dart', '../app/app.dart');
    });
  });
}
