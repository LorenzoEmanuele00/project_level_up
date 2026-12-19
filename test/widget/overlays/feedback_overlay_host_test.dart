import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:levelup/app/router.dart';
import 'package:levelup/data/in_memory_game_repository.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/l10n/app_localizations.dart';
import 'package:levelup/state/completion_controller.dart';
import 'package:levelup/state/game_providers.dart';
import 'package:levelup/state/reward_providers.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/ui/overlays/exp_overlay.dart';
import 'package:levelup/ui/overlays/feedback_overlay_host.dart';
import 'package:levelup/ui/overlays/level_up_overlay.dart';
import 'package:levelup/ui/overlays/reward_unlocked_overlay.dart';

final _now = DateTime(2026, 11, 30, 9);

class _Setup {
  _Setup(this.tester);

  final WidgetTester tester;
  final repo = InMemoryGameRepository();
  late final GoRouter router;
  late final GameHero hero;
  final habits = <Habit>[];

  ProviderContainer get container => ProviderScope.containerOf(
    tester.element(find.byType(FeedbackOverlayHost)),
  );

  Future<void> start() async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    hero = (await tester.runAsync(
      () => repo.createHero(
        avatarMode: AvatarMode.initial,
        accent: AccentKey.terracotta,
        theme: ThemeKey.light,
        now: _now,
      ),
    ))!;
    for (final name in ['Uno', 'Due', 'Tre']) {
      habits.add(
        (await tester.runAsync(
          () => repo.createHabit(
            heroId: hero.id,
            name: name,
            icon: 'book',
            difficulty: Difficulty.hard,
            frequency: Frequency.daily,
            hue: HabitHue.teal,
            now: DateTime(2026, 11, 1),
          ),
        ))!,
      );
    }
    router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Text('home')),
        GoRoute(path: AppRoutes.rewards, builder: (_, _) => const Text('shop')),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          gameRepositoryProvider.overrideWithValue(repo),
          clockProvider.overrideWithValue(() => _now),
          routerProvider.overrideWithValue(router),
        ],
        child: MaterialApp.router(
          theme: buildTheme(Brightness.light, AccentKey.terracotta),
          locale: const Locale('it'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routerConfig: router,
          builder: (context, child) => FeedbackOverlayHost(child: child!),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> complete(int habitIndex) async {
    await tester.runAsync(
      () => container
          .read(completionControllerProvider.notifier)
          .complete(habits[habitIndex].id),
    );
    await tester.pumpAndSettle();
  }

  /// Redeems a small reward (the hero earns 10 points first) and lets the
  /// overlay come up. It never settles: the gift wiggles while it is open.
  Future<void> redeemSmallReward() async {
    await tester.runAsync(() async {
      for (var day = 20; day < 25; day++) {
        await repo.completeHabit(habits[0].id, DateTime(2026, 11, day, 9));
      }
      final reward = await repo.createReward(
        heroId: hero.id,
        name: 'Gelato',
        tier: RewardTier.small,
        now: _now,
      );
      await container
          .read(rewardRedeemControllerProvider.notifier)
          .redeem(reward.id);
    });
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> completeAndClose(int habitIndex) async {
    await complete(habitIndex);
    container.read(completionControllerProvider.notifier).dismiss();
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('shows nothing while there is nothing to celebrate', (
    tester,
  ) async {
    final s = _Setup(tester);
    await s.start();

    expect(find.text('home'), findsOneWidget);
    expect(find.byType(ExpOverlay), findsNothing);
    expect(find.byType(LevelUpOverlay), findsNothing);
  });

  testWidgets('shows the EXP overlay over the page after a completion', (
    tester,
  ) async {
    final s = _Setup(tester);
    await s.start();

    await s.complete(0);

    expect(find.byType(ExpOverlay), findsOneWidget);
    expect(find.text('Uno'), findsOneWidget);
    expect(find.text('+40 EXP'), findsOneWidget);
    expect(find.text('Livello 1 · 40/100 EXP'), findsOneWidget);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('"Continua" removes the overlay', (tester) async {
    final s = _Setup(tester);
    await s.start();
    await s.complete(0);

    await tester.tap(find.text('Continua'));
    await tester.pumpAndSettle();

    expect(find.byType(ExpOverlay), findsNothing);
    expect(s.container.read(completionControllerProvider), isNull);
  });

  testWidgets('"Continua" shows the next queued celebration', (tester) async {
    final s = _Setup(tester);
    await s.start();
    await s.complete(0);
    await s.complete(1);
    expect(find.text('Uno'), findsOneWidget);
    expect(find.text('Due'), findsNothing);

    await tester.tap(find.text('Continua'));
    await tester.pumpAndSettle();

    expect(find.byType(ExpOverlay), findsOneWidget);
    expect(find.text('Due'), findsOneWidget);
    expect(find.text('+40 EXP'), findsOneWidget);
    expect(find.text('Livello 1 · 80/100 EXP'), findsOneWidget);
  });

  testWidgets('shows the level up overlay when a level is gained', (
    tester,
  ) async {
    final s = _Setup(tester);
    await s.start();
    await s.completeAndClose(0);
    await s.completeAndClose(1);

    await s.complete(2);

    expect(find.byType(LevelUpOverlay), findsOneWidget);
    expect(find.byType(ExpOverlay), findsNothing);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('+5 Reward Points'), findsOneWidget);
    expect(
      find.text(
        'Ora hai 5 punti. Spendili per sbloccare i premi che ti sei meritato.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('"Continua più tardi" closes it and stays on the page', (
    tester,
  ) async {
    final s = _Setup(tester);
    await s.start();
    await s.completeAndClose(0);
    await s.completeAndClose(1);
    await s.complete(2);

    await tester.tap(find.text('Continua più tardi'));
    await tester.pumpAndSettle();

    expect(find.byType(LevelUpOverlay), findsNothing);
    expect(find.text('home'), findsOneWidget);
    expect(find.text('shop'), findsNothing);
  });

  testWidgets('"Vai al Reward Shop" closes it and opens the shop', (
    tester,
  ) async {
    final s = _Setup(tester);
    await s.start();
    await s.completeAndClose(0);
    await s.completeAndClose(1);
    await s.complete(2);

    await tester.tap(find.text('Vai al Reward Shop'));
    await tester.pumpAndSettle();

    expect(find.byType(LevelUpOverlay), findsNothing);
    expect(find.text('shop'), findsOneWidget);
  });

  testWidgets('the system back button closes the overlay, not the page', (
    tester,
  ) async {
    final s = _Setup(tester);
    await s.start();
    unawaited(s.router.push(AppRoutes.rewards));
    await tester.pumpAndSettle();
    await s.complete(0);
    expect(find.byType(ExpOverlay), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(ExpOverlay), findsNothing);
    expect(find.text('shop'), findsOneWidget);
  });

  testWidgets('shows the reward overlay over the page after a redeem', (
    tester,
  ) async {
    final s = _Setup(tester);
    await s.start();

    await s.redeemSmallReward();

    expect(find.byType(RewardUnlockedOverlay), findsOneWidget);
    expect(find.text('Gelato'), findsOneWidget);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('"Fantastico" removes the reward overlay', (tester) async {
    final s = _Setup(tester);
    await s.start();
    await s.redeemSmallReward();

    await tester.tap(find.text('Fantastico'));
    await tester.pumpAndSettle();

    expect(find.byType(RewardUnlockedOverlay), findsNothing);
  });

  testWidgets('the system back button closes the reward overlay', (
    tester,
  ) async {
    final s = _Setup(tester);
    await s.start();
    unawaited(s.router.push(AppRoutes.rewards));
    await tester.pumpAndSettle();
    await s.redeemSmallReward();
    expect(find.byType(RewardUnlockedOverlay), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(RewardUnlockedOverlay), findsNothing);
    expect(find.text('shop'), findsOneWidget);
  });

  testWidgets('the system back button works as usual with no overlay', (
    tester,
  ) async {
    final s = _Setup(tester);
    await s.start();
    unawaited(s.router.push(AppRoutes.rewards));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('shop'), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('hides the page from screen readers while it is open', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final s = _Setup(tester);
    await s.start();
    bool pageIsReadable() => tester.semantics
        .simulatedAccessibilityTraversal()
        .any((node) => node.label == 'home');
    expect(pageIsReadable(), isTrue);

    await s.complete(0);

    expect(pageIsReadable(), isFalse);
    handle.dispose();
  });
}
