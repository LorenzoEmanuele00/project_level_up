import 'package:material_ui/material_ui.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:levelup/ui/motion/pressable.dart';

const _iconSize = 17.0;
const _borderWidth = 1.5;
const _verticalPadding = 13.0;
const _horizontalPadding = 14.0;
const _hintGap = 3.0;

/// One of the difficulties of the habit form: icon, name, the EXP it pays
/// ([exp], already formatted) and a short [hint]. Selected, it is tinted with
/// the accent.
class DifficultyOption extends StatelessWidget {
  const DifficultyOption({
    required this.icon,
    required this.label,
    required this.exp,
    required this.hint,
    required this.selected,
    required this.onTap,
    super.key,
  });

  /// Icon key (see `AppIcons`).
  final String icon;
  final String label;
  final String exp;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ink = selected ? colors.accent : colors.text2;
    return Pressable(
      onTap: onTap,
      checked: selected,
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
          padding: const EdgeInsets.symmetric(
            horizontal: _horizontalPadding,
            vertical: _verticalPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  AppIcon(icon, size: _iconSize, color: ink),
                  const SizedBox(width: Spacing.sm),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.label.copyWith(
                        color: selected ? colors.accent : colors.text,
                      ),
                    ),
                  ),
                  const SizedBox(width: Spacing.xs),
                  Text(exp, style: AppText.label.copyWith(color: ink)),
                ],
              ),
              const SizedBox(height: _hintGap),
              Text(hint, style: AppText.small.copyWith(color: colors.text3)),
            ],
          ),
        ),
      ),
    );
  }
}
