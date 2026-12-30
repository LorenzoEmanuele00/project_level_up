import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:material_ui/material_ui.dart';

const _iconSize = 18.0;
const _verticalPadding = 14.0;
const _iconGap = 10.0;

/// A short informational note on the surface, with an icon: it explains a
/// rule next to the control it concerns.
class InfoNote extends StatelessWidget {
  const InfoNote({required this.text, this.icon = 'flash', super.key});

  final String text;

  /// Icon key (see `AppIcons`).
  final String icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.field),
        border: Border.all(color: colors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.lg,
          vertical: _verticalPadding,
        ),
        child: Row(
          // Next to the first line when the text takes several.
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: AppIcon(icon, size: _iconSize, color: colors.gold),
            ),
            const SizedBox(width: _iconGap),
            Expanded(
              child: Text(
                text,
                style: AppText.caption.copyWith(
                  color: colors.text2,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
