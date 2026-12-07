import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// En-tête de l'écran d'accueil, fourni par la couche `app` (tableau de bord
/// du module budget) ; aucun par défaut. Évite toute dépendance directe
/// entre modules.
final homeHeaderProvider = Provider<Widget?>((ref) => null);
