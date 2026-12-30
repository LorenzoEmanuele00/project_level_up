import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/theme/colors.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/segmented_control.dart';

import '../../helpers/widget_host.dart';

Widget _control(
  String selected,
  ValueChanged<String> onChanged, {
  Brightness brightness = Brightness.light,
}) => widgetHost(
  SizedBox(
    width: 300,
    child: SegmentedControl<String>(
      segments: const [
        (value: 'a', label: 'Disponibili'),
        (value: 'b', label: 'Sbloccate'),
      ],
      selected: selected,
      onChanged: onChanged,
    ),
  ),
  brightness: brightness,
);

void main() {
  testWidgets('shows every segment label', (tester) async {
    await tester.pumpWidget(_control('a', (_) {}));

    expect(find.text('Disponibili'), findsOneWidget);
    expect(find.text('Sbloccate'), findsOneWidget);
  });

  testWidgets('tapping a segment reports its value', (tester) async {
    final picked = <String>[];
    await tester.pumpWidget(_control('a', picked.add));

    await tester.tap(find.text('Sbloccate'));

    expect(picked, ['b']);
  });

  testWidgets('segments are at least 44 px tall', (tester) async {
    await tester.pumpWidget(_control('a', (_) {}));

    final size = tester.getSize(find.bySemanticsLabel('Disponibili'));

    expect(size.height, AppSizes.minTapTarget);
  });

  testWidgets('announces the selected segment as checked', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_control('b', (_) {}));

    expect(
      tester.getSemantics(find.bySemanticsLabel('Sbloccate')),
      matchesSemantics(
        label: 'Sbloccate',
        isButton: true,
        isEnabled: true,
        hasEnabledState: true,
        isChecked: true,
        hasCheckedState: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  forBothThemes('the selected segment sits on the surface, the track is elev', (
    tester,
    brightness,
  ) async {
    await tester.pumpWidget(_control('a', (_) {}, brightness: brightness));
    final colors = Theme.of(
      tester.element(find.byType(SegmentedControl<String>)),
    ).extension<AppColors>()!;

    final boxes = tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(SegmentedControl<String>),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((b) => b.decoration as BoxDecoration)
        .toList();

    expect(boxes.first.color, colors.elev);
    expect(boxes.where((b) => b.color == colors.surface), hasLength(1));
  });

  testWidgets('stacks its segments with large text instead of shrinking', (
    tester,
  ) async {
    await tester.pumpWidget(
      widgetHost(
        SizedBox(
          width: 280,
          child: SegmentedControl<int>(
            segments: const [
              (value: 0, label: 'Negozio'),
              (value: 1, label: 'Riscattate'),
            ],
            selected: 0,
            onChanged: (_) {},
          ),
        ),
        textScale: 2,
      ),
    );

    expect(
      tester.getCenter(find.text('Riscattate')).dy,
      greaterThan(tester.getCenter(find.text('Negozio')).dy),
    );
  });
}
