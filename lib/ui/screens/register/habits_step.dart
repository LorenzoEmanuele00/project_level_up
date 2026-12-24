import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/domain/starter_habits.dart';
import 'package:levelup/state/register_controller.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/l10n/habit_labels.dart';
import 'package:levelup/ui/l10n/l10n.dart';
import 'package:levelup/ui/l10n/starter_habit_labels.dart';
import 'package:levelup/ui/molecules/starter_habit_card.dart';
import 'package:levelup/ui/molecules/two_column_grid.dart';
import 'package:material_ui/material_ui.dart';

/// Above this text scale two cards side by side would break words apart.
const _maxTwoColumnScale = 1.2;

/// Step 4: the habits to start with, any number of the catalogue.
class HabitsStep extends ConsumerWidget {
  const HabitsStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(
      registerControllerProvider.select((s) => s.habits),
    );
    final controller = ref.read(registerControllerProvider.notifier);
    final l10n = context.l10n;
    final cards = [
      for (final habit in StarterHabit.values)
        StarterHabitCard(
          icon: habit.icon,
          hue: habit.hue,
          name: habit.label(l10n),
          detail:
              '${l10n.habitExpGain(habit.difficulty.exp)} · '
              '${habit.difficulty.label(l10n)}',
          selected: selected.contains(habit),
          onTap: () => controller.toggleHabit(habit),
        ),
    ];
    final wide =
        MediaQuery.textScalerOf(context).scale(1) <= _maxTwoColumnScale;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.registerSelectedCount(selected.length),
          style: AppText.tag.copyWith(color: context.colors.text2),
        ),
        const SizedBox(height: Spacing.md),
        if (wide)
          TwoColumnGrid(children: cards)
        else
          for (final (index, card) in cards.indexed) ...[
            if (index > 0) const SizedBox(height: Spacing.gridGap),
            card,
          ],
      ],
    );
  }
}
