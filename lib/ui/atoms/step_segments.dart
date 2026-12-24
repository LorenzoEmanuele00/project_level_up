import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:material_ui/material_ui.dart';

const _height = 4.0;
const _gap = 6.0;

/// Progress of a multi step flow: [count] bars, the first [step] in accent.
class StepSegments extends StatelessWidget {
  const StepSegments({
    required this.step,
    required this.count,
    required this.semanticLabel,
    super.key,
  });

  final int step;
  final int count;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      container: true,
      label: semanticLabel,
      child: Row(
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) const SizedBox(width: _gap),
            Expanded(
              child: SizedBox(
                height: _height,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: i < step ? colors.accent : colors.elev,
                    borderRadius: BorderRadius.circular(AppRadius.bar),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
