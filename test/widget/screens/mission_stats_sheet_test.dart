import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/domain/mission_stats.dart';
import 'package:levelup/state/mission_providers.dart';
import 'package:levelup/theme/palettes.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/ui/atoms/progress_ring.dart';
import 'package:levelup/ui/molecules/consistency_row.dart';
import 'package:levelup/ui/molecules/metric_card.dart';
import 'package:levelup/ui/molecules/section_header.dart';
import 'package:levelup/ui/organisms/weekly_bar_chart.dart';
import 'package:levelup/ui/screens/mission_stats_sheet.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/widget_host.dart';
import '../../unit/domain/support/fixtures.dart';
import '../../unit/domain/support/mission_fixture.dart';

MissionStats _stats({List<Habit>? habits, List<Completion>? completions}) =>
    summarizeMission(
      habits: habits ?? missionHabits,
      completions: completions ?? missionCompletions,
      day: missionToday,
    );

void main() {
  Future<void> pump(
    WidgetTester tester,
    AsyncValue<MissionStats> value, {
    VoidCallback? onClose,
    Locale locale = const Locale('it'),
    Brightness brightness = Brightness.light,
    bool disableAnimations = false,
    double textScale = 1,
    Size size = const Size(390, 1600),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [missionStatsProvider.overrideWithValue(value)],
        child: widgetHost(
          MissionStatsSheet(onClose: onClose ?? () {}),
          locale: locale,
          brightness: brightness,
          disableAnimations: disableAnimations,
          textScale: textScale,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the ring and the progress line', (tester) async {
    await pump(tester, AsyncData(_stats()));

    expect(find.text('Missione di oggi'), findsOneWidget);
    final ring = tester.widget<ProgressRing>(find.byType(ProgressRing));
    expect(ring.size, 132);
    expect(ring.value, closeTo(1 / 3, 1e-9));
    expect(
      tester.widget<Text>(find.text('33%')).style!.fontSize,
      AppText.levelXl.fontSize,
    );
    expect(find.text('1 di 3'), findsOneWidget);
    expect(find.text('1/3 completate · +50 EXP rimasti'), findsOneWidget);
  });

  testWidgets('announces the ring with its count and percentage', (
    tester,
  ) async {
    await pump(tester, AsyncData(_stats()));

    final handle = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.byType(ProgressRing)),
      matchesSemantics(label: '1 di 3', value: '33%'),
    );
    handle.dispose();
  });

  testWidgets('says the mission is complete', (tester) async {
    final habits = missionHabits.take(1).toList();
    await pump(tester, AsyncData(_stats(habits: habits)));

    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Missione completata'), findsOneWidget);
  });

  testWidgets('says all is done when nothing is due', (tester) async {
    await pump(
      tester,
      AsyncData(_stats(habits: const [], completions: const [])),
    );

    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Tutto fatto per oggi'), findsOneWidget);
    expect(find.text('Missione completata'), findsNothing);
  });

  testWidgets('speaks English', (tester) async {
    await pump(tester, AsyncData(_stats()), locale: const Locale('en'));

    expect(find.text("Today's mission"), findsOneWidget);
    expect(find.text('1 of 3'), findsOneWidget);
  });

  testWidgets('shows only the header while loading', (tester) async {
    await pump(tester, const AsyncLoading());

    expect(find.text('Missione di oggi'), findsOneWidget);
    expect(find.byType(ProgressRing), findsNothing);
  });

  testWidgets('shows the load error', (tester) async {
    await pump(tester, AsyncError(StateError('boom'), StackTrace.empty));

    expect(find.text('Impossibile caricare le statistiche'), findsOneWidget);
    expect(find.byType(ProgressRing), findsNothing);
  });

  testWidgets('closes from the header', (tester) async {
    var closed = 0;
    await pump(tester, AsyncData(_stats()), onClose: () => closed++);

    await tester.tap(find.bySemanticsLabel('Chiudi'));

    expect(closed, 1);
  });

  List<(String, String, String, Color)> metrics(WidgetTester tester) => [
    for (final card in tester.widgetList<MetricCard>(find.byType(MetricCard)))
      (card.label, card.value, card.icon, card.iconColor),
  ];

  testWidgets('shows the four metrics', (tester) async {
    await pump(tester, AsyncData(_stats()));

    final colors = tester.element(find.byType(MissionStatsSheet)).colors;
    expect(metrics(tester), [
      ('EXP oggi', '20', 'flash', colors.accent),
      ('Streak più lunga', '9', 'flame', Palettes.flame),
      ('Completate 7 giorni', '8', 'check', colors.text),
      ('Tasso settimanale', '40%', 'flash', colors.gold),
    ]);
  });

  testWidgets('formats the metrics for the locale', (tester) async {
    final habits = [habitFixture(bestStreak: 1200)];
    await pump(
      tester,
      AsyncData(_stats(habits: habits, completions: const [])),
      locale: const Locale('en'),
    );

    expect(metrics(tester).map((m) => (m.$1, m.$2)), [
      ('EXP today', '0'),
      ('Longest streak', '1,200'),
      ('Done in 7 days', '0'),
      ('Weekly rate', '0%'),
    ]);
  });

  testWidgets('shows the two weekly charts with their totals', (tester) async {
    await pump(tester, AsyncData(_stats()));

    final headers = tester
        .widgetList<SectionHeader>(find.byType(SectionHeader))
        .map((h) => (h.title, h.actionLabel, h.size, h.onAction))
        .take(2);
    expect(headers, [
      ('Completate questa settimana', '7', SectionSize.md, null),
      ('EXP questa settimana', '160', SectionSize.md, null),
    ]);
    final charts = tester
        .widgetList<WeeklyBarChart>(find.byType(WeeklyBarChart))
        .toList();
    expect(charts.map((c) => c.tone), [ChartTone.accent, ChartTone.gold]);
    expect(charts.first.days.map(charts.first.valueOf), [2, 2, 2, 1, 0, 0, 0]);
    expect(charts.last.days.map(charts.last.valueOf), [
      60,
      30,
      50,
      20,
      0,
      0,
      0,
    ]);
  });

  testWidgets('shows a consistency row for each due habit', (tester) async {
    await pump(tester, AsyncData(_stats()));

    expect(find.text('Costanza per habit'), findsOneWidget);
    final rows = tester.widgetList<ConsistencyRow>(find.byType(ConsistencyRow));
    expect(rows.map((r) => (r.habit.id, r.done)), [
      ('a', true),
      ('b', false),
      ('d', false),
    ]);
    expect(rows.map((r) => r.key), const [
      ValueKey('a'),
      ValueKey('b'),
      ValueKey('d'),
    ]);
    expect(find.text('43%'), findsOneWidget);
    expect(find.text('67%'), findsOneWidget);
    expect(find.text('20%'), findsOneWidget);
  });

  testWidgets('hides the consistency section when nothing is due', (
    tester,
  ) async {
    await pump(
      tester,
      AsyncData(_stats(habits: const [], completions: const [])),
    );

    expect(find.text('Costanza per habit'), findsNothing);
    expect(find.byType(ConsistencyRow), findsNothing);
  });
}
