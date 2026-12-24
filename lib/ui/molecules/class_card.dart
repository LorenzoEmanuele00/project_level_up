import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:levelup/ui/motion/pressable.dart';
import 'package:material_ui/material_ui.dart';

const _iconSize = 28.0;
const _borderWidth = 1.5;

/// One hero class of the registration: icon, [name] and [tagline].
class ClassCard extends StatelessWidget {
  const ClassCard({
    required this.icon,
    required this.name,
    required this.tagline,
    required this.selected,
    required this.onTap,
    super.key,
  });

  /// Icon key (see `AppIcons`).
  final String icon;
  final String name;
  final String tagline;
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
          padding: const EdgeInsets.all(Spacing.lg),
          child: Row(
            children: [
              ExcludeSemantics(
                child: AppIcon(
                  icon,
                  size: _iconSize,
                  color: selected ? colors.accent : colors.text2,
                ),
              ),
              const SizedBox(width: Spacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: AppText.label.copyWith(
                        color: selected ? colors.accent : colors.text,
                      ),
                    ),
                    const SizedBox(height: Spacing.xs),
                    Text(
                      tagline,
                      style: AppText.small.copyWith(color: colors.text3),
                    ),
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
