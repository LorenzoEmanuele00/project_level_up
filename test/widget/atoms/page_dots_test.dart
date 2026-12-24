import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/ui/atoms/page_dots.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/widget_host.dart';

void main() {
  forBothThemes('the active dot is a 22x7 accent bar, the others 7x7', (
    tester,
    brightness,
  ) async {
    await tester.pumpWidget(
      widgetHost(const PageDots(count: 4, active: 1), brightness: brightness),
    );
    final colors = tester.element(find.byType(PageDots)).colors;
    final dots = find.descendant(
      of: find.byType(PageDots),
      matching: find.byType(DecoratedBox),
    );

    expect(
      [for (var i = 0; i < 4; i++) tester.getSize(dots.at(i))],
      const [Size(7, 7), Size(22, 7), Size(7, 7), Size(7, 7)],
    );
    expect(
      tester
          .widgetList<DecoratedBox>(dots)
          .map((d) => (d.decoration as BoxDecoration).color),
      [colors.line, colors.accent, colors.line, colors.line],
    );
  });
}
