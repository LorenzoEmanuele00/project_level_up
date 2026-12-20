import 'package:material_ui/material_ui.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_button.dart';

/// Asks the user to confirm a destructive choice (discard the changes, delete
/// something). Resolves to true when they confirm; false when they keep
/// ([keepLabel]) or close the dialog by tapping outside it.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String body,
  required String keepLabel,
  required String confirmLabel,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => ConfirmDialog(
      title: title,
      body: body,
      keepLabel: keepLabel,
      confirmLabel: confirmLabel,
    ),
  );
  return confirmed ?? false;
}

/// The dialog of [showConfirmDialog]: [title], [body], a primary button that
/// keeps things as they are and a destructive one that confirms.
class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    required this.title,
    required this.body,
    required this.keepLabel,
    required this.confirmLabel,
    super.key,
  });

  final String title;
  final String body;
  final String keepLabel;
  final String confirmLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Dialog(
      backgroundColor: colors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppText.sheetTitle.copyWith(color: colors.text)),
            const SizedBox(height: Spacing.sm),
            Text(body, style: AppText.body.copyWith(color: colors.text2)),
            const SizedBox(height: Spacing.lg),
            AppButton(
              label: keepLabel,
              onTap: () => Navigator.of(context).pop(false),
            ),
            const SizedBox(height: Spacing.sm),
            AppButton(
              label: confirmLabel,
              variant: AppButtonVariant.destructive,
              onTap: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    );
  }
}
