import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/theme/colors.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/ui/molecules/tier_option.dart';

import '../../helpers/widget_host.dart';

Finder _filled(Color color) => find.descendant(
  of: find.byType(TierOption),
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is DecoratedBox &&
        widget.decoration is BoxDecoration &&
        (widget.decoration as BoxDecoration).color == color,
  ),
);

AppColors _colors(WidgetTester tester) =>
    tester.element(find.byType(TierOption)).colors;

TierOption _option({bool selected = false, VoidCallback? onTap}) => TierOption(
  label: 'Media',
  cost: '25 punti',
  selected: selected,
  onTap: onTap ?? () {},
);

void main() {
  testWidgets('shows the rarity and its cost', (tester) async {
    await tester.pumpWidget(widgetHost(SizedBox(width: 340, child: _option())));

    expect(find.text('Media'), findsOneWidget);
    expect(find.text('25 punti'), findsOneWidget);
  });

  testWidgets('reacts to a tap', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      widgetHost(SizedBox(width: 340, child: _option(onTap: () => taps++))),
    );

    await tester.tap(find.text('Media'));

    expect(taps, 1);
  });

  forBothThemes('is tinted with gold, not with the accent, when selected', (
    tester,
    brightness,
  ) async {
    await tester.pumpWidget(
      widgetHost(
        SizedBox(width: 340, child: _option(selected: true)),
        brightness: brightness,
      ),
    );

    final colors = _colors(tester);
    expect(_filled(colors.goldSoft), findsOneWidget);
    expect(_filled(colors.accentSoft), findsNothing);
  });

  forBothThemes('is on the surface when not selected', (
    tester,
    brightness,
  ) async {
    await tester.pumpWidget(
      widgetHost(
        SizedBox(width: 340, child: _option()),
        brightness: brightness,
      ),
    );

    final colors = _colors(tester);
    expect(_filled(colors.surface), findsOneWidget);
    expect(_filled(colors.goldSoft), findsNothing);
  });

  testWidgets('is announced as a checked option, with name and cost', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      widgetHost(SizedBox(width: 340, child: _option(selected: true))),
    );

    expect(
      tester.getSemantics(find.byType(TierOption)),
      matchesSemantics(
        label: 'Media\n25 punti',
        isChecked: true,
        hasCheckedState: true,
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('does not overflow with large text', (tester) async {
    await tester.pumpWidget(
      widgetHost(SizedBox(width: 200, child: _option()), textScale: 2),
    );

    expect(tester.takeException(), isNull);
  });
}
