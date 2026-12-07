import 'dart:io';

import 'package:flutter/services.dart';

/// Échange de fichiers avec l'extérieur de l'application, par le sélecteur
/// de documents du système (Storage Access Framework) : aucune permission
/// de stockage, aucun réseau, aucune bibliothèque tierce (ADR-085). Le
/// propriétaire choisit lui-même l'emplacement (carte SD, clé USB,
/// ordinateur, stockage de son choix).
abstract interface class DocumentStore {
  /// Copie [source] vers un document créé par le propriétaire.
  /// `false` : choix annulé.
  Future<bool> save(File source, String suggestedName);

  /// Copie le document choisi par le propriétaire dans [destination].
  /// `false` : choix annulé.
  Future<bool> open(File destination);
}

/// Implémentation Android (`MainActivity`, canal `financial_assistant/documents`).
final class AndroidDocumentStore implements DocumentStore {
  const AndroidDocumentStore();

  static const _channel = MethodChannel('financial_assistant/documents');

  @override
  Future<bool> save(File source, String suggestedName) async =>
      await _channel.invokeMethod<bool>('save', {
        'path': source.path,
        'name': suggestedName,
      }) ??
      false;

  @override
  Future<bool> open(File destination) async =>
      await _channel.invokeMethod<bool>('open', {'path': destination.path}) ??
      false;
}
