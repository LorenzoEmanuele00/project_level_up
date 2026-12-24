import 'package:levelup/domain/enums.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/icon_tile.dart';
import 'package:levelup/ui/motion/pressable.dart';
import 'package:material_ui/material_ui.dart';

const _tileSize = 40.0;
const _borderWidth = 1.5;

/// One habit of the registration catalogue: icon, [name] and [detail] (EXP
/// and difficulty, already formatted). Several can be selected.
class StarterHabitCard extends StatelessWidget {
  const StarterHabitCard({
    required this.icon,
    required this.hue,
    required this.name,
    required this.detail,
    required this.selected,
    required this.onTap,
    super.key,
  });

  /// Icon key (see `AppIcons`).
  final String icon;
  final HabitHue hue;
  final String name;
  final String detail;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Pressable(
      onTap: onTap,
      checked: selected,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: selected ? colors.accentSoft : colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(
            color: selected ? colors.accent : colors.line,
            width: _borderWidth,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(Spacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              IconTile(icon, size: _tileSize, hue: hue),
              const SizedBox(height: Spacing.sm),
              Text(
                name,
                style: AppText.label.copyWith(
                  color: selected ? colors.accent : colors.text,
                ),
              ),
              const SizedBox(height: Spacing.xs),
              Text(detail, style: AppText.small.copyWith(color: colors.text3)),
            ],
          ),
        ),
      ),
    );
  }
}
