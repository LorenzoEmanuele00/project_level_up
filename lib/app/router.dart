import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:levelup/app/rise_page.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/state/completion_controller.dart';
import 'package:levelup/state/game_providers.dart';
import 'package:levelup/state/onboarding_controller.dart';
import 'package:levelup/state/reminder_providers.dart';
import 'package:levelup/state/reward_providers.dart';
import 'package:levelup/ui/organisms/reminder_invite_dialog.dart';
import 'package:levelup/ui/screens/all_habits_sheet.dart';
import 'package:levelup/ui/screens/habit_form_screen.dart';
import 'package:levelup/ui/screens/home_screen.dart';
import 'package:levelup/ui/screens/mission_stats_sheet.dart';
import 'package:levelup/ui/screens/profile_edit_screen.dart';
import 'package:levelup/ui/screens/profile_sheet.dart';
import 'package:levelup/ui/screens/register/register_flow.dart';
import 'package:levelup/ui/screens/reward_form_screen.dart';
import 'package:levelup/ui/screens/reward_shop_sheet.dart';
import 'package:levelup/ui/screens/settings_sheet.dart';

/// Paths of the app routes.
abstract final class AppRoutes {
  static const home = '/';
  static const register = '/register';
  static const profile = '/profile';
  static const settings = '/settings';
  static const profileEdit = '/settings/profile/edit';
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

/// Whether [location] is a habit or reward form, where the user may have
/// unsaved work.
bool _isForm(String location) =>
    location == AppRoutes.habitNew ||
    location == AppRoutes.rewardNew ||
    location.endsWith('/edit');

/// Where a tapped reminder leads: to the Home, closing what is over it. An
/// open form stays, so nothing typed is lost; without a hero the guard keeps
/// the registration.
void openHome(GoRouter router) {
  final shown = router.routerDelegate.currentConfiguration;
  if (shown.isNotEmpty && _isForm(shown.last.matchedLocation)) return;
  // Bottom sheets and dialogs are not pages: the router does not close them.
  router.routerDelegate.navigatorKey.currentState?.popUntil(
    (route) => route.settings is Page,
  );
  router.go(AppRoutes.home);
}

/// Closes a sheet; when it is the only page (opened with `go` or a link) it
/// goes to the Home instead of popping an empty stack.
void _close(BuildContext context) =>
    context.canPop() ? context.pop() : context.go(AppRoutes.home);

/// Whether there is no hero yet; null while it is not known (loading or
/// failed), when nothing is redirected.
bool? _needsRegistration(AsyncValue<GameHero?> hero) => switch (hero) {
  AsyncData(:final value) => value == null,
  _ => null,
};

/// Without a hero every path leads to the registration; with one the
/// registration cannot be entered again.
String? _guard(bool? needsRegistration, String location) {
  final registering = location == AppRoutes.register;
  return switch (needsRegistration) {
    true => registering ? null : AppRoutes.register,
    false => registering ? AppRoutes.home : null,
    null => null,
  };
}

/// Once the onboarding closes, offers the reminders. The onboarding only
/// follows the registration, so this happens once.
Future<void> _inviteToReminders(BuildContext context, WidgetRef ref) async {
  final reminders = ref.read(reminderActionsProvider);
  if (await showReminderInvite(context)) await reminders.setEnabled(true);
}

/// The Home. While an overlay covers it (onboarding, celebration, redeemed
/// reward), it cannot be popped: Android then hands "back" to the app, which
/// moves or closes the overlay, instead of closing the app.
class _HomePage extends ConsumerWidget {
  const _HomePage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onboarding = ref.watch(onboardingControllerProvider);
    final completed = ref.watch(completionControllerProvider);
    final redeemed = ref.watch(rewardRedeemControllerProvider);
    final covered = onboarding != null || completed != null || redeemed != null;
    ref.listen(onboardingControllerProvider, (previous, next) {
      if (previous != null && next == null) {
        unawaited(_inviteToReminders(context, ref));
      }
    });
    return PopScope(canPop: !covered, child: const HomeScreen());
  }
}

/// App router: the registration of the first launch, the Home on `/`, the
/// sheets of its sections and the habit and reward forms (new and edit).
final routerProvider = Provider<GoRouter>((ref) {
  // The router is never rebuilt: it only re-runs the redirect when a hero
  // appears or disappears.
  final refresh = ValueNotifier<bool?>(null);
  ref.onDispose(refresh.dispose);
  ref.listen(
    heroProvider.select(_needsRegistration),
    (_, next) => refresh.value = next,
    fireImmediately: true,
  );
  final router = GoRouter(
    refreshListenable: refresh,
    redirect: (context, state) => _guard(refresh.value, state.matchedLocation),
    routes: [
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterFlow(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const _HomePage(),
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
          child: SettingsSheet(
            onClose: () => _close(context),
            onEditProfile: () =>
                unawaited(GoRouter.of(context).push(AppRoutes.profileEdit)),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.profileEdit,
        pageBuilder: (context, state) => risePage(
          key: state.pageKey,
          child: ProfileEditScreen(onClose: () => _close(context)),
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
