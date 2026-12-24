import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/state/register_controller.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_button.dart';
import 'package:levelup/ui/l10n/l10n.dart';
import 'package:levelup/ui/l10n/starter_habit_labels.dart';
import 'package:levelup/ui/molecules/info_note.dart';
import 'package:levelup/ui/organisms/step_scaffold.dart';
import 'package:levelup/ui/screens/register/class_step.dart';
import 'package:levelup/ui/screens/register/habits_step.dart';
import 'package:levelup/ui/screens/register/look_step.dart';
import 'package:levelup/ui/screens/register/name_step.dart';
import 'package:material_ui/material_ui.dart';

/// The registration of the first launch, in five steps: name, look, class,
/// first habits and account. The hero is created at the end of the last one.
class RegisterFlow extends ConsumerWidget {
  const RegisterFlow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(registerControllerProvider);
    final controller = ref.read(registerControllerProvider.notifier);
    final l10n = context.l10n;
    final (eyebrow, title, body) = switch (state.step) {
      1 => (
        l10n.registerNameEyebrow,
        l10n.registerNameTitle,
        l10n.registerNameBody,
      ),
      2 => (
        l10n.registerLookEyebrow,
        l10n.registerLookTitle,
        l10n.registerLookBody,
      ),
      3 => (
        l10n.registerClassEyebrow,
        l10n.registerClassTitle,
        l10n.registerClassBody,
      ),
      4 => (
        l10n.registerHabitsEyebrow,
        l10n.registerHabitsTitle,
        l10n.registerHabitsBody,
      ),
      _ => (
        l10n.registerAccountEyebrow,
        l10n.registerAccountTitle,
        l10n.registerAccountBody,
      ),
    };
    return PopScope(
      // The system back goes to the previous step; on the first it leaves.
      canPop: state.step == 1 && !state.saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) controller.back();
      },
      child: StepScaffold(
        step: state.step,
        stepCount: RegisterState.stepCount,
        progressLabel: l10n.registerProgress(
          state.step,
          RegisterState.stepCount,
        ),
        eyebrow: eyebrow,
        title: title,
        body: body,
        backLabel: l10n.registerBack,
        onBack: state.step > 1 ? controller.back : null,
        footer: _Footer(state: state),
        child: switch (state.step) {
          1 => const NameStep(),
          2 => const LookStep(),
          3 => const ClassStep(),
          4 => const HabitsStep(),
          _ => null,
        },
      ),
    );
  }
}

/// The message of a failed save and the button of the step.
///
/// The button stays in place from one step to the next, so the second tap of
/// a double tap would press the next step's one (and skip a step, or save at
/// once). It ignores taps for a moment after each tap and step change.
class _Footer extends ConsumerStatefulWidget {
  const _Footer({required this.state});

  final RegisterState state;

  @override
  ConsumerState<_Footer> createState() => _FooterState();
}

class _FooterState extends ConsumerState<_Footer>
    with SingleTickerProviderStateMixin {
  /// Runs from a tap or a step change; the button is armed when it is over.
  /// It keeps its length with reduced motion: it is not an animation.
  late final AnimationController _arming = AnimationController(
    vsync: this,
    duration: Motion.outShort,
    animationBehavior: AnimationBehavior.preserve,
    value: 1,
  );

  @override
  void didUpdateWidget(_Footer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.step != widget.state.step) _arming.forward(from: 0);
  }

  @override
  void dispose() {
    _arming.dispose();
    super.dispose();
  }

  void _press() {
    if (!_arming.isCompleted) return;
    // At once: a second tap can come before the next frame.
    _arming.forward(from: 0);
    final controller = ref.read(registerControllerProvider.notifier);
    if (widget.state.step < RegisterState.stepCount) {
      FocusScope.of(context).unfocus();
      controller.next();
      return;
    }
    final l10n = context.l10n;
    unawaited(controller.register(habitName: (habit) => habit.label(l10n)));
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final l10n = context.l10n;
    final last = state.step == RegisterState.stepCount;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (last && state.failed) ...[
          Semantics(
            liveRegion: true,
            child: InfoNote(text: l10n.registerSaveError),
          ),
          const SizedBox(height: Spacing.md),
        ],
        AppButton(
          label: switch (state.step) {
            RegisterState.stepCount => l10n.registerSkip,
            4 => l10n.registerAlmostDone,
            _ => l10n.registerNext,
          },
          onTap: state.saving ? null : _press,
        ),
      ],
    );
  }
}
