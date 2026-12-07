import 'dart:io';

import 'package:financial_assistant/core/backup/document_store.dart';

/// Sélecteur de documents simulé : copie vers ou depuis un fichier.
final class FakeDocumentStore implements DocumentStore {
  FakeDocumentStore(this.external, {this.cancel = false});

  final File external;
  bool cancel;
  final saved = <String>[];

  @override
  Future<bool> save(File source, String suggestedName) async {
    if (cancel) return false;
    saved.add(suggestedName);
    await source.copy(external.path);
    return true;
  }

  @override
  Future<bool> open(File destination) async {
    if (cancel) return false;
    await external.copy(destination.path);
    return true;
  }
}
