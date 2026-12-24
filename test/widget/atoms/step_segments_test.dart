import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/ui/atoms/step_segments.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/widget_host.dart';

void main() {
  forBothThemes('fills the segments up to the step in accent', (
    tester,
    brightness,
  ) async {
    await tester.pumpWidget(
      widgetHost(
        const StepSegments(step: 2, count: 5, semanticLabel: 'Passo 2 di 5'),
        brightness: brightness,
      ),
    );
    final colors = tester.element(find.byType(StepSegments)).colors;

    final fills = tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(StepSegments),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((box) => (box.decoration as BoxDecoration).color);

    expect(fills, [
      colors.accent,
      colors.accent,
      colors.elev,
      colors.elev,
      colors.elev,
    ]);
    expect(find.bySemanticsLabel('Passo 2 di 5'), findsOneWidget);
  });
}
