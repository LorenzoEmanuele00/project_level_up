import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/app/app.dart';
import 'package:levelup/data/in_memory_game_repository.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/state/game_providers.dart';
import 'package:levelup/state/theme_settings.dart';
import 'package:levelup/theme/colors.dart';
import 'package:levelup/theme/palettes.dart';
import 'package:levelup/ui/screens/home_screen.dart';

/// Pumps the app on an in-memory repository with a hero, so it opens on the
/// Home.
/// The scope lives in the widget tree, so its timers go away with the test.
Future<ProviderContainer> _pumpApp(WidgetTester tester) async {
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
  return ProviderScope.containerOf(tester.element(find.byType(LevelUpApp)));
}

ThemeData _theme(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(HomeScreen)));

AppColors _colors(WidgetTester tester) =>
    _theme(tester).extension<AppColors>()!;

void main() {
  group('LevelUpApp', () {
    testWidgets('opens the home on route /', (tester) async {
      await _pumpApp(tester);

      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('starts in the light theme with the terracotta accent', (
      tester,
    ) async {
      await _pumpApp(tester);

      final colors = _colors(tester);
      expect(colors.accent, Palettes.accent(AccentKey.terracotta));
      expect(colors.bg, AppColors.light(colors.accent).bg);
    });

    testWidgets('changing the accent rebuilds the whole theme', (tester) async {
      final container = await _pumpApp(tester);

      container.read(themeSettingsProvider.notifier).setAccent(AccentKey.sage);
      await tester.pumpAndSettle();

      final colors = _colors(tester);
      expect(colors.accent, Palettes.accent(AccentKey.sage));
      expect(colors.accentDeep, AppColors.light(colors.accent).accentDeep);
      expect(_theme(tester).colorScheme.primary, colors.accent);
    });

    testWidgets('switching to dark swaps the surface tokens', (tester) async {
      final container = await _pumpApp(tester);
      final lightBg = _colors(tester).bg;

      container
          .read(themeSettingsProvider.notifier)
          .setBrightness(Brightness.dark);
      await tester.pumpAndSettle();

      expect(_colors(tester).bg, isNot(lightBg));
      expect(_theme(tester).brightness, Brightness.dark);
    });

    testWidgets('home paints with the theme background', (tester) async {
      await _pumpApp(tester);

      expect(_theme(tester).scaffoldBackgroundColor, _colors(tester).bg);
    });
  });
}
