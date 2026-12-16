import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Dimension spirituelle affichée (US-021, DM-19), fournie par la couche
/// `app` ; activée par défaut.
final spiritualDimensionProvider = Provider<bool>((ref) => true);
