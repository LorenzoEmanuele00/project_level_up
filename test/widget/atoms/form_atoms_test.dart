import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/theme/colors.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:levelup/ui/atoms/form_text_field.dart';
import 'package:levelup/ui/atoms/hue_swatch.dart';
import 'package:levelup/ui/atoms/icon_cell.dart';
import 'package:levelup/ui/atoms/option_chip.dart';

import '../../helpers/widget_host.dart';

/// Finds a box of [within] filled with [color].
Finder _filled(Type within, Color color) => find.descendant(
  of: find.byType(within),
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is DecoratedBox &&
        widget.decoration is BoxDecoration &&
        (widget.decoration as BoxDecoration).color == color,
  ),
);

AppColors _colors(WidgetTester tester, Type of) =>
    tester.element(find.byType(of)).colors;

void main() {
  group('OptionChip', () {
    testWidgets('shows the label and reacts to a tap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        widgetHost(
          OptionChip(
            label: 'Ogni giorno',
            selected: false,
            onTap: () => taps++,
          ),
        ),
      );

      await tester.tap(find.text('Ogni giorno'));

      expect(find.text('Ogni giorno'), findsOneWidget);
      expect(taps, 1);
    });

    testWidgets('is at least 44 high', (tester) async {
      await tester.pumpWidget(
        widgetHost(OptionChip(label: 'x', selected: false, onTap: () {})),
      );

      expect(tester.getSize(find.byType(OptionChip)).height, greaterThan(43.9));
    });

    forBothThemes('is filled with the accent when selected', (
      tester,
      brightness,
    ) async {
      await tester.pumpWidget(
        widgetHost(
          OptionChip(label: 'x', selected: true, onTap: () {}),
          brightness: brightness,
        ),
      );

      expect(
        _filled(OptionChip, _colors(tester, OptionChip).accent),
        findsOneWidget,
      );
    });

    forBothThemes('is filled with the surface when not selected', (
      tester,
      brightness,
    ) async {
      await tester.pumpWidget(
        widgetHost(
          OptionChip(label: 'x', selected: false, onTap: () {}),
          brightness: brightness,
        ),
      );

      final colors = _colors(tester, OptionChip);
      expect(_filled(OptionChip, colors.surface), findsOneWidget);
      expect(_filled(OptionChip, colors.accent), findsNothing);
    });
  });

  group('IconCell', () {
    testWidgets('is a 48 square that reacts to a tap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        widgetHost(
          IconCell(
            icon: 'book',
            selected: false,
            semanticLabel: 'Icona book',
            onTap: () => taps++,
          ),
        ),
      );

      await tester.tap(find.bySemanticsLabel('Icona book'));

      expect(tester.getSize(find.byType(IconCell)), const Size(48, 48));
      expect(taps, 1);
    });

    forBothThemes('is tinted with the accent when selected', (
      tester,
      brightness,
    ) async {
      await tester.pumpWidget(
        widgetHost(
          IconCell(
            icon: 'book',
            selected: true,
            semanticLabel: 'Icona book',
            onTap: () {},
          ),
          brightness: brightness,
        ),
      );

      expect(
        _filled(IconCell, _colors(tester, IconCell).accentSoft),
        findsOneWidget,
      );
    });

    forBothThemes('is on the surface when not selected', (
      tester,
      brightness,
    ) async {
      await tester.pumpWidget(
        widgetHost(
          IconCell(
            icon: 'book',
            selected: false,
            semanticLabel: 'Icona book',
            onTap: () {},
          ),
          brightness: brightness,
        ),
      );

      final colors = _colors(tester, IconCell);
      expect(_filled(IconCell, colors.surface), findsOneWidget);
      expect(_filled(IconCell, colors.accentSoft), findsNothing);
    });
  });

  group('HueSwatch', () {
    testWidgets('shows its name and reacts to a tap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        widgetHost(
          SizedBox(
            width: 60,
            child: HueSwatch(
              hue: HabitHue.gold,
              label: 'Oro',
              selected: false,
              onTap: () => taps++,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Oro'));

      expect(find.text('Oro'), findsOneWidget);
      expect(taps, 1);
    });

    testWidgets('shows the check only when selected', (tester) async {
      Future<void> pump({required bool selected}) => tester.pumpWidget(
        widgetHost(
          SizedBox(
            width: 60,
            child: HueSwatch(
              hue: HabitHue.blue,
              label: 'Blu',
              selected: selected,
              onTap: () {},
            ),
          ),
        ),
      );

      await pump(selected: false);
      expect(find.byType(AppIcon), findsNothing);

      await pump(selected: true);
      expect(find.byType(AppIcon), findsOneWidget);
    });

    forBothThemes('is filled with the ink of its hue', (
      tester,
      brightness,
    ) async {
      await tester.pumpWidget(
        widgetHost(
          SizedBox(
            width: 60,
            child: HueSwatch(
              hue: HabitHue.green,
              label: 'Verde',
              selected: false,
              onTap: () {},
            ),
          ),
          brightness: brightness,
        ),
      );

      final ink = _colors(tester, HueSwatch).hue(HabitHue.green).ink;
      expect(_filled(HueSwatch, ink), findsOneWidget);
    });
  });

  group('FormTextField', () {
    testWidgets('disabled, it cannot be typed in, not even by a keyboard', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        widgetHost(
          FormTextField(
            label: 'NOME',
            controller: controller,
            maxLength: 24,
            enabled: false,
          ),
        ),
      );

      expect(
        tester.widget<EditableText>(find.byType(EditableText)).readOnly,
        isTrue,
      );
    });

    Widget field(TextEditingController controller, {int maxLength = 40}) =>
        widgetHost(
          SizedBox(
            width: 300,
            child: FormTextField(
              label: 'NOME HABIT',
              hint: 'Es. Allenamento',
              controller: controller,
              maxLength: maxLength,
            ),
          ),
        );

    testWidgets('the large variant is 56 high, centred, label hidden', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        widgetHost(
          SizedBox(
            width: 300,
            child: FormTextField(
              label: 'NOME',
              hint: 'Nome',
              controller: controller,
              maxLength: 24,
              large: true,
            ),
          ),
        ),
      );

      expect(find.text('NOME'), findsNothing);
      expect(find.bySemanticsLabel(RegExp('NOME')), findsOneWidget);
      final box = find.ancestor(
        of: find.byType(TextField),
        matching: find.byType(DecoratedBox),
      );
      expect(tester.getSize(box.first).height, 56);
      expect(
        tester.widget<TextField>(find.byType(TextField)).textAlign,
        TextAlign.center,
      );
    });

    testWidgets('shows the label and the hint', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(field(controller));

      expect(find.text('NOME HABIT'), findsOneWidget);
      expect(find.text('Es. Allenamento'), findsOneWidget);
    });

    testWidgets('writes what is typed to the controller', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(field(controller));

      await tester.enterText(find.byType(EditableText), 'Corsa');

      expect(controller.text, 'Corsa');
    });

    testWidgets('does not accept more than the maximum length', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(field(controller, maxLength: 5));

      await tester.enterText(find.byType(EditableText), 'abcdefgh');

      expect(controller.text, 'abcde');
    });

    testWidgets('counts a character outside the BMP as one', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(field(controller, maxLength: 3));

      await tester.enterText(find.byType(EditableText), '😀😀😀😀😀');

      expect(controller.text.runes.length, 3);
    });

    double fieldHeight(WidgetTester tester) => tester
        .getSize(
          find
              .ancestor(
                of: find.byType(EditableText),
                matching: find.byWidgetPredicate(
                  (widget) =>
                      widget is ConstrainedBox &&
                      widget.constraints.minHeight == 52,
                ),
              )
              .first,
        )
        .height;

    testWidgets('is 52 high with normal text', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(field(controller));

      expect(fieldHeight(tester), 52);
    });

    testWidgets('grows with large text instead of clipping it', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        widgetHost(
          SizedBox(
            width: 300,
            child: FormTextField(
              label: 'NOME HABIT',
              controller: controller,
              maxLength: 40,
            ),
          ),
          textScale: 2.5,
        ),
      );

      expect(fieldHeight(tester), greaterThan(52));
      expect(tester.takeException(), isNull);
    });

    testWidgets('draws the accent border while it has the focus', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(field(controller));
      final accent = _colors(tester, FormTextField).accent;
      Finder accentBorder() => find.descendant(
        of: find.byType(FormTextField),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox &&
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).border?.top.color == accent,
        ),
      );

      expect(accentBorder(), findsNothing);

      await tester.tap(find.byType(EditableText));
      await tester.pump();

      expect(accentBorder(), findsOneWidget);
    });
  });
}
