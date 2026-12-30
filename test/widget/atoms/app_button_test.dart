import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/ui/atoms/app_button.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:levelup/ui/motion/pressable.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/widget_host.dart';

void main() {
  for (final variant in AppButtonVariant.values) {
    testWidgets('${variant.name} shows its label and reacts to a tap', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        widgetHost(
          AppButton(label: 'Vai', variant: variant, onTap: () => taps++),
        ),
      );

      await tester.tap(find.text('Vai'));

      expect(taps, 1);
    });
  }

  testWidgets('without onTap the press target is inert and dimmed', (
    tester,
  ) async {
    await tester.pumpWidget(
      widgetHost(const AppButton(label: 'Vai', onTap: null)),
    );

    expect(tester.widget<Pressable>(find.byType(Pressable)).onTap, isNull);
    // Dimmed through the colours: no offscreen layer around the glow.
    expect(find.byType(Opacity), findsNothing);
    expect(tester.widget<Text>(find.text('Vai')).style!.color!.a, lessThan(1));
  });

  testWidgets('can show an icon next to the label', (tester) async {
    await tester.pumpWidget(
      widgetHost(const AppButton(label: 'Fatta', icon: 'check', onTap: null)),
    );

    expect(tester.widget<AppIcon>(find.byType(AppIcon)).name, 'check');
  });
}
