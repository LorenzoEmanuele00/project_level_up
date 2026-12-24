import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/mission_stats.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/organisms/weekly_bar_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/widget_host.dart';

/// A week whose Thursday (index 3) is today.
List<DayStats> _week(List<int> values) => [
  for (var i = 0; i < 7; i++)
    DayStats(
      day: DateTime(2026, 12, 14 + i),
      completions: values[i],
      exp: values[i] * 1000,
      phase: i < 3
          ? DayPhase.past
          : i == 3
          ? DayPhase.today
          : DayPhase.future,
    ),
];

void main() {
  Widget chart({
    List<int> values = const [4, 2, 0, 1, 0, 0, 0],
    ChartTone tone = ChartTone.accent,
    double width = 340,
  }) => SizedBox(
    width: width,
    child: WeeklyBarChart(
      days: _week(values),
      valueOf: (d) => tone == ChartTone.gold ? d.exp : d.completions,
      tone: tone,
    ),
  );

  Finder bar(int index) => find.byKey(ValueKey('bar-$index'));

  double height(WidgetTester tester, int index) =>
      tester.getSize(bar(index)).height;

  BoxDecoration decoration(WidgetTester tester, int index) =>
      tester.widget<DecoratedBox>(bar(index)).decoration as BoxDecoration;

  testWidgets('shows seven days, Monday first, with their values', (
    tester,
  ) async {
    await tester.pumpWidget(widgetHost(chart()));
    await tester.pumpAndSettle();

    final labels = ['lun', 'mar', 'mer', 'gio', 'ven', 'sab', 'dom'];
    final lefts = [
      for (final label in labels) tester.getTopLeft(find.text(label)).dx,
    ];
    expect(lefts, [...lefts]..sort());
    expect(find.text('4'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    // Only the past day with nothing done: future days have no value.
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('keeps Monday first in English', (tester) async {
    await tester.pumpWidget(widgetHost(chart(), locale: const Locale('en')));
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.text('Mon')).dx,
      lessThan(tester.getTopLeft(find.text('Sun')).dx),
    );
  });

  testWidgets('scales the bars on the week maximum with a 4px minimum', (
    tester,
  ) async {
    await tester.pumpWidget(widgetHost(chart()));
    await tester.pumpAndSettle();

    final full = height(tester, 0);
    expect(full, greaterThan(40));
    expect(height(tester, 1), closeTo(full / 2, .01));
    expect(height(tester, 3), closeTo(full / 4, .01));
    expect(height(tester, 2), 4);
    expect(height(tester, 5), 4);
  });

  testWidgets('a week without values has only minimum bars', (tester) async {
    await tester.pumpWidget(widgetHost(chart(values: List.filled(7, 0))));
    await tester.pumpAndSettle();

    expect([for (var i = 0; i < 7; i++) height(tester, i)], List.filled(7, 4));
  });

  forBothThemes('colours today solid, the past faded, the future a line', (
    tester,
    brightness,
  ) async {
    for (final (tone, alpha) in [
      (ChartTone.accent, .34),
      (ChartTone.gold, .4),
    ]) {
      await tester.pumpWidget(
        widgetHost(chart(tone: tone), brightness: brightness),
      );
      await tester.pumpAndSettle();
      final colors = tester.element(find.byType(WeeklyBarChart)).colors;
      final solid = tone == ChartTone.gold ? colors.gold : colors.accent;

      expect(decoration(tester, 3).color, solid);
      expect(decoration(tester, 0).color, solid.withValues(alpha: alpha));
      expect(decoration(tester, 4).color, colors.line);
      expect(decoration(tester, 0).borderRadius, BorderRadius.circular(6));
    }
  });

  testWidgets('is a surface card with 9px gaps', (tester) async {
    await tester.pumpWidget(widgetHost(chart()));
    await tester.pumpAndSettle();

    final colors = tester.element(find.byType(WeeklyBarChart)).colors;
    final card =
        tester
                .widget<DecoratedBox>(
                  find
                      .descendant(
                        of: find.byType(WeeklyBarChart),
                        matching: find.byType(DecoratedBox),
                      )
                      .first,
                )
                .decoration
            as BoxDecoration;
    expect(card.color, colors.surface);
    expect(card.borderRadius, BorderRadius.circular(AppRadius.card));
    expect(
      tester.getTopLeft(bar(1)).dx - tester.getTopRight(bar(0)).dx,
      closeTo(9, .01),
    );
  });

  testWidgets('shrinks long values and large text without overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      widgetHost(
        chart(tone: ChartTone.gold, values: List.filled(7, 9999), width: 260),
        textScale: 2.5,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('formats the values for the locale', (tester) async {
    await tester.pumpWidget(
      widgetHost(
        chart(tone: ChartTone.gold, values: const [12, 0, 0, 0, 0, 0, 0]),
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('12,000'), findsOneWidget);
  });

  testWidgets('announces each day up to today and skips the future', (
    tester,
  ) async {
    await tester.pumpWidget(widgetHost(chart()));
    await tester.pumpAndSettle();

    final handle = tester.ensureSemantics();
    expect(
      tester.getSemantics(bar(0)),
      matchesSemantics(label: 'lunedì', value: '4'),
    );
    expect(
      tester.getSemantics(bar(3)),
      matchesSemantics(
        label: 'giovedì',
        value: '1',
        hasSelectedState: true,
        isSelected: true,
      ),
    );
    expect(find.bySemanticsLabel('venerdì'), findsNothing);
    expect(find.bySemanticsLabel('ven'), findsNothing);
    handle.dispose();
  });

  for (final (name, reduced, duration) in [
    ('normal', false, Motion.outLong),
    ('reduced', true, Motion.reducedFade),
  ]) {
    testWidgets('grows the bars with $name motion', (tester) async {
      await tester.pumpWidget(widgetHost(chart(), disableAnimations: reduced));

      final tweens = tester.widgetList<TweenAnimationBuilder<double>>(
        find.byType(TweenAnimationBuilder<double>),
      );
      expect(tweens, isNotEmpty);
      expect(tweens.map((t) => t.duration).toSet(), {duration});
      expect(tweens.map((t) => t.curve).toSet(), {Motion.out});
      await tester.pumpAndSettle();
    });
  }
}
