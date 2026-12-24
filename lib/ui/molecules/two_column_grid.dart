import 'package:flutter/widgets.dart';
import 'package:levelup/theme/tokens.dart';

const _columns = 2;

/// [children] two per row, the cells of a row as tall as the tallest. An odd
/// last cell keeps the column width.
class TwoColumnGrid extends StatelessWidget {
  const TwoColumnGrid({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var row = 0; row < children.length; row += _columns) ...[
        if (row > 0) const SizedBox(height: Spacing.gridGap),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: children[row]),
              const SizedBox(width: Spacing.gridGap),
              Expanded(
                child: row + 1 < children.length
                    ? children[row + 1]
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ],
    ],
  );
}
