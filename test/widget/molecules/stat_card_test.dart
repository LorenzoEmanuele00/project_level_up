import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/theme/palettes.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:levelup/ui/molecules/stat_card.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/widget_host.dart';

Widget _card({
  StatKind kind = StatKind.peach,
  Brightness brightness = Brightness.light,
}) => widgetHost(
  SizedBox(
    width: 160,
    child: StatCard(
      kind: kind,
      icon: 'check',
      value: '145',
      label: 'Completamenti totali',
    ),
  ),
  brightness: brightness,
);

void main() {
  testWidgets('shows the icon, the value and the label', (tester) async {
    await tester.pumpWidget(_card());

    expect(find.text('145'), findsOneWidget);
    expect(find.text('Completamenti totali'), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) => w is AppIcon && w.name == 'check'),
      findsOneWidget,
    );
  });

  testWidgets('is read as one node: value then label', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_card());

    expect(
      tester.getSemantics(find.byType(StatCard)),
      matchesSemantics(label: '145\nCompletamenti totali'),
    );
    handle.dispose();
  });

  for (final brightness in Brightness.values) {
    testWidgets('keeps its pastel colours in ${brightness.name}', (
      tester,
    ) async {
      await tester.pumpWidget(
        _card(kind: StatKind.mint, brightness: brightness),
      );

      final tone = Palettes.stat(StatKind.mint);
      final box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(StatCard),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect((box.decoration as BoxDecoration).color, tone.fill);
      expect(tester.widget<Text>(find.text('145')).style?.color, tone.value);
    });
  }

  testWidgets('a long label wraps instead of overflowing', (tester) async {
    await tester.pumpWidget(
      widgetHost(
        const SizedBox(
          width: 120,
          child: StatCard(
            kind: StatKind.sky,
            icon: 'gift',
            value: '4',
            label: 'Una etichetta molto molto lunga da andare a capo',
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
