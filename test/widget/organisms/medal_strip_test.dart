import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/medals.dart';
import 'package:levelup/ui/atoms/medal_badge.dart';
import 'package:levelup/ui/l10n/medal_labels.dart';
import 'package:levelup/ui/organisms/medal_strip.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/widget_host.dart';

const _metrics = MedalMetrics(
  bestStreak: 12,
  totalCompletions: 100,
  level: 5,
  redemptions: 0,
);

Widget _strip({VoidCallback? onSeeAll, MedalMetrics metrics = _metrics}) =>
    widgetHost(
      SizedBox(
        width: 360,
        child: MedalStrip(
          progress: medalProgressFor(metrics),
          onSeeAll: onSeeAll,
        ),
      ),
    );

void main() {
  testWidgets('shows one badge per track with the highest tier earned', (
    tester,
  ) async {
    await tester.pumpWidget(_strip());

    expect(find.text('Medaglie'), findsOneWidget);
    expect(find.byType(MedalBadge), findsNWidgets(4));
    expect(find.text('Bronzo'), findsNWidgets(2)); // streak, level
    expect(find.text('Argento'), findsOneWidget); // total
    expect(find.text('—'), findsOneWidget); // rewards: nothing yet
  });

  testWidgets('a track with no tier shows a locked badge', (tester) async {
    await tester.pumpWidget(_strip());

    final badges = tester.widgetList<MedalBadge>(find.byType(MedalBadge));
    expect(badges.map((b) => b.state).last, MedalBadgeState.locked);
    expect(badges.map((b) => b.tier).toList(), [
      anything,
      anything,
      anything,
      isNull,
    ]);
  });

  testWidgets('"Vedi tutte" calls onSeeAll', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_strip(onSeeAll: () => taps++));

    await tester.tap(find.text('Vedi tutte →'));

    expect(taps, 1);
  });

  testWidgets('hides the link when there is nowhere to go', (tester) async {
    await tester.pumpWidget(_strip());

    expect(find.text('Vedi tutte →'), findsNothing);
  });

  testWidgets('each badge is announced with track, tier and state', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_strip());

    expect(find.bySemanticsLabel('Streak, Bronzo'), findsOneWidget);
    expect(find.bySemanticsLabel('Ricompense, bloccata'), findsOneWidget);
    handle.dispose();
  });
}
