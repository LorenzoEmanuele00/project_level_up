import 'package:material_ui/material_ui.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:levelup/ui/motion/pressable.dart';

const _side = 48.0;
const _padding = 11.0;
const _borderWidth = 1.5;

/// One cell of the icon picker: a 48 square with the icon. Selected, it is
/// tinted with the accent and its border and icon take the accent.
class IconCell extends StatelessWidget {
  const IconCell({
    required this.icon,
    required this.selected,
    required this.semanticLabel,
    required this.onTap,
    super.key,
  });

  /// Icon key (see `AppIcons`).
  final String icon;
  final bool selected;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Pressable(
      onTap: onTap,
      scale: PressScale.small,
      semanticLabel: semanticLabel,
      checked: selected,
      child: SizedBox.square(
        dimension: _side,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: selected ? colors.accentSoft : colors.surface,
            borderRadius: BorderRadius.circular(AppRadius.field),
            border: Border.all(
              color: selected ? colors.accent : colors.line,
              width: _borderWidth,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(_padding),
            child: AppIcon(
              icon,
              size: _side - 2 * _padding,
              color: selected ? colors.accent : colors.text2,
            ),
          ),
        ),
      ),
    );
  }
}
