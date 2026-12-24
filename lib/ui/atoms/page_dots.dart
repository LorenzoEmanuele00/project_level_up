import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:material_ui/material_ui.dart';

const _side = 7.0;
const _activeWidth = 22.0;
const _gap = 6.0;

/// Position in a pager: one dot per page, the [active] one stretched and in
/// accent. Purely visual: the pager says the position in words.
class PageDots extends StatelessWidget {
  const PageDots({required this.count, required this.active, super.key});

  final int count;
  final int active;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) const SizedBox(width: _gap),
            AnimatedContainer(
              duration: Motion.duration(context, Motion.outShort),
              curve: Motion.out,
              width: i == active ? _activeWidth : _side,
              height: _side,
              decoration: BoxDecoration(
                color: i == active ? colors.accent : colors.line,
                borderRadius: BorderRadius.circular(_side),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
