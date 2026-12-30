import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:levelup/app/localization_delegates.dart';
import 'package:levelup/app/router.dart';
import 'package:levelup/data/in_memory_game_repository.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/l10n/app_localizations.dart';
import 'package:levelup/state/game_providers.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/ui/screens/all_habits_sheet.dart';
import 'package:levelup/ui/screens/habit_form_screen.dart';
import 'package:levelup/ui/screens/home_screen.dart';
import 'package:levelup/ui/screens/mission_stats_sheet.dart';
import 'package:levelup/ui/screens/profile_sheet.dart';
import 'package:levelup/ui/screens/reward_shop_sheet.dart';

void main() {
  late ProviderContainer container;
  late InMemoryGameRepository repo;

  setUp(() async {
    repo = InMemoryGameRepository();
    await repo.createHero(
      avatarMode: AvatarMode.initial,
      accent: AccentKey.terracotta,
      theme: ThemeKey.light,
      now: DateTime(2026, 12, 1),
    );
    container = ProviderContainer(
      overrides: [gameRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
  });

  GoRouter router() => container.read(routerProvider);

  List<String> topLevelPaths() => [
    for (final route in router().configuration.routes)
      if (route is GoRoute) route.path,
  ];

  test('declares the home, the sheets and the forms', () {
    expect(
      topLevelPaths(),
      unorderedEquals([
        '/',
        '/register',
        '/profile',
        '/settings',
        '/settings/profile/edit',
        '/rewards',
        '/rewards/new',
        '/rewards/:id/edit',
        '/mission',
        '/habits',
        '/habits/new',
        '/habits/:id/edit',
      ]),
    );
  });

  test('AppRoutes names match the declared paths', () {
    expect({
      AppRoutes.home,
      AppRoutes.register,
      AppRoutes.profile,
      AppRoutes.settings,
      AppRoutes.profileEdit,
      AppRoutes.rewards,
      AppRoutes.rewardNew,
      AppRoutes.rewardEditPattern,
      AppRoutes.mission,
      AppRoutes.habits,
      AppRoutes.habitNew,
      AppRoutes.habitEditPattern,
    }, topLevelPaths().toSet());
  });

  testWidgets('the mission route builds the mission sheet', (tester) async {
    final own = ProviderContainer(
      overrides: [gameRepositoryProvider.overrideWithValue(repo)],
    );
    final ownRouter = own.read(routerProvider);
    ownRouter.go(AppRoutes.mission);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: own,
        child: MaterialApp.router(
          routerConfig: ownRouter,
          theme: buildTheme(Brightness.light, AccentKey.terracotta),
          locale: const Locale('it'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(MissionStatsSheet), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);

    // The midnight timer of the day provider must not outlive the body.
    await tester.pumpWidget(const SizedBox());
    own.dispose();
  });

  testWidgets('the profile route builds the Profile', (tester) async {
    router().go('/profile');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router(),
          theme: buildTheme(Brightness.light, AccentKey.terracotta),
          locale: const Locale('it'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ProfileSheet), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  test('rewardEdit puts the encoded id in the edit path', () {
    expect(AppRoutes.rewardEdit('abc'), '/rewards/abc/edit');
    expect(AppRoutes.rewardEdit('a/b c'), '/rewards/a%2Fb%20c/edit');
  });

  testWidgets('the rewards route builds the Reward Shop', (tester) async {
    router().go('/rewards');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router(),
          theme: buildTheme(Brightness.light, AccentKey.terracotta),
          locale: const Locale('it'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(RewardShopSheet), findsOneWidget);
  });

  testWidgets('the habit form routes build the habit form', (tester) async {
    for (final path in ['/habits/new', '/habits/abc/edit']) {
      router().go(path);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            routerConfig: router(),
            theme: buildTheme(Brightness.light, AccentKey.terracotta),
            locale: const Locale('it'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(HabitFormScreen), findsOneWidget, reason: path);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('/habits builds the all habits sheet', (tester) async {
    router().go(AppRoutes.habits);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router(),
          theme: buildTheme(Brightness.light, AccentKey.terracotta),
          locale: const Locale('it'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AllHabitsSheet), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('closing a sheet reached with go() returns to the home', (
    tester,
  ) async {
    final own = ProviderContainer(
      overrides: [gameRepositoryProvider.overrideWithValue(repo)],
    );
    final ownRouter = own.read(routerProvider);
    ownRouter.go(AppRoutes.profile);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: own,
        child: MaterialApp.router(
          routerConfig: ownRouter,
          theme: buildTheme(Brightness.light, AccentKey.terracotta),
          locale: const Locale('it'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Chiudi'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(HomeScreen), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    own.dispose();
  });
}
