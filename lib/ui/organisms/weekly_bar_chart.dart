import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/mission_stats.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/l10n/week_labels.dart';

const _barAreaHeight = 90.0;
const _minBarHeight = 4.0;
const _barGap = 9.0;
const _barRadius = 6.0;
const _labelGap = Spacing.xs;
const _pastAccentAlpha = .34;
const _pastGoldAlpha = .4;

/// Keeps the line of a day without a value as tall as the others.
const _noValue = ' ';

/// Colour of a [WeeklyBarChart].
enum ChartTone { accent, gold }

/// One bar per day of [days], Monday first, on a surface card. The tallest bar
/// is the week maximum. Today is solid, past days are faded and future days
/// are a thin line without a value.
class WeeklyBarChart extends StatelessWidget {
  const WeeklyBarChart({
    required this.days,
    required this.valueOf,
    required this.tone,
    this.describe,
    super.key,
  });

  /// What a screen reader says for the value of a day, with its unit; the
  /// bare number without it.
  final String Function(int value)? describe;

  final List<DayStats> days;
  final int Function(DayStats day) valueOf;
  final ChartTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final max = days.map(valueOf).fold(1, math.max);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Spacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final (index, day) in days.indexed) ...[
              if (index > 0) const SizedBox(width: _barGap),
              Expanded(
                child: _DayColumn(
                  index: index,
                  day: day,
                  value: valueOf(day),
                  max: max,
                  tone: tone,
                  describe: describe,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DayColumn extends StatelessWidget {
  const _DayColumn({
    required this.index,
    required this.day,
    required this.value,
    required this.max,
    required this.tone,
    required this.describe,
  });

  final String Function(int value)? describe;
  final int index;
  final DayStats day;
  final int value;
  final int max;
  final ChartTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final locale = Localizations.localeOf(context);
    final isFuture = day.phase == DayPhase.future;
    final isToday = day.phase == DayPhase.today;
    final number = NumberFormat.decimalPattern(locale.toString()).format(value);
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _FittedLabel(
          isFuture ? _noValue : number,
          style: AppText.tag.copyWith(color: colors.text),
        ),
        const SizedBox(height: _labelGap),
        SizedBox(
          height: _barAreaHeight,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: _Bar(
              barKey: ValueKey('bar-$index'),
              height: isFuture
                  ? _minBarHeight
                  : math.max(_minBarHeight, _barAreaHeight * value / max),
              color: _color(context),
            ),
          ),
        ),
        const SizedBox(height: _labelGap),
        _FittedLabel(
          weekdayShort(day.day, locale),
          style: AppText.micro.copyWith(
            color: isToday ? colors.text : colors.text2,
          ),
        ),
      ],
    );
    if (isFuture) return ExcludeSemantics(child: column);
    return Semantics(
      container: true,
      label: weekdayFull(day.day, locale),
      value: describe?.call(value) ?? number,
      selected: isToday ? true : null,
      excludeSemantics: true,
      child: column,
    );
  }

  Color _color(BuildContext context) {
    final colors = context.colors;
    final (solid, pastAlpha) = switch (tone) {
      ChartTone.accent => (colors.accent, _pastAccentAlpha),
      ChartTone.gold => (colors.gold, _pastGoldAlpha),
    };
    return switch (day.phase) {
      DayPhase.past => solid.withValues(alpha: pastAlpha),
      DayPhase.today => solid,
      DayPhase.future => colors.line,
    };
  }
}

/// One line that shrinks to the width of its column.
class _FittedLabel extends StatelessWidget {
  const _FittedLabel(this.label, {required this.style});

  final String label;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(label, maxLines: 1, style: style),
  );
}

class _Bar extends StatelessWidget {
  const _Bar({required this.barKey, required this.height, required this.color});

  final Key barKey;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: _minBarHeight, end: height),
    duration: Motion.duration(context, Motion.outLong),
    curve: Motion.out,
    builder: (context, value, _) => SizedBox(
      width: double.infinity,
      height: value,
      child: DecoratedBox(
        key: barKey,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(_barRadius),
        ),
      ),
    ),
  );
}
