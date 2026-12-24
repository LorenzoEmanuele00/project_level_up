import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:levelup/ui/motion/pressable.dart';
import 'package:material_ui/material_ui.dart';

const _ringWidth = 2.0;
const _ringRadius = AppRadius.field + _ringWidth * 2;
const _checkSize = 18.0;

/// A colour choice: a square filled with [color] and its [label] below.
/// Selected, it shows a check and a double ring (surface, then [color]).
///
/// The shared look of the hue picker and the accent picker.
class SwatchTile extends StatelessWidget {
  const SwatchTile({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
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
                color: selected ? color : Colors.transparent,
                width: _ringWidth,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(_ringWidth),
              child: AspectRatio(
                aspectRatio: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(AppRadius.field),
                  ),
                  child: Center(
                    child: selected
                        ? ExcludeSemantics(
                            child: AppIcon(
                              'check',
                              size: _checkSize,
                              color: colors.onAccent,
                            ),
                          )
                        : null,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: Spacing.xs),
          // Five swatches leave little room: a long name shrinks, not cut.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: AppText.tag.copyWith(color: colors.text2),
            ),
          ),
        ],
      ),
    );
  }
}
