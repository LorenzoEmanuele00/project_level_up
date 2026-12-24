import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/molecules/two_column_grid.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/widget_host.dart';

void main() {
  Widget cell(String key, double height) =>
      SizedBox(key: ValueKey(key), height: height);

  Rect rect(WidgetTester tester, String key) =>
      tester.getRect(find.byKey(ValueKey(key)));

  testWidgets('lays cells two per row with equal heights and gaps', (
    tester,
  ) async {
    await tester.pumpWidget(
      widgetHost(
        SizedBox(
          width: 311,
          child: TwoColumnGrid(
            children: [cell('a', 40), cell('b', 60), cell('c', 30)],
          ),
        ),
      ),
    );

    final a = rect(tester, 'a');
    final b = rect(tester, 'b');
    final c = rect(tester, 'c');
    expect(a.width, 150);
    expect(b.left - a.right, Spacing.gridGap);
    expect(a.height, b.height);
    expect(c.top - a.bottom, Spacing.gridGap);
    expect(c.width, 150);
  });

  testWidgets('is empty without children', (tester) async {
    await tester.pumpWidget(widgetHost(const TwoColumnGrid(children: [])));

    expect(tester.takeException(), isNull);
  });
}
