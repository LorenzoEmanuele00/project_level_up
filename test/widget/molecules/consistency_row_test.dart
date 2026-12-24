import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/ui/atoms/icon_tile.dart';
import 'package:levelup/ui/atoms/progress_bar.dart';
import 'package:levelup/ui/molecules/consistency_row.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/widget_host.dart';
import '../../unit/domain/support/fixtures.dart';

void main() {
  Widget row({bool done = false, String? name, double ratio = 3 / 7}) =>
      SizedBox(
        width: 300,
        child: ConsistencyRow(
          habit: name == null
              ? habitFixture()
              : habitFixture().copyWith(name: name),
          ratio: ratio,
          done: done,
        ),
      );

  forBothThemes('shows the tile, name, percentage and bar', (
    tester,
    brightness,
  ) async {
    await tester.pumpWidget(widgetHost(row(), brightness: brightness));
    final colors = tester.element(find.byType(ConsistencyRow)).colors;
    final tile = tester.widget<IconTile>(find.byType(IconTile));

    expect((tile.icon, tile.size), ('book', 30));
    expect(find.text('Read'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('43%')).style!.color,
      colors.hue(habitFixture().hue).ink,
    );
    expect(
      tester.widget<ProgressBar>(find.byType(ProgressBar)).value,
      closeTo(3 / 7, 1e-9),
    );
  });

  for (final (name, done, alpha) in [
    ('solid when done today', true, 1.0),
    ('faded when still to do', false, .5),
  ]) {
    testWidgets('the bar is $name', (tester) async {
      await tester.pumpWidget(widgetHost(row(done: done)));
      final accent = tester.element(find.byType(ConsistencyRow)).colors.accent;

      expect(tester.widget<ProgressBar>(find.byType(ProgressBar)).fillColors, [
        accent.withValues(alpha: alpha),
      ]);
    });
  }

  for (final (name, done, locale, label) in [
    ('to do', false, 'it', 'Read\n43%'),
    ('done today', true, 'it', 'Read\n43%\nCompletata oggi'),
    ('done today in English', true, 'en', 'Read\n43%\nDone today'),
  ]) {
    testWidgets('reads as one node, $name, without the icon', (tester) async {
      await tester.pumpWidget(
        widgetHost(row(done: done), locale: Locale(locale)),
      );

      final handle = tester.ensureSemantics();
      // No image flag: the decorative icon is not part of the node.
      expect(
        tester.getSemantics(find.text('Read')),
        matchesSemantics(label: label),
      );
      handle.dispose();
    });
  }

  testWidgets('cuts a long name, also with large text', (tester) async {
    await tester.pumpWidget(
      widgetHost(row(name: 'Leggere un libro molto lungo ' * 5), textScale: 2),
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.widget<Text>(find.textContaining('Leggere')).overflow,
      TextOverflow.ellipsis,
    );
  });
}
