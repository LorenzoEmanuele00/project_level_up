import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/ui/molecules/class_card.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/widget_host.dart';

Widget _card({
  bool selected = false,
  VoidCallback? onTap,
  Brightness brightness = Brightness.light,
}) => widgetHost(
  SizedBox(
    width: 300,
    child: ClassCard(
      icon: 'gym',
      name: 'Guerriero',
      tagline: 'Forza & fitness',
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
                of: find.byType(ClassCard),
                matching: find.byType(DecoratedBox),
              ),
            )
            .first
            .decoration
        as BoxDecoration;

void main() {
  testWidgets('shows name and tagline and calls onTap', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_card(onTap: () => taps++));

    await tester.tap(find.text('Guerriero'));

    expect(find.text('Forza & fitness'), findsOneWidget);
    expect(taps, 1);
  });

  forBothThemes('selected is tinted with the accent and announced', (
    tester,
    brightness,
  ) async {
    await tester.pumpWidget(_card(brightness: brightness, selected: true));
    final colors = tester.element(find.byType(ClassCard)).colors;

    expect(_decoration(tester).color, colors.accentSoft);
    expect((_decoration(tester).border! as Border).top.color, colors.accent);
    expect(
      tester.widget<Text>(find.text('Guerriero')).style!.color,
      colors.accent,
    );
    expect(
      tester.getSemantics(find.byType(ClassCard)),
      isSemantics(isButton: true, hasCheckedState: true, isChecked: true),
    );
  });
}
