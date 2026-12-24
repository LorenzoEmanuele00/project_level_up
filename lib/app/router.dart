import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:levelup/app/rise_page.dart';
import 'package:levelup/ui/screens/all_habits_sheet.dart';
import 'package:levelup/ui/screens/habit_form_screen.dart';
import 'package:levelup/ui/screens/home_screen.dart';
import 'package:levelup/ui/screens/mission_stats_sheet.dart';
import 'package:levelup/ui/screens/profile_sheet.dart';
import 'package:levelup/ui/screens/reward_form_screen.dart';
import 'package:levelup/ui/screens/reward_shop_sheet.dart';
import 'package:levelup/ui/screens/settings_sheet.dart';

/// Paths of the app routes.
abstract final class AppRoutes {
  static const home = '/';
  static const profile = '/profile';
  static const settings = '/settings';
  static const rewards = '/rewards';
  static const rewardNew = '/rewards/new';

  /// Path of the form that edits the reward [id].
  static String rewardEdit(String id) =>
      '/rewards/${Uri.encodeComponent(id)}/edit';

  /// Pattern of the reward edit route, with the reward id as parameter.
  static const rewardEditPattern = '/rewards/:id/edit';
  static const mission = '/mission';
  static const habits = '/habits';
  static const habitNew = '/habits/new';

  /// Path of the form that edits the habit [id].
  static String habitEdit(String id) =>
      '/habits/${Uri.encodeComponent(id)}/edit';

  /// Pattern of the edit route, with the habit id as parameter.
  static const habitEditPattern = '/habits/:id/edit';
}

/// Closes a sheet; when it is the only page (opened with `go` or a link) it
/// goes to the Home instead of popping an empty stack.
void _close(BuildContext context) =>
    context.canPop() ? context.pop() : context.go(AppRoutes.home);

/// App router: the Home on `/`, the sheets of its sections and the habit and
/// reward forms (new and edit).
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        pageBuilder: (context, state) => risePage(
          key: state.pageKey,
          child: ProfileSheet(
            onClose: () => _close(context),
            onOpenSettings: () =>
                unawaited(GoRouter.of(context).push(AppRoutes.settings)),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.settings,
        pageBuilder: (context, state) => risePage(
          key: state.pageKey,
          child: SettingsSheet(onClose: () => _close(context)),
        ),
      ),
      GoRoute(
        path: AppRoutes.rewards,
        pageBuilder: (context, state) => risePage(
          key: state.pageKey,
          child: RewardShopSheet(onClose: () => _close(context)),
        ),
      ),
      GoRoute(
        path: AppRoutes.rewardNew,
        pageBuilder: (context, state) => risePage(
          key: state.pageKey,
          child: RewardFormScreen(onClose: () => _close(context)),
        ),
      ),
      GoRoute(
        path: AppRoutes.rewardEditPattern,
        pageBuilder: (context, state) => risePage(
          key: state.pageKey,
          child: RewardFormScreen(
            rewardId: state.pathParameters['id'],
            onClose: () => _close(context),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.mission,
        pageBuilder: (context, state) => risePage(
          key: state.pageKey,
          child: MissionStatsSheet(onClose: () => _close(context)),
        ),
      ),
      GoRoute(
        path: AppRoutes.habits,
        pageBuilder: (context, state) => risePage(
          key: state.pageKey,
          child: AllHabitsSheet(onClose: () => _close(context)),
        ),
      ),
      GoRoute(
        path: AppRoutes.habitNew,
        pageBuilder: (context, state) => risePage(
          key: state.pageKey,
          child: HabitFormScreen(onClose: () => _close(context)),
        ),
      ),
      GoRoute(
        path: AppRoutes.habitEditPattern,
        pageBuilder: (context, state) => risePage(
          key: state.pageKey,
          child: HabitFormScreen(
            habitId: state.pathParameters['id'],
            onClose: () => _close(context),
          ),
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
