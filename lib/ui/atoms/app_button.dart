import 'package:material_ui/material_ui.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:levelup/ui/motion/pressable.dart';

const _disabledAlpha = .5;
const _iconSize = 18.0;
const _verticalPadding = Spacing.md;

/// How prominent a [AppButton] is.
enum AppButtonVariant {
  /// The main action: accent fill with glow.
  primary,

  /// A secondary action: neutral fill.
  secondary,

  /// An action that removes something from view (archive): red tint.
  destructive,
}

/// Full-width action button of the sheets. Without [onTap] it is disabled:
/// dimmed and inert.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onTap,
    this.variant = AppButtonVariant.primary,
    this.icon,
    super.key,
  });

  final String label;
  final VoidCallback? onTap;
  final AppButtonVariant variant;

  /// Icon key (see `AppIcons`) shown before the label.
  final String? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final red = colors.hue(HabitHue.red);
    final (fill, ink, glow) = switch (variant) {
      AppButtonVariant.primary => (
        colors.accent,
        colors.onAccent,
        Shadows.ctaGlow(colors.accent),
      ),
      AppButtonVariant.secondary => (
        colors.elev,
        colors.text,
        const <BoxShadow>[],
      ),
      AppButtonVariant.destructive => (
        red.tint,
        colors.destructiveInk,
        const <BoxShadow>[],
      ),
    };
    final enabled = onTap != null;
    // Disabled dims the colours themselves: an Opacity around the button
    // would draw it (and its glow) on a layer of its own.
    Color dim(Color color) =>
        enabled ? color : color.withValues(alpha: color.a * _disabledAlpha);
    final icon = this.icon;
    final text = Text(
      label,
      textAlign: TextAlign.center,
      style: AppText.emphasis.copyWith(color: dim(ink)),
    );
    return Pressable(
      onTap: onTap,
      child: SizedBox(
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: dim(fill),
            borderRadius: BorderRadius.circular(AppRadius.cta),
            boxShadow: enabled ? glow : const [],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.md,
              vertical: _verticalPadding,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  ExcludeSemantics(
                    child: AppIcon(icon, size: _iconSize, color: dim(ink)),
                  ),
                  const SizedBox(width: Spacing.sm),
                ],
                Flexible(child: text),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
