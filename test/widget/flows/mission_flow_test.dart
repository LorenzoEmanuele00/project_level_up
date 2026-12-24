import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/ui/atoms/habit_check.dart';
import 'package:levelup/ui/molecules/consistency_row.dart';
import 'package:levelup/ui/molecules/habit_tile.dart';
import 'package:levelup/ui/molecules/metric_card.dart';
import 'package:levelup/ui/molecules/stat_tile.dart';
import 'package:levelup/ui/organisms/weekly_bar_chart.dart';
import 'package:levelup/ui/screens/home_screen.dart';
import 'package:levelup/ui/screens/mission_stats_sheet.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app_fixture.dart';

void main() {
  /// Home, complete a habit, dismiss the overlay, open the mission.
  Future<void> completeAndOpenMission(
    WidgetTester tester, {
    required String continueLabel,
    Locale locale = const Locale('it'),
    ThemeKey theme = ThemeKey.light,
    bool disableAnimations = false,
  }) async {
    final f = AppFixture(tester);
    await f.seedHero();
    if (theme != ThemeKey.light) {
      await tester.runAsync(
        () => f.repo.updateHeroAppearance(
          heroId: f.hero.id,
          accent: f.hero.accent,
          theme: theme,
          now: fixtureNow,
        ),
      );
    }
    await f.addHabit('Leggere');
    await f.addHabit('Correre');
    await f.pump(locale: locale, disableAnimations: disableAnimations);

    await tester.tap(
      find.descendant(
        of: find.widgetWithText(HabitTile, 'Leggere'),
        matching: find.byType(HabitCheck),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(continueLabel));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(StatTile).first);
    await tester.pumpAndSettle();
  }

  void expectMission(WidgetTester tester) {
    expect(find.byType(MissionStatsSheet), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect(find.byType(MetricCard), findsNWidgets(4));
    expect(find.byType(WeeklyBarChart), findsNWidgets(2));
    expect(find.byType(ConsistencyRow), findsNWidgets(2));
  }

  testWidgets('a completion on the Home shows in the mission', (tester) async {
    await completeAndOpenMission(tester, continueLabel: 'Continua');

    expectMission(tester);
    expect(find.text('1 di 2'), findsOneWidget);
    expect(find.text('1/2 completate · +20 EXP rimasti'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Chiudi'));
    await tester.pumpAndSettle();
    expect(find.byType(MissionStatsSheet), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('works in English, dark, with reduced motion', (tester) async {
    await completeAndOpenMission(
      tester,
      continueLabel: 'Continue',
      locale: const Locale('en'),
      theme: ThemeKey.dark,
      disableAnimations: true,
    );

    expectMission(tester);
    expect(find.text("Today's mission"), findsOneWidget);
    expect(find.text('1 of 2'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.byType(MissionStatsSheet))).brightness,
      Brightness.dark,
    );
  });
}
