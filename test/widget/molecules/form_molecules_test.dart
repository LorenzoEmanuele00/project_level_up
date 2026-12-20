import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/theme/colors.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/ui/molecules/difficulty_option.dart';
import 'package:levelup/ui/molecules/info_note.dart';

import '../../helpers/widget_host.dart';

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

DifficultyOption _option({bool selected = false, VoidCallback? onTap}) =>
    DifficultyOption(
      icon: 'leaf',
      label: 'Facile',
      exp: '+10',
      hint: 'Gesti quotidiani leggeri',
      selected: selected,
      onTap: onTap ?? () {},
    );

void main() {
  group('DifficultyOption', () {
    testWidgets('shows the name, the EXP and the hint', (tester) async {
      await tester.pumpWidget(
        widgetHost(SizedBox(width: 170, child: _option())),
      );

      expect(find.text('Facile'), findsOneWidget);
      expect(find.text('+10'), findsOneWidget);
      expect(find.text('Gesti quotidiani leggeri'), findsOneWidget);
    });

    testWidgets('reacts to a tap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        widgetHost(SizedBox(width: 170, child: _option(onTap: () => taps++))),
      );

      await tester.tap(find.text('Facile'));

      expect(taps, 1);
    });

    forBothThemes('is tinted with the accent when selected', (
      tester,
      brightness,
    ) async {
      await tester.pumpWidget(
        widgetHost(
          SizedBox(width: 170, child: _option(selected: true)),
          brightness: brightness,
        ),
      );

      expect(
        _filled(DifficultyOption, _colors(tester, DifficultyOption).accentSoft),
        findsOneWidget,
      );
    });

    forBothThemes('is on the surface when not selected', (
      tester,
      brightness,
    ) async {
      await tester.pumpWidget(
        widgetHost(
          SizedBox(width: 170, child: _option()),
          brightness: brightness,
        ),
      );

      final colors = _colors(tester, DifficultyOption);
      expect(_filled(DifficultyOption, colors.surface), findsOneWidget);
      expect(_filled(DifficultyOption, colors.accentSoft), findsNothing);
    });

    testWidgets('does not overflow with large text', (tester) async {
      await tester.pumpWidget(
        widgetHost(SizedBox(width: 170, child: _option()), textScale: 2),
      );

      expect(tester.takeException(), isNull);
    });
  });

  group('InfoNote', () {
    testWidgets('shows its text', (tester) async {
      await tester.pumpWidget(
        widgetHost(const SizedBox(width: 300, child: InfoNote(text: 'Nota'))),
      );

      expect(find.text('Nota'), findsOneWidget);
    });

    forBothThemes('is on the surface', (tester, brightness) async {
      await tester.pumpWidget(
        widgetHost(
          const SizedBox(width: 300, child: InfoNote(text: 'Nota')),
          brightness: brightness,
        ),
      );

      expect(
        _filled(InfoNote, _colors(tester, InfoNote).surface),
        findsOneWidget,
      );
    });

    testWidgets('does not overflow with large text', (tester) async {
      await tester.pumpWidget(
        widgetHost(
          const SizedBox(
            width: 200,
            child: InfoNote(text: 'Una nota molto lunga che va a capo'),
          ),
          textScale: 2,
        ),
      );

      expect(tester.takeException(), isNull);
    });
  });
}
