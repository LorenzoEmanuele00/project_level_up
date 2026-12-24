import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/ui/molecules/starter_habit_card.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/widget_host.dart';

Widget _card({
  bool selected = false,
  VoidCallback? onTap,
  Brightness brightness = Brightness.light,
}) => widgetHost(
  SizedBox(
    width: 160,
    child: StarterHabitCard(
      icon: 'book',
      hue: HabitHue.blue,
      name: 'Lettura 20 min',
      detail: '+10 EXP · Facile',
      selected: selected,
      onTap: onTap ?? () {},
    ),
  ),
  brightness: brightness,
);

BoxDecoration _decoration(WidgetTester tester) =>
    tester
            .widgetList<DecoratedBox>(
              find.descendant(
                of: find.byType(StarterHabitCard),
                matching: find.byType(DecoratedBox),
              ),
            )
            .first
            .decoration
        as BoxDecoration;

void main() {
  testWidgets('shows name and detail and calls onTap', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_card(onTap: () => taps++));

    await tester.tap(find.text('Lettura 20 min'));

    expect(find.text('+10 EXP · Facile'), findsOneWidget);
    expect(taps, 1);
  });

  forBothThemes('off is surface with a line, on is tinted accent', (
    tester,
    brightness,
  ) async {
    await tester.pumpWidget(_card(brightness: brightness));
    final colors = tester.element(find.byType(StarterHabitCard)).colors;
    expect(_decoration(tester).color, colors.surface);
    expect((_decoration(tester).border! as Border).top.color, colors.line);

    await tester.pumpWidget(_card(brightness: brightness, selected: true));

    expect(_decoration(tester).color, colors.accentSoft);
    expect((_decoration(tester).border! as Border).top.color, colors.accent);
    expect(
      tester.widget<Text>(find.text('Lettura 20 min')).style!.color,
      colors.accent,
    );
  });

  testWidgets('announces whether it is selected', (tester) async {
    await tester.pumpWidget(_card(selected: true));

    expect(
      tester.getSemantics(find.byType(StarterHabitCard)),
      isSemantics(isButton: true, hasCheckedState: true, isChecked: true),
    );
  });
}
