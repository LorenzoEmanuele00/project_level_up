import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/medals.dart';
import 'package:levelup/ui/atoms/medal_badge.dart';
import 'package:levelup/ui/atoms/progress_bar.dart';
import 'package:levelup/ui/molecules/medal_progress_row.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/widget_host.dart';

Widget _row(MedalProgress progress, {Locale locale = const Locale('it')}) =>
    widgetHost(
      SizedBox(width: 360, child: MedalProgressRow(progress: progress)),
      locale: locale,
    );

void main() {
  testWidgets('shows value, missing amount, and both badges', (tester) async {
    await tester.pumpWidget(_row(medalProgress(MedalTrack.streak, 12)));

    expect(find.text('Streak'), findsOneWidget);
    expect(find.text('12 giorni'), findsOneWidget);
    expect(find.text('Mancano 38 giorni'), findsOneWidget);
    expect(find.text('Bronzo'), findsOneWidget);
    expect(find.text('Argento'), findsOneWidget);
    expect(find.byType(MedalBadge), findsNWidgets(2));
  });

  testWidgets('the bar fills towards the next tier', (tester) async {
    await tester.pumpWidget(_row(medalProgress(MedalTrack.streak, 12)));
    await tester.pumpAndSettle();

    final bar = tester.widget<ProgressBar>(find.byType(ProgressBar));
    expect(bar.value, closeTo(.05, 1e-9));
  });

  testWidgets('with nothing earned the first badge is locked and says —', (
    tester,
  ) async {
    await tester.pumpWidget(_row(medalProgress(MedalTrack.reward, 0)));

    final badges = tester.widgetList<MedalBadge>(find.byType(MedalBadge));
    expect(badges.first.tier, isNull);
    expect(find.text('—'), findsOneWidget);
    expect(find.text('Bronzo'), findsOneWidget);
    expect(find.text('Mancano 1 riscatti'), findsNothing);
    expect(find.text('Manca 1 riscatto'), findsOneWidget);
  });

  testWidgets('the maximum has no next badge and a full gold bar', (
    tester,
  ) async {
    await tester.pumpWidget(_row(medalProgress(MedalTrack.level, 31)));
    await tester.pumpAndSettle();

    expect(find.byType(MedalBadge), findsOneWidget);
    expect(find.text('Oro'), findsOneWidget);
    expect(find.text('Liv. 31'), findsOneWidget);
    expect(find.text('Traguardo massimo raggiunto'), findsOneWidget);
    final bar = tester.widget<ProgressBar>(find.byType(ProgressBar));
    expect(bar.value, 1);
    expect(bar.fillColors, hasLength(1));
  });

  testWidgets('is described as one semantic node', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_row(medalProgress(MedalTrack.streak, 12)));

    expect(
      find.bySemanticsLabel(RegExp('Streak.*12 giorni.*Mancano 38 giorni')),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('speaks English', (tester) async {
    await tester.pumpWidget(
      _row(medalProgress(MedalTrack.streak, 12), locale: const Locale('en')),
    );

    expect(find.text('12 days'), findsOneWidget);
    expect(find.text('38 days to go'), findsOneWidget);
  });
}
