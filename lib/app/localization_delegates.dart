import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:levelup/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Delegates di localizzazione dell'app, nell'ordine in cui li legge
/// `MaterialApp`.
///
/// Si usa al posto di `AppLocalizations.localizationsDelegates`: quella lista è
/// generata da `flutter gen-l10n` e contiene i delegate deprecati di
/// `flutter_localizations`, di un tipo diverso dai `MaterialLocalizations` /
/// `CupertinoLocalizations` che il `MaterialApp` di `material_ui` cerca, e
/// lascia l'`it` senza stringhe di sistema.
// `GlobalWidgetsLocalizations` esiste ancora solo in `flutter_localizations`;
// material e cupertino vengono dai pacchetti nuovi. La miscela è voluta: non
// "uniformare" gli import a `flutter_localizations`.
const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates = [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];
