import 'package:material_ui/material_ui.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:levelup/ui/motion/pressable.dart';

const _iconSize = 18.0;
const _borderWidth = 1.5;
const _verticalPadding = 14.0;
const _gemIcon = 'gem';

/// One of the rarities of the reward form: gem, name and its [cost] (already
/// formatted, e.g. "25 punti"). Unlike the other options it is tinted with
/// the gold, not the accent, when [selected]: gold is the colour of reward
/// points.
class TierOption extends StatelessWidget {
  const TierOption({
    required this.label,
    required this.cost,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final String cost;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ink = selected ? colors.gold : colors.text2;
    return Pressable(
      onTap: onTap,
      checked: selected,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: selected ? colors.goldSoft : colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.field),
          border: Border.all(
            color: selected ? colors.gold : colors.line,
            width: _borderWidth,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.lg,
            vertical: _verticalPadding,
          ),
          child: Row(
            children: [
              ExcludeSemantics(
                child: AppIcon(_gemIcon, size: _iconSize, color: ink),
              ),
              const SizedBox(width: Spacing.md),
              // With big text the cost goes under the name, never off screen.
              Expanded(
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: Spacing.sm,
                  children: [
                    Text(
                      label,
                      style: AppText.label.copyWith(
                        color: selected ? colors.gold : colors.text,
                      ),
                    ),
                    Text(cost, style: AppText.label.copyWith(color: ink)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
