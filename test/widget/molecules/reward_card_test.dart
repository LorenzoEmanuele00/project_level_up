import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/theme/colors.dart';
import 'package:levelup/ui/molecules/reward_card.dart';

import '../../helpers/widget_host.dart';

const _cena = Reward(
  id: 'r1',
  name: 'Cena fuori',
  note: 'ristorante che voglio provare',
  tier: RewardTier.medium,
);

Widget _card(
  int points, {
  Reward reward = _cena,
  VoidCallback? onTap,
  VoidCallback? onEdit,
  Brightness brightness = Brightness.light,
  Locale locale = const Locale('it'),
}) => widgetHost(
  SizedBox(
    width: 340,
    child: RewardCard(
      reward: reward,
      rewardPoints: points,
      onTap: onTap ?? () {},
      onEdit: onEdit,
    ),
  ),
  brightness: brightness,
  locale: locale,
);

AppColors _colors(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(RewardCard))).extension<AppColors>()!;

void main() {
  testWidgets('shows rarity, name, note and cost', (tester) async {
    await tester.pumpWidget(_card(0));

    expect(find.text('MEDIA'), findsOneWidget);
    expect(find.text('Cena fuori'), findsOneWidget);
    expect(find.text('ristorante che voglio provare'), findsOneWidget);
    expect(find.text('25'), findsOneWidget);
    expect(find.text('punti'), findsOneWidget);
  });

  testWidgets('hides the note line when the reward has none', (tester) async {
    await tester.pumpWidget(
      _card(
        0,
        reward: const Reward(id: 'r', name: 'Solo', tier: RewardTier.small),
      ),
    );

    expect(find.text('Solo'), findsOneWidget);
    expect(find.text('ristorante che voglio provare'), findsNothing);
  });

  testWidgets('with enough points the button unlocks', (tester) async {
    await tester.pumpWidget(_card(25));

    expect(find.text('Sblocca · 25 punti'), findsOneWidget);
    expect(find.textContaining('Servono'), findsNothing);
  });

  testWidgets('with more than enough points it still unlocks', (tester) async {
    await tester.pumpWidget(_card(100));

    expect(find.text('Sblocca · 25 punti'), findsOneWidget);
  });

  testWidgets('with too few points it says how many are needed', (
    tester,
  ) async {
    await tester.pumpWidget(_card(24));

    expect(find.text('Servono 1 punti'), findsOneWidget);
    expect(find.textContaining('Sblocca'), findsNothing);
  });

  testWidgets('English labels', (tester) async {
    await tester.pumpWidget(_card(5, locale: const Locale('en')));

    expect(find.text('MEDIUM'), findsOneWidget);
    expect(find.text('Needs 20 points'), findsOneWidget);
  });

  testWidgets('a locked card can still be tapped', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_card(0, onTap: () => taps++));

    await tester.tap(find.text('Servono 25 punti'));

    expect(taps, 1);
  });

  testWidgets('the button is at least 44 px tall', (tester) async {
    await tester.pumpWidget(_card(0));

    final size = tester.getSize(find.text('Servono 25 punti').first);
    final button = tester.getSize(
      find
          .ancestor(
            of: find.text('Servono 25 punti'),
            matching: find.byType(ConstrainedBox),
          )
          .first,
    );

    expect(size.height, greaterThan(0));
    expect(button.height, greaterThanOrEqualTo(44));
  });

  forBothThemes('the affordable button is the accent, the locked an outline', (
    tester,
    brightness,
  ) async {
    await tester.pumpWidget(_card(25, brightness: brightness));
    final colors = _colors(tester);
    Color? buttonFill(String label) {
      final box = tester.widget<DecoratedBox>(
        find
            .ancestor(of: find.text(label), matching: find.byType(DecoratedBox))
            .first,
      );
      return (box.decoration as BoxDecoration).color;
    }

    expect(buttonFill('Sblocca · 25 punti'), colors.accent);

    await tester.pumpWidget(_card(0, brightness: brightness));
    expect(buttonFill('Servono 25 punti'), isNull);
  });

  forBothThemes(
    'rarity colours the label: small blue, medium teal, large accent',
    (tester, brightness) async {
      for (final tier in RewardTier.values) {
        await tester.pumpWidget(
          _card(
            0,
            reward: Reward(id: 'r', name: 'x', tier: tier),
            brightness: brightness,
          ),
        );
        final colors = _colors(tester);
        final text = tester.widget<Text>(
          find
              .byWidgetPredicate(
                (w) =>
                    w is Text &&
                    w.data == w.data?.toUpperCase() &&
                    w.data!.length > 3,
              )
              .first,
        );

        expect(text.style?.color, colors.rewardTier(tier).ink, reason: '$tier');
      }
    },
  );

  group('editing', () {
    testWidgets('a long press asks to edit and does not unlock', (
      tester,
    ) async {
      var edits = 0;
      var taps = 0;
      await tester.pumpWidget(
        _card(25, onTap: () => taps++, onEdit: () => edits++),
      );

      await tester.longPress(find.text('Cena fuori'));

      expect((edits, taps), (1, 0));
    });

    testWidgets('a long press on the button asks to edit, not to unlock', (
      tester,
    ) async {
      var edits = 0;
      var taps = 0;
      await tester.pumpWidget(
        _card(25, onTap: () => taps++, onEdit: () => edits++),
      );

      await tester.longPress(find.text('Sblocca · 25 punti'));

      expect((edits, taps), (1, 0));
    });

    testWidgets('a tap still unlocks when it can be edited', (tester) async {
      var edits = 0;
      var taps = 0;
      await tester.pumpWidget(
        _card(25, onTap: () => taps++, onEdit: () => edits++),
      );

      await tester.tap(find.text('Sblocca · 25 punti'));

      expect((edits, taps), (0, 1));
    });

    testWidgets('screen readers get an "edit reward" action', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_card(25, onEdit: () {}));

      final node = tester.getSemantics(find.text('Cena fuori'));

      final actions = node.getSemanticsData().customSemanticsActionIds;
      expect(actions, isNotEmpty);
      expect(
        actions!.map(CustomSemanticsAction.getAction).map((a) => a?.label),
        contains('Modifica reward'),
      );
      handle.dispose();
    });

    testWidgets('without onEdit a long press does nothing', (tester) async {
      await tester.pumpWidget(_card(25));

      await tester.longPress(find.text('Cena fuori'));

      expect(tester.takeException(), isNull);
    });
  });
}
