import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/theme/colors.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:levelup/ui/molecules/metric_card.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/widget_host.dart';

void main() {
  Widget card(Color color, {String value = '20'}) => SizedBox(
    width: 160,
    child: MetricCard(
      icon: 'flash',
      iconColor: color,
      value: value,
      label: 'EXP oggi',
    ),
  );

  forBothThemes('is a bordered surface with icon, value and label', (
    tester,
    brightness,
  ) async {
    await tester.pumpWidget(
      widgetHost(card(const Color(0xFF000000)), brightness: brightness),
    );
    final colors = tester.element(find.byType(MetricCard)).colors;
    final box =
        tester
                .widget<DecoratedBox>(
                  find.descendant(
                    of: find.byType(MetricCard),
                    matching: find.byType(DecoratedBox),
                  ),
                )
                .decoration
            as BoxDecoration;

    expect(box.color, colors.surface);
    expect(box.border, Border.all(color: colors.line));
    expect(box.borderRadius, BorderRadius.circular(AppRadius.cta));
    final icon = tester.widget<AppIcon>(find.byType(AppIcon));
    expect((icon.name, icon.size), ('flash', 20));
    expect(tester.widget<Text>(find.text('20')).style!.color, colors.text);
    expect(
      tester.widget<Text>(find.text('20')).style!.fontSize,
      AppText.title.fontSize,
    );
    expect(
      tester.widget<Text>(find.text('EXP oggi')).style!.color,
      colors.text2,
    );
  });

  testWidgets('reads as one node without the icon', (tester) async {
    await tester.pumpWidget(widgetHost(card(AppColors.light(Colors.red).gold)));

    final handle = tester.ensureSemantics();
    // No image flag: the decorative icon is not part of the node.
    expect(
      tester.getSemantics(find.text('20')),
      matchesSemantics(label: '20\nEXP oggi'),
    );
    handle.dispose();
  });

  testWidgets('shrinks a long value and large text without overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      widgetHost(
        card(const Color(0xFF000000), value: '1.000.000.000'),
        textScale: 2,
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
