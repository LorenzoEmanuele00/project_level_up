import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:levelup/app/router.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/state/completion_controller.dart';
import 'package:levelup/state/habit_providers.dart';
import 'package:levelup/theme/palettes.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_button.dart';
import 'package:levelup/ui/atoms/icon_tile.dart';
import 'package:levelup/ui/l10n/habit_labels.dart';
import 'package:levelup/ui/l10n/l10n.dart';

const _scrimAlpha = .55;
const _handleWidth = 40.0;
const _handleHeight = 5.0;
const _iconSize = 56.0;
const _statGap = Spacing.sm;

/// Opens the detail of the habit [habitId] as a bottom sheet over the current
/// screen. A second call while that screen is covered (a quick double tap) is
/// ignored, so two copies never stack.
Future<void> showHabitDetail(BuildContext context, String habitId) {
  final route = ModalRoute.of(context);
  if (route != null && !route.isCurrent) return Future.value();
  final duration = Motion.reduced(context)
      ? Motion.reducedFade
      : Motion.sheetDuration;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: Palettes.scrim(_scrimAlpha),
    sheetAnimationStyle: AnimationStyle(
      duration: duration,
      reverseDuration: duration,
      curve: Motion.rise,
      reverseCurve: Motion.rise,
    ),
    builder: (_) => HabitDetailSheet(habitId: habitId),
  );
}

/// Facts and actions of one habit: complete it now, edit it, archive it (or
/// restore it when it is archived). It follows the stored habit, so the
/// streak, the totals and the call to action update while it is open.
class HabitDetailSheet extends ConsumerWidget {
  const HabitDetailSheet({required this.habitId, super.key});

  final String habitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loaded = ref.watch(habitProvider(habitId));
    final habit = loaded.value;
    if (loaded.hasError) return const _LoadError();
    if (habit == null) {
      // Loaded but gone: nothing to show, so close the sheet (once, and only
      // while it is still the top route).
      if (loaded.hasValue) _closeSoon(context);
      return const SizedBox.shrink();
    }
    final done = ref.watch(habitDoneTodayProvider(habitId));
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            Spacing.x2,
            Spacing.md,
            Spacing.x2,
            Spacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _Handle(),
              const SizedBox(height: Spacing.lg),
              _Title(habit: habit),
              const SizedBox(height: Spacing.lg),
              _Stats(habit: habit),
              const SizedBox(height: Spacing.x2),
              _Actions(habit: habit, done: done),
            ],
          ),
        ),
      ),
    );
  }
}

void _closeSoon(BuildContext context) =>
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
        unawaited(Navigator.of(context).maybePop());
      }
    });

class _LoadError extends StatelessWidget {
  const _LoadError();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(Spacing.x2),
          child: Text(
            context.l10n.allHabitsLoadError,
            textAlign: TextAlign.center,
            style: AppText.body.copyWith(color: colors.text2),
          ),
        ),
      ),
    );
  }
}

class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) => Center(
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.line,
        borderRadius: BorderRadius.circular(_handleHeight),
      ),
      child: const SizedBox(width: _handleWidth, height: _handleHeight),
    ),
  );
}

class _Title extends StatelessWidget {
  const _Title({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Row(
      children: [
        IconTile(habit.icon, size: _iconSize, hue: habit.hue),
        const SizedBox(width: Spacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                habit.name,
                style: AppText.title.copyWith(color: colors.text),
              ),
              const SizedBox(height: Spacing.xs),
              Text(
                l10n.habitDetailSubtitle(
                  habit.frequency.label(l10n),
                  habit.difficulty.label(l10n),
                ),
                style: AppText.caption.copyWith(color: colors.text2),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    );
    return Row(
      children: [
        _Stat(value: format.format(habit.exp), label: l10n.habitDetailStatExp),
        const SizedBox(width: _statGap),
        _Stat(
          value: format.format(habit.streak),
          label: l10n.habitDetailStatStreak,
        ),
        const SizedBox(width: _statGap),
        _Stat(
          value: format.format(habit.totalCompletions),
          label: l10n.habitDetailStatTotal,
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Expanded(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.bg,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: Spacing.md,
            horizontal: Spacing.sm,
          ),
          child: Column(
            children: [
              Text(
                value,
                style: AppText.statValue.copyWith(color: colors.text),
              ),
              const SizedBox(height: Spacing.xs),
              Text(
                AppText.upper(label),
                textAlign: TextAlign.center,
                style: AppText.statLabel.copyWith(color: colors.text3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Actions extends ConsumerStatefulWidget {
  const _Actions({required this.habit, required this.done});

  final Habit habit;

  /// Null while it is not known yet whether the habit is done today.
  final bool? done;

  @override
  ConsumerState<_Actions> createState() => _ActionsState();
}

class _ActionsState extends ConsumerState<_Actions> {
  /// An archive is running: taps on the actions are ignored, so a double tap
  /// cannot pop the page under the sheet.
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final habit = widget.habit;
    final done = widget.done;
    final canComplete = done == false && !habit.archived;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton(
          label: done ?? false
              ? l10n.habitDetailCompleted
              : l10n.habitDetailComplete,
          // Done is told by a tick too, not only by the dimmed colours.
          icon: done ?? false ? 'check' : null,
          onTap: canComplete ? _complete : null,
        ),
        const SizedBox(height: Spacing.sm),
        AppButton(
          label: l10n.habitDetailEdit,
          variant: AppButtonVariant.secondary,
          onTap: _busy ? null : _edit,
        ),
        const SizedBox(height: Spacing.sm),
        if (habit.archived)
          AppButton(
            label: l10n.habitRestore,
            variant: AppButtonVariant.secondary,
            onTap: _busy ? null : () => unawaited(_restore()),
          )
        else
          AppButton(
            label: l10n.habitDetailArchive,
            variant: AppButtonVariant.destructive,
            onTap: _busy ? null : () => unawaited(_archive()),
          ),
      ],
    );
  }

  void _complete() => unawaited(
    ref.read(completionControllerProvider.notifier).complete(widget.habit.id),
  );

  void _edit() {
    final route = ModalRoute.of(context);
    if (route == null || !route.isCurrent) return;
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    unawaited(router.push(AppRoutes.habitEdit(widget.habit.id)));
  }

  Future<void> _restore() async {
    setState(() => _busy = true);
    await ref.read(habitActionsProvider).restore(widget.habit.id);
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _archive() async {
    final route = ModalRoute.of(context);
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    final archived = await ref
        .read(habitActionsProvider)
        .archive(widget.habit.id);
    if (!mounted) return;
    // Pop only this sheet: it may have been dismissed while saving.
    if (archived && route != null && route.isCurrent) {
      navigator.pop();
      return;
    }
    setState(() => _busy = false);
  }
}
