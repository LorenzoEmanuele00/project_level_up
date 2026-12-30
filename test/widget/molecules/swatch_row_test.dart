import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/ui/molecules/swatch_row.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/widget_host.dart';

Widget _row(double textScale) => widgetHost(
  SizedBox(
    width: 288,
    child: SwatchRow(
      gap: 12,
      children: [
        for (var i = 0; i < 5; i++) SizedBox(key: Key('s$i'), height: 40),
      ],
    ),
  ),
  textScale: textScale,
);

void main() {
  Offset at(WidgetTester tester, int i) =>
      tester.getTopLeft(find.byKey(Key('s$i')));

  testWidgets('keeps every swatch on one line with normal text', (
    tester,
  ) async {
    await tester.pumpWidget(_row(1));

    expect({for (var i = 0; i < 5; i++) at(tester, i).dy}, hasLength(1));
  });

  testWidgets('goes two to a line with large text, all the same width', (
    tester,
  ) async {
    await tester.pumpWidget(_row(2));

    expect(at(tester, 1).dy, at(tester, 0).dy);
    expect(at(tester, 2).dy, greaterThan(at(tester, 0).dy));
    expect(
      tester.getSize(find.byKey(const Key('s4'))).width,
      tester.getSize(find.byKey(const Key('s0'))).width,
    );
  });
}
