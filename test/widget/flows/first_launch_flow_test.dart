import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/data/game_repository.dart';
import 'package:levelup/data/in_memory_game_repository.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/ui/overlays/onboarding_overlay.dart';
import 'package:levelup/ui/screens/home_screen.dart';
import 'package:levelup/ui/screens/register/register_flow.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app_fixture.dart';

/// Counts the registrations that reach the repository.
class _CountingRepository extends InMemoryGameRepository {
  int calls = 0;

  @override
  Future<GameHero> createHeroWithHabits({
    required AvatarMode avatarMode,
    required AccentKey accent,
    required ThemeKey theme,
    required DateTime now,
    required List<NewHabit> habits,
    String? name,
    String? avatarIcon,
    HeroClass? heroClass,
  }) {
    calls++;
    return super.createHeroWithHabits(
      avatarMode: avatarMode,
      accent: accent,
      theme: theme,
      now: now,
      habits: habits,
      name: name,
      avatarIcon: avatarIcon,
      heroClass: heroClass,
    );
  }
}

/// Fails the first registration.
class _FlakyRepository extends _CountingRepository {
  var _failed = false;

  @override
  Future<GameHero> createHeroWithHabits({
    required AvatarMode avatarMode,
    required AccentKey accent,
    required ThemeKey theme,
    required DateTime now,
    required List<NewHabit> habits,
    String? name,
    String? avatarIcon,
    HeroClass? heroClass,
  }) {
    if (!_failed) {
      _failed = true;
      return Future.error(Exception('disk full'));
    }
    return super.createHeroWithHabits(
      avatarMode: avatarMode,
      accent: accent,
      theme: theme,
      now: now,
      habits: habits,
      name: name,
      avatarIcon: avatarIcon,
      heroClass: heroClass,
    );
  }
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

Future<void> _register(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await _tap(tester, 'Avanti');
  }
  await _tap(tester, 'Quasi fatto');
  await _tap(tester, 'Salta per ora');
}

Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('first launch: registration, onboarding, Home; then the Home', (
    tester,
  ) async {
    final app = AppFixture(tester);
    await app.pump();
    expect(find.byType(RegisterFlow), findsOneWidget);
    expect(find.byType(OnboardingOverlay), findsNothing);

    await tester.enterText(find.byType(TextField), 'Ada');
    await _register(tester);

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('1 / 4'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await _tap(tester, 'Avanti');
    }
    await _tap(tester, 'Inizia ora');

    expect(find.byType(OnboardingOverlay), findsNothing);
    expect(find.text('Allenamento'), findsOneWidget);

    // Relaunch: a new app on the same data.
    await tester.pumpWidget(const SizedBox());
    await AppFixture(tester, repository: app.repo).pump();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(RegisterFlow), findsNothing);
    expect(find.byType(OnboardingOverlay), findsNothing);
  });

  testWidgets('Salta closes the onboarding', (tester) async {
    await AppFixture(tester).pump();
    await _register(tester);

    await _tap(tester, 'Salta');

    expect(find.byType(OnboardingOverlay), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('back goes to the previous card and stops at the first', (
    tester,
  ) async {
    // The framework reports back handling only to a running app.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final handlesBack = <bool>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.setFrameworkHandlesBack') {
          handlesBack.add(call.arguments as bool);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await AppFixture(tester).pump();
    await _register(tester);
    await _tap(tester, 'Avanti');
    expect(handlesBack.last, isTrue, reason: 'Android must ask the app');

    await _back(tester);
    expect(find.text('1 / 4'), findsOneWidget);

    await _back(tester);
    expect(find.text('1 / 4'), findsOneWidget);

    await _tap(tester, 'Salta');
    // The reminder invitation follows the onboarding.
    await _tap(tester, 'Non ora');
    expect(handlesBack.last, isFalse);
  });

  testWidgets('nothing is saved before the last step', (tester) async {
    final app = AppFixture(tester);
    await app.pump();
    await tester.enterText(find.byType(TextField), 'Ada');
    for (var i = 0; i < 3; i++) {
      await _tap(tester, 'Avanti');
    }
    await _tap(tester, 'Quasi fatto');

    expect(await tester.runAsync(() => app.repo.watchHero().first), isNull);
  });

  testWidgets('a failed save shows a message and can be retried', (
    tester,
  ) async {
    final reported = <Object>[];
    final previous = FlutterError.onError;
    FlutterError.onError = (details) => reported.add(details.exception);
    final app = AppFixture(tester, repository: _FlakyRepository());
    await app.pump();
    await _register(tester);
    FlutterError.onError = previous;

    expect(
      find.text('Non è stato possibile salvare. Riprova.'),
      findsOneWidget,
    );
    expect(find.byType(RegisterFlow), findsOneWidget);
    expect(find.byType(OnboardingOverlay), findsNothing);
    expect(reported, hasLength(1));

    await _tap(tester, 'Salta per ora');

    expect(find.byType(OnboardingOverlay), findsOneWidget);
  });

  testWidgets('a double tap on skip creates one hero', (tester) async {
    final repo = _CountingRepository();
    final app = AppFixture(tester, repository: repo);
    await app.pump();
    for (var i = 0; i < 3; i++) {
      await _tap(tester, 'Avanti');
    }
    await _tap(tester, 'Quasi fatto');

    await tester.tap(find.text('Salta per ora'));
    await tester.tap(find.text('Salta per ora'));
    await tester.pumpAndSettle();

    final habits = await tester.runAsync(() => app.repo.watchHabits().first);
    expect(habits, hasLength(3));
    expect(repo.calls, 1);
    expect(tester.takeException(), isNull);
  });

  for (final reduced in [false, true]) {
    final motion = reduced ? 'reduced' : 'normal';

    testWidgets('a double tap on Quasi fatto stops at step 5, $motion motion', (
      tester,
    ) async {
      final repo = _CountingRepository();
      await AppFixture(
        tester,
        repository: repo,
      ).pump(disableAnimations: reduced);
      for (var i = 0; i < 3; i++) {
        await _tap(tester, 'Avanti');
      }

      await tester.tap(find.text('Quasi fatto'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.text('Salta per ora'));
      await tester.pumpAndSettle();

      expect(repo.calls, 0);
      expect(find.text('Salva i tuoi progressi'), findsOneWidget);

      await _tap(tester, 'Salta per ora');
      expect(repo.calls, 1);
    });

    testWidgets('a double tap on Avanti moves one step, $motion motion', (
      tester,
    ) async {
      await AppFixture(tester).pump(disableAnimations: reduced);

      await tester.tap(find.text('Avanti'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.text('Avanti'));
      await tester.pumpAndSettle();

      expect(find.text('Dai un volto al tuo eroe'), findsOneWidget);
    });
  }

  testWidgets('two taps before the next frame move one step', (tester) async {
    await AppFixture(tester).pump();

    await tester.tap(find.text('Avanti'));
    await tester.tap(find.text('Avanti'));
    await tester.pumpAndSettle();

    expect(find.text('Dai un volto al tuo eroe'), findsOneWidget);
  });
}
