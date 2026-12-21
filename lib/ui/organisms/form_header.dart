import 'package:material_ui/material_ui.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/motion/pressable.dart';

/// Largest text scale of the header: the two buttons and the title have to
/// share one row, so bigger text is cut (the title) instead of overflowing.
const _maxTextScale = 1.3;

/// Header of a form screen: "cancel" on the left, [title] in the middle and
/// "save" in the accent on the right. Without [onSave] the save button is
/// dimmed and inert (a save is running).
class FormHeader extends StatelessWidget {
  const FormHeader({
    required this.cancelLabel,
    required this.title,
    required this.saveLabel,
    required this.onCancel,
    required this.onSave,
    super.key,
  });

  final String cancelLabel;
  final String title;
  final String saveLabel;
  final VoidCallback onCancel;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: _maxTextScale,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.lg,
          vertical: Spacing.sm,
        ),
        child: Row(
          children: [
            _HeaderButton(
              label: cancelLabel,
              color: colors.text2,
              onTap: onCancel,
            ),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppText.sheetTitle.copyWith(color: colors.text),
              ),
            ),
            _HeaderButton(
              label: saveLabel,
              color: onSave == null ? colors.text3 : colors.accent,
              onTap: onSave,
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    scale: PressScale.small,
    child: ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: AppSizes.minTapTarget,
        minHeight: AppSizes.minTapTarget,
      ),
      child: Center(
        widthFactor: 1,
        child: Text(label, style: AppText.emphasis.copyWith(color: color)),
      ),
    ),
  );
}
