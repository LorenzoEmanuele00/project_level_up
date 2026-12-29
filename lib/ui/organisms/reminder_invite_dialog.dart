import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_button.dart';
import 'package:levelup/ui/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// Offers the daily reminders. True when the user turns them on; false for
/// "not now" and for a tap outside.
Future<bool> showReminderInvite(BuildContext context) async {
  final accepted = await showDialog<bool>(
    context: context,
    builder: (_) => const ReminderInviteDialog(),
  );
  return accepted ?? false;
}

/// The dialog of [showReminderInvite].
class ReminderInviteDialog extends StatelessWidget {
  const ReminderInviteDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Dialog(
      backgroundColor: colors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Semantics(
        scopesRoute: true,
        explicitChildNodes: true,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Spacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                namesRoute: true,
                header: true,
                child: Text(
                  l10n.reminderInviteTitle,
                  style: AppText.sheetTitle.copyWith(color: colors.text),
                ),
              ),
              const SizedBox(height: Spacing.lg),
              AppButton(
                label: l10n.reminderInviteAccept,
                onTap: () => Navigator.of(context).pop(true),
              ),
              const SizedBox(height: Spacing.sm),
              AppButton(
                label: l10n.reminderInviteLater,
                variant: AppButtonVariant.secondary,
                onTap: () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
