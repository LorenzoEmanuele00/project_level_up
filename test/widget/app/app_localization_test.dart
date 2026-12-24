import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/app/app.dart';
import 'package:levelup/data/in_memory_game_repository.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/l10n/app_localizations.dart';
import 'package:levelup/state/game_providers.dart';
import 'package:levelup/ui/screens/home_screen.dart';

Future<Locale> _pumpWithDeviceLocales(
  WidgetTester tester,
  List<Locale> locales,
) async {
  tester.platformDispatcher.localesTestValue = locales;
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);

  final repo = InMemoryGameRepository();
  await tester.runAsync(
    () => repo.createHero(
      avatarMode: AvatarMode.initial,
      accent: AccentKey.terracotta,
      theme: ThemeKey.light,
      now: DateTime(2026, 12, 1),
    ),
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [gameRepositoryProvider.overrideWithValue(repo)],
      child: const LevelUpApp(),
    ),
  );
  await tester.pumpAndSettle();
  return Localizations.localeOf(tester.element(find.byType(HomeScreen)));
}

void main() {
  group('LevelUpApp localization', () {
    testWidgets('Italian device resolves to it with Material strings in it', (
      tester,
    ) async {
      final locale = await _pumpWithDeviceLocales(tester, [
        const Locale('it', 'IT'),
      ]);

      expect(locale.languageCode, 'it');
      final material = MaterialLocalizations.of(
        tester.element(find.byType(HomeScreen)),
      );
      expect(material.cancelButtonLabel, 'Annulla');
    });

    testWidgets('English device resolves to en', (tester) async {
      final locale = await _pumpWithDeviceLocales(tester, [
        const Locale('en', 'US'),
      ]);

      expect(locale.languageCode, 'en');
    });

    testWidgets('unsupported device language falls back to en', (tester) async {
      final locale = await _pumpWithDeviceLocales(tester, [
        const Locale('fr', 'FR'),
      ]);

      expect(locale.languageCode, 'en');
    });

    testWidgets('first supported language in the device list wins', (
      tester,
    ) async {
      final locale = await _pumpWithDeviceLocales(tester, [
        const Locale('fr', 'FR'),
        const Locale('it', 'IT'),
      ]);

      expect(locale.languageCode, 'it');
    });

    test('supports exactly it and en', () {
      expect(AppLocalizations.supportedLocales.toSet(), {
        const Locale('it'),
        const Locale('en'),
      });
    });
  });
}
