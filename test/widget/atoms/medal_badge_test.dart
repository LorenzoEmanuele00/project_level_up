import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/theme/palettes.dart';
import 'package:levelup/ui/atoms/medal_badge.dart';
import 'package:levelup/ui/l10n/medal_labels.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/widget_host.dart';

Finder get _circle => find
    .descendant(of: find.byType(MedalBadge), matching: find.byType(Container))
    .first;

BoxDecoration _decoration(WidgetTester tester) =>
    tester.widget<Container>(_circle).decoration! as BoxDecoration;

void main() {
  testWidgets('an earned badge shows the tier gradient and ring', (
    tester,
  ) async {
    await tester.pumpWidget(
      widgetHost(
        const MedalBadge(
          iconKey: 'flame',
          tier: MedalTier.gold,
          state: MedalBadgeState.earned,
        ),
      ),
    );

    final tone = Palettes.medal(MedalTier.gold);
    final decoration = _decoration(tester);
    expect(decoration.gradient, tone.gradient);
    expect(decoration.shape, BoxShape.circle);
    expect(tester.getSize(_circle), const Size.square(54));
    expect(find.byType(Opacity), findsNothing);
  });

  testWidgets('a locked badge is faded and has no tier gradient', (
    tester,
  ) async {
    await tester.pumpWidget(
      widgetHost(
        const MedalBadge(
          iconKey: 'gift',
          tier: null,
          state: MedalBadgeState.locked,
        ),
      ),
    );

    expect(_decoration(tester).gradient, isNull);
    final opacity = tester.widget<Opacity>(find.byType(Opacity));
    expect(opacity.opacity, .6);
  });

  testWidgets('a next badge is smaller and drawn with a dashed ring', (
    tester,
  ) async {
    await tester.pumpWidget(
      widgetHost(
        const MedalBadge(
          iconKey: 'check',
          tier: MedalTier.silver,
          state: MedalBadgeState.next,
        ),
      ),
    );

    expect(tester.getSize(find.byType(MedalBadge)), const Size.square(46));
    // The dashed ring is a foreground decoration; the other states have a
    // solid border or none.
    expect(tester.widget<Container>(_circle).foregroundDecoration, isNotNull);
    expect(_decoration(tester).gradient, isNull);
  });

  testWidgets('size overrides the default', (tester) async {
    await tester.pumpWidget(
      widgetHost(
        const MedalBadge(
          iconKey: 'flash',
          tier: MedalTier.bronze,
          state: MedalBadgeState.earned,
          size: 52,
        ),
      ),
    );

    expect(tester.getSize(find.byType(MedalBadge)), const Size.square(52));
  });

  testWidgets('announces nothing by itself so rows can describe it', (
    tester,
  ) async {
    await tester.pumpWidget(
      widgetHost(
        const MedalBadge(
          iconKey: 'flame',
          tier: MedalTier.bronze,
          state: MedalBadgeState.earned,
        ),
      ),
    );

    expect(find.bySemanticsLabel(RegExp('.+')), findsNothing);
  });
}
