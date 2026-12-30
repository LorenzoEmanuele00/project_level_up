import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:levelup/app/router.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/state/habit_providers.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/icon_tile.dart';
import 'package:levelup/ui/l10n/habit_labels.dart';
import 'package:levelup/ui/l10n/l10n.dart';
import 'package:levelup/ui/molecules/empty_state.dart';
import 'package:levelup/ui/motion/pressable.dart';
import 'package:levelup/ui/organisms/sheet_header.dart';
import 'package:levelup/ui/screens/habit_detail_sheet.dart';
import 'package:material_ui/material_ui.dart';

const _rowIconSize = 44.0;
const _archivedOpacity = .6;

/// Full-height list of every habit, reached from "Vedi tutte" on the Home.
/// Archived habits are hidden until the toggle shows them; they can be
/// restored from the row.
class AllHabitsSheet extends ConsumerStatefulWidget {
  const AllHabitsSheet({required this.onClose, super.key});

  final VoidCallback onClose;

  @override
  ConsumerState<AllHabitsSheet> createState() => _AllHabitsSheetState();
}

class _AllHabitsSheetState extends ConsumerState<AllHabitsSheet> {
  bool _showArchived = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final habits = ref.watch(allHabitsProvider);
    return Scaffold(
      backgroundColor: context.colors.canvas,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetHeader(
              title: l10n.allHabitsTitle,
              closeLabel: l10n.sheetClose,
              onClose: widget.onClose,
              actionLabel: l10n.allHabitsAdd,
              onAction: () =>
                  unawaited(GoRouter.of(context).push(AppRoutes.habitNew)),
            ),
            _ArchivedToggle(
              value: _showArchived,
              onChanged: (value) => setState(() => _showArchived = value),
            ),
            Expanded(
              child: habits.when(
                data: (all) => _HabitList(
                  habits: [
                    for (final habit in all)
                      if (_showArchived || !habit.archived) habit,
                  ],
                ),
                error: (_, _) => Center(child: Text(l10n.allHabitsLoadError)),
                loading: () => const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArchivedToggle extends StatelessWidget {
  const _ArchivedToggle({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
      child: MergeSemantics(
        child: Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.allHabitsShowArchived,
                style: AppText.body.copyWith(color: colors.onCanvas2),
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeTrackColor: colors.accent,
              activeThumbColor: colors.onAccent,
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitList extends StatelessWidget {
  const _HabitList({required this.habits});

  final List<Habit> habits;

  @override
  Widget build(BuildContext context) {
    if (habits.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Align(
          alignment: Alignment.topCenter,
          child: EmptyState(title: context.l10n.allHabitsEmpty),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(Spacing.lg),
      itemCount: habits.length,
      separatorBuilder: (_, _) => const SizedBox(height: Spacing.gridGap),
      itemBuilder: (context, index) => _HabitRow(habit: habits[index]),
    );
  }
}

class _HabitRow extends ConsumerWidget {
  const _HabitRow({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final archived = habit.archived;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        children: [
          Expanded(
            child: Pressable(
              onTap: () => unawaited(showHabitDetail(context, habit.id)),
              child: Padding(
                padding: const EdgeInsets.all(Spacing.md),
                child: Row(
                  children: [
                    // Only the icon fades: faded text falls below AA.
                    Opacity(
                      opacity: archived ? _archivedOpacity : 1,
                      child: IconTile(
                        habit.icon,
                        size: _rowIconSize,
                        hue: habit.hue,
                      ),
                    ),
                    const SizedBox(width: Spacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            habit.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.label.copyWith(color: colors.text),
                          ),
                          Text(
                            l10n.habitDetailSubtitle(
                              habit.frequency.label(l10n),
                              habit.difficulty.label(l10n),
                            ),
                            style: AppText.caption.copyWith(
                              color: colors.text2,
                            ),
                          ),
                          if (archived)
                            Text(
                              l10n.allHabitsArchivedTag,
                              style: AppText.tag.copyWith(color: colors.text2),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (archived)
            Padding(
              padding: const EdgeInsets.only(right: Spacing.sm),
              child: Pressable(
                onTap: () =>
                    unawaited(ref.read(habitActionsProvider).restore(habit.id)),
                child: SizedBox(
                  height: AppSizes.minTapTarget,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
                    child: Center(
                      child: Text(
                        l10n.habitRestore,
                        style: AppText.label.copyWith(color: colors.accent),
                      ),
                    ),
                  ),
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(right: Spacing.md),
              child: Text(
                l10n.habitExpGain(habit.exp),
                style: AppText.tag.copyWith(color: colors.text2),
              ),
            ),
        ],
      ),
    );
  }
}
