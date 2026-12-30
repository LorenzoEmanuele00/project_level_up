import 'package:flutter/widgets.dart';
import 'package:levelup/theme/tokens.dart';

const _columnsForLargeText = 2;

/// The colour swatches of a picker: all on one line, or two to a line when the
/// text is large, so that their names are not shrunk back to the normal size.
class SwatchRow extends StatelessWidget {
  const SwatchRow({required this.children, required this.gap, super.key});

  final List<Widget> children;

  /// Space between two swatches of a line.
  final double gap;

  @override
  Widget build(BuildContext context) {
    final large =
        MediaQuery.textScalerOf(context).scale(1) > AppSizes.largeTextScale;
    if (!large) {
      return Row(
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0) SizedBox(width: gap),
            Expanded(child: child),
          ],
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            (constraints.maxWidth - gap * (_columnsForLargeText - 1)) /
            _columnsForLargeText;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}
