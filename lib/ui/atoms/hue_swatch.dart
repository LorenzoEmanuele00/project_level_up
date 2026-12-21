import 'package:material_ui/material_ui.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:levelup/ui/motion/pressable.dart';

const _ringWidth = 2.0;
const _ringRadius = AppRadius.field + _ringWidth * 2;
const _checkSize = 18.0;

/// A colour of the hue picker: a square filled with the ink of [hue] and its
/// [label] below. Selected, it shows a check and a double ring (surface, then
/// the hue colour).
class HueSwatch extends StatelessWidget {
  const HueSwatch({
    required this.hue,
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final HabitHue hue;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ink = colors.hue(hue).ink;
    return Pressable(
      onTap: onTap,
      scale: PressScale.small,
      checked: selected,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: selected ? colors.surface : null,
              borderRadius: BorderRadius.circular(_ringRadius),
              border: Border.all(
                color: selected ? ink : Colors.transparent,
                width: _ringWidth,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(_ringWidth),
              child: AspectRatio(
                aspectRatio: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: ink,
                    borderRadius: BorderRadius.circular(AppRadius.field),
                  ),
                  child: Center(
                    child: selected
                        ? AppIcon(
                            'check',
                            size: _checkSize,
                            color: colors.onAccent,
                          )
                        : null,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: Spacing.xs),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.tag.copyWith(color: colors.text2),
          ),
        ],
      ),
    );
  }
}
