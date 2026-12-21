import 'package:material_ui/material_ui.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/motion/pressable.dart';

const _disabledOpacity = .5;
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
    super.key,
  });

  final String label;
  final VoidCallback? onTap;
  final AppButtonVariant variant;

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
      AppButtonVariant.destructive => (red.tint, red.ink, const <BoxShadow>[]),
    };
    final enabled = onTap != null;
    return Opacity(
      opacity: enabled ? 1 : _disabledOpacity,
      child: Pressable(
        onTap: onTap,
        child: SizedBox(
          width: double.infinity,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(AppRadius.cta),
              boxShadow: enabled ? glow : const [],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Spacing.md,
                vertical: _verticalPadding,
              ),
              child: Center(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AppText.emphasis.copyWith(color: ink),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
