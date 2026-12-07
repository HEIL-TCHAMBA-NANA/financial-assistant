import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// Langue de l'interface : français, y compris les composants Material
/// (calendrier, boutons « Annuler », info-bulles). Défaut R-2 de la recette
/// V0.2.1 : sans ces délégués, le sélecteur de date s'affichait en anglais.
const appLocale = Locale('fr');

const appSupportedLocales = [appLocale];

const appLocalizationsDelegates = <LocalizationsDelegate<Object>>[
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];
