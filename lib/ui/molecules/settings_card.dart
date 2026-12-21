import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// The rounded surface that holds a group of [SettingsRow]s.
class SettingsCard extends StatelessWidget {
  const SettingsCard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.line),
        borderRadius: BorderRadius.circular(AppRadius.sheet),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.sheet),
        child: child,
      ),
    );
  }
}
