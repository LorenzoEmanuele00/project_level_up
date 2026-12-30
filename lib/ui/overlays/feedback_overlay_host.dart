import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/app/router.dart';
import 'package:levelup/domain/game_config.dart';
import 'package:levelup/domain/results.dart';
import 'package:levelup/state/completion_controller.dart';
import 'package:levelup/state/error_notice.dart';
import 'package:levelup/state/onboarding_controller.dart';
import 'package:levelup/state/reward_providers.dart';
import 'package:levelup/ui/overlays/error_toast.dart';
import 'package:levelup/ui/overlays/exp_overlay.dart';
import 'package:levelup/ui/overlays/level_up_overlay.dart';
import 'package:levelup/ui/overlays/onboarding_overlay.dart';
import 'package:levelup/ui/overlays/reward_unlocked_overlay.dart';

/// Puts the overlays above the whole app: the onboarding of the first launch,
/// the celebration of the latest completion or redeemed reward, and the toast
/// of a failed save.
///
/// It goes in `MaterialApp.router(builder:)`, so the overlay covers the
/// current page and any sheet on top of it. The state lives in
/// [completionControllerProvider]: there is one overlay at a time, and the
/// completions that arrive meanwhile are queued there and appear one after the
/// other as each is closed. While it is open the page below is hidden from
/// screen readers.
class FeedbackOverlayHost extends ConsumerWidget {
  const FeedbackOverlayHost({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final completed = ref.watch(completionControllerProvider);
    final redeemed = ref.watch(rewardRedeemControllerProvider);
    final onboarding = ref.watch(onboardingControllerProvider);
    final failure = ref.watch(errorNoticeProvider);
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        if (onboarding != null)
          BlockSemantics(
            child: _BackScope(
              onBack: ref.read(onboardingControllerProvider.notifier).back,
              child: OnboardingOverlay(
                card: onboarding,
                onNext: ref.read(onboardingControllerProvider.notifier).next,
                onSkip: ref.read(onboardingControllerProvider.notifier).skip,
              ),
            ),
          ),
        if (completed != null)
          BlockSemantics(
            child: _Celebration(
              key: ValueKey(completed.completion.id),
              completed: completed,
            ),
          ),
        if (redeemed != null)
          BlockSemantics(
            child: _BackScope(
              key: ValueKey(redeemed.redemption.id),
              onBack: () =>
                  ref.read(rewardRedeemControllerProvider.notifier).dismiss(),
              child: RewardUnlockedOverlay(
                name: redeemed.redemption.rewardName,
                onClose: () =>
                    ref.read(rewardRedeemControllerProvider.notifier).dismiss(),
              ),
            ),
          ),
        if (failure != null)
          ErrorToast(
            key: ObjectKey(failure),
            notice: failure.notice,
            onClose: ref.read(errorNoticeProvider.notifier).dismiss,
          ),
      ],
    );
  }
}

class _Celebration extends ConsumerWidget {
  const _Celebration({required this.completed, super.key});

  final Completed completed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void close() => ref.read(completionControllerProvider.notifier).dismiss();
    final hero = completed.hero;
    return _BackScope(
      onBack: close,
      child: switch (completed.feedback) {
        ExpGained(:final exp, :final habitName) => ExpOverlay(
          exp: exp,
          habitName: habitName,
          level: hero.level,
          levelExp: hero.exp,
          expPerLevel: GameConfig.standard.expPerLevel,
          onClose: close,
        ),
        LevelledUp(:final newLevel, :final rpGained) => LevelUpOverlay(
          level: newLevel,
          rpGained: rpGained,
          rewardPoints: hero.rewardPoints,
          onClose: close,
          onOpenRewards: () {
            close();
            _openRewards(ref);
          },
        ),
      },
    );
  }
}

/// Makes "back" call [onBack] while [child] (an overlay) is on screen.
///
/// The host sits above the Router, so it cannot reach its dispatcher from the
/// widget tree: the scope takes priority on the router's root dispatcher while
/// it lives, so "back" closes the overlay and not the page.
class _BackScope extends ConsumerStatefulWidget {
  const _BackScope({required this.onBack, required this.child, super.key});

  final VoidCallback onBack;
  final Widget child;

  @override
  ConsumerState<_BackScope> createState() => _BackScopeState();
}

class _BackScopeState extends ConsumerState<_BackScope> {
  late final BackButtonDispatcher _root;
  late final ChildBackButtonDispatcher _backButton;

  @override
  void initState() {
    super.initState();
    _root = ref.read(routerProvider).backButtonDispatcher;
    _backButton = ChildBackButtonDispatcher(_root)
      ..addCallback(_onBack)
      ..takePriority();
  }

  Future<bool> _onBack() async {
    widget.onBack();
    return true;
  }

  @override
  void dispose() {
    _backButton.removeCallback(_onBack);
    _root.forget(_backButton);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Opens the Reward Shop, unless it is already the page on screen.
void _openRewards(WidgetRef ref) {
  final router = ref.read(routerProvider);
  final current = router.routerDelegate.currentConfiguration.uri.path;
  if (current == AppRoutes.rewards) return;
  router.push(AppRoutes.rewards);
}
