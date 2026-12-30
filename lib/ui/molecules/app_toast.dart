import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:material_ui/material_ui.dart';

const _padding = 20.0;
const _iconTile = 44.0;
const _iconTileRadius = 12.0;
const _iconInset = 11.0;
const _gap = 14.0;

/// Card of a toast: an icon on an accent tile, a [title] and a [message].
class AppToast extends StatelessWidget {
  const AppToast({
    required this.icon,
    required this.title,
    required this.message,
    super.key,
  });

  /// Icon key (see `AppIcons`).
  final String icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(_padding),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.accentSoft,
                borderRadius: BorderRadius.circular(_iconTileRadius),
              ),
              child: Padding(
                padding: const EdgeInsets.all(_iconInset),
                child: AppIcon(
                  icon,
                  size: _iconTile - 2 * _iconInset,
                  color: colors.accent,
                ),
              ),
            ),
            const SizedBox(width: _gap),
            Expanded(
              child: Column(
                // As tall as its texts: the toast must not fill the screen.
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppText.emphasis.copyWith(color: colors.text),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    message,
                    style: AppText.caption.copyWith(color: colors.text2),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
