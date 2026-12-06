import 'package:financial_assistant/core/database/app_database.dart';

/// Unité de travail : tout ce qui s'exécute dans [run] réussit ou échoue
/// ensemble (une transaction SQLite ; les commandes du registre appelées à
/// l'intérieur y sont imbriquées).
abstract interface class UnitOfWork {
  Future<T> run<T>(Future<T> Function() action);
}

final class DriftUnitOfWork implements UnitOfWork {
  const DriftUnitOfWork(this._db);

  final AppDatabase _db;

  @override
  Future<T> run<T>(Future<T> Function() action) => _db.transaction(action);
}
