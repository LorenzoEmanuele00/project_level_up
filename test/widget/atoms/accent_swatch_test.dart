import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/theme/palettes.dart';
import 'package:levelup/ui/atoms/accent_swatch.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/widget_host.dart';

Widget _swatch({
  AccentKey accent = AccentKey.sage,
  bool selected = false,
  VoidCallback? onTap,
  Brightness brightness = Brightness.light,
  AccentKey themeAccent = AccentKey.terracotta,
}) => widgetHost(
  SizedBox(
    width: 60,
    child: AccentSwatch(
      accent: accent,
      label: 'Salvia',
      selected: selected,
      onTap: onTap ?? () {},
    ),
  ),
  brightness: brightness,
  accent: themeAccent,
);

Finder _filled(Color color) => find.descendant(
  of: find.byType(AccentSwatch),
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is DecoratedBox &&
        widget.decoration is BoxDecoration &&
        (widget.decoration as BoxDecoration).color == color,
  ),
);

void main() {
  group('AccentSwatch', () {
    testWidgets('shows its name and reacts to a tap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_swatch(onTap: () => taps++));

      await tester.tap(find.text('Salvia'));

      expect(find.text('Salvia'), findsOneWidget);
      expect(taps, 1);
    });

    testWidgets('shows the check only when selected', (tester) async {
      await tester.pumpWidget(_swatch());
      expect(find.byType(AppIcon), findsNothing);

      await tester.pumpWidget(_swatch(selected: true));
      expect(find.byType(AppIcon), findsOneWidget);
    });

    testWidgets('is announced as a selected check target', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_swatch(selected: true));

      expect(
        tester.getSemantics(find.byType(AccentSwatch)),
        matchesSemantics(
          label: 'Salvia',
          isButton: true,
          hasCheckedState: true,
          isChecked: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    for (final brightness in Brightness.values) {
      testWidgets('is filled with its own colour whatever the current accent '
          '(${brightness.name})', (tester) async {
        await tester.pumpWidget(
          _swatch(
            accent: AccentKey.slate,
            brightness: brightness,
            themeAccent: AccentKey.rose,
          ),
        );

        expect(_filled(Palettes.accent(AccentKey.slate)), findsOneWidget);
      });
    }
  });
}
