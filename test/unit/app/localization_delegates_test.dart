import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:levelup/app/localization_delegates.dart';
import 'package:levelup/l10n/app_localizations.dart';

void main() {
  group('appLocalizationsDelegates', () {
    for (final locale in AppLocalizations.supportedLocales) {
      test('every delegate supports the $locale locale', () {
        for (final delegate in appLocalizationsDelegates) {
          expect(
            delegate.isSupported(locale),
            isTrue,
            reason: '${delegate.runtimeType} must support $locale',
          );
        }
      });
    }

    test('starts with the app delegate', () {
      expect(appLocalizationsDelegates.first, AppLocalizations.delegate);
    });

    test('has no delegate listed twice by type', () {
      final types = appLocalizationsDelegates.map((d) => d.type).toList();

      expect(types.toSet().length, types.length);
    });

    for (final locale in AppLocalizations.supportedLocales) {
      testWidgets('resolves material and cupertino strings for $locale', (
        tester,
      ) async {
        late BuildContext captured;
        await tester.pumpWidget(
          MaterialApp(
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            home: Builder(
              builder: (context) {
                captured = context;
                return const SizedBox.shrink();
              },
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(
          Localizations.of<MaterialLocalizations>(
            captured,
            MaterialLocalizations,
          ),
          isNotNull,
        );
        expect(
          Localizations.of<CupertinoLocalizations>(
            captured,
            CupertinoLocalizations,
          ),
          isNotNull,
        );
      });
    }
  });
}
