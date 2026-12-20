import 'package:material_ui/material_ui.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';

/// A group of controls of a form: the [label] above, then the [child].
class FormSection extends StatelessWidget {
  const FormSection({required this.label, required this.child, super.key});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: AppText.tag.copyWith(color: context.colors.text2)),
      const SizedBox(height: Spacing.sm),
      child,
    ],
  );
}
