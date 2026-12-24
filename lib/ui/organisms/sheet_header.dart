import 'package:material_ui/material_ui.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:levelup/ui/motion/pressable.dart';

const _closeIcon = 'chevron-down';
const _actionIcon = 'add';
const _iconSize = 24.0;

/// Header of a full-height sheet: close chevron on the left, [title], and an
/// optional action ("+") on the right. The action shows only when both
/// [actionLabel] (its accessibility label) and [onAction] are given.
class SheetHeader extends StatelessWidget {
  const SheetHeader({
    required this.title,
    required this.closeLabel,
    required this.onClose,
    this.actionLabel,
    this.onAction,
    this.actionIcon = _actionIcon,
    this.wrapTitle = false,
    super.key,
  });

  final String title;
  final String closeLabel;
  final VoidCallback onClose;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Icon key of the action; a plus by default.
  final String actionIcon;

  /// Lets a long [title] take more lines instead of cutting it.
  final bool wrapTitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final actionLabel = this.actionLabel;
    final onAction = this.onAction;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.lg,
        vertical: Spacing.sm,
      ),
      child: Row(
        children: [
          _IconButton(
            icon: _closeIcon,
            color: colors.onCanvas,
            label: closeLabel,
            onTap: onClose,
          ),
          Expanded(
            child: Text(
              title,
              maxLines: wrapTitle ? null : 1,
              overflow: wrapTitle ? null : TextOverflow.ellipsis,
              style: AppText.sheetTitle.copyWith(color: colors.onCanvas),
            ),
          ),
          if (actionLabel != null && onAction != null)
            _IconButton(
              icon: actionIcon,
              color: colors.accent,
              label: actionLabel,
              onTap: onAction,
            ),
        ],
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  const _IconButton({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  final String icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    semanticLabel: label,
    child: SizedBox.square(
      dimension: AppSizes.minTapTarget,
      child: Center(
        child: AppIcon(icon, size: _iconSize, color: color),
      ),
    ),
  );
}
