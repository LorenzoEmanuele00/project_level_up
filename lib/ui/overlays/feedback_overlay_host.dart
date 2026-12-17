import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/app/router.dart';
import 'package:levelup/domain/game_config.dart';
import 'package:levelup/domain/results.dart';
import 'package:levelup/state/completion_controller.dart';
import 'package:levelup/ui/overlays/exp_overlay.dart';
import 'package:levelup/ui/overlays/level_up_overlay.dart';

/// Puts the celebration of the latest completion above the whole app.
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
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        if (completed != null)
          BlockSemantics(
            child: _Celebration(
              key: ValueKey(completed.completion.id),
              completed: completed,
            ),
          ),
      ],
    );
  }
}

class _Celebration extends ConsumerStatefulWidget {
  const _Celebration({required this.completed, super.key});

  final Completed completed;

  @override
  ConsumerState<_Celebration> createState() => _CelebrationState();
}

class _CelebrationState extends ConsumerState<_Celebration> {
  late final BackButtonDispatcher _root;
  late final ChildBackButtonDispatcher _backButton;

  @override
  void initState() {
    super.initState();
    // The host sits above the Router, so it cannot reach its dispatcher from
    // the widget tree: it takes priority on the router's root dispatcher while
    // the overlay is open, so "back" closes the overlay and not the page.
    _root = ref.read(routerProvider).backButtonDispatcher;
    _backButton = ChildBackButtonDispatcher(_root)
      ..addCallback(_onBack)
      ..takePriority();
  }

  Future<bool> _onBack() async {
    _close();
    return true;
  }

  void _close() => ref.read(completionControllerProvider.notifier).dismiss();

  @override
  void dispose() {
    _backButton.removeCallback(_onBack);
    _root.forget(_backButton);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final completed = widget.completed;
    final hero = completed.hero;
    return switch (completed.feedback) {
      ExpGained(:final exp, :final habitName) => ExpOverlay(
        exp: exp,
        habitName: habitName,
        level: hero.level,
        levelExp: hero.exp,
        expPerLevel: GameConfig.standard.expPerLevel,
        onClose: _close,
      ),
      LevelledUp(:final newLevel, :final rpGained) => LevelUpOverlay(
        level: newLevel,
        rpGained: rpGained,
        rewardPoints: hero.rewardPoints,
        onClose: _close,
        onOpenRewards: () {
          _close();
          _openRewards(ref);
        },
      ),
    };
  }
}

/// Opens the Reward Shop, unless it is already the page on screen.
void _openRewards(WidgetRef ref) {
  final router = ref.read(routerProvider);
  final current = router.routerDelegate.currentConfiguration.uri.path;
  if (current == AppRoutes.rewards) return;
  router.push(AppRoutes.rewards);
}
