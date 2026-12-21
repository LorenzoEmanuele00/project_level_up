import 'package:material_ui/material_ui.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_button.dart';
import 'package:levelup/ui/l10n/l10n.dart';

/// Full-screen message of a form that cannot open (the thing to edit does not
/// exist or did not load), with a button that calls [onClose].
class FormMessage extends StatelessWidget {
  const FormMessage({required this.text, required this.onClose, super.key});

  final String text;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Spacing.lg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                text,
                textAlign: TextAlign.center,
                style: AppText.body.copyWith(color: colors.text2),
              ),
              const SizedBox(height: Spacing.lg),
              AppButton(
                label: context.l10n.sheetClose,
                variant: AppButtonVariant.secondary,
                onTap: onClose,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
