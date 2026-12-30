import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:levelup/domain/mission_stats.dart';
import 'package:levelup/domain/today.dart';
import 'package:levelup/l10n/app_localizations.dart';
import 'package:levelup/state/mission_providers.dart';
import 'package:levelup/theme/palettes.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/progress_ring.dart';
import 'package:levelup/ui/l10n/l10n.dart';
import 'package:levelup/ui/molecules/consistency_row.dart';
import 'package:levelup/ui/molecules/metric_card.dart';
import 'package:levelup/ui/molecules/section_header.dart';
import 'package:levelup/ui/molecules/two_column_grid.dart';
import 'package:levelup/ui/organisms/sheet_header.dart';
import 'package:levelup/ui/organisms/weekly_bar_chart.dart';
import 'package:material_ui/material_ui.dart';

/// Above this text scale the metrics take one column.
const _maxTwoColumnScale = 1.3;
const _ringSize = 132.0;
const _sectionGap = Spacing.x2;
const _ringTextPadding = EdgeInsets.all(Spacing.lg);
const _bodyPadding = EdgeInsets.fromLTRB(
  Spacing.lg,
  Spacing.sm,
  Spacing.lg,
  Spacing.x3,
);

/// Full-height "today's mission": the ring of the due habits done today and
/// the statistics of the week.
class MissionStatsSheet extends ConsumerWidget {
  const MissionStatsSheet({required this.onClose, super.key});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final stats = ref.watch(missionStatsProvider);
    final loaded = stats.value;

    final Widget body;
    if (stats.hasError) {
      body = const _LoadError();
    } else if (loaded == null) {
      body = const SizedBox.shrink();
    } else {
      body = _MissionBody(stats: loaded);
    }
    return Scaffold(
      backgroundColor: context.colors.canvas,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetHeader(
              title: l10n.missionTitle,
              closeLabel: l10n.sheetClose,
              onClose: onClose,
              wrapTitle: true,
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError();

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(Spacing.x2),
      child: Text(
        context.l10n.missionLoadError,
        textAlign: TextAlign.center,
        style: AppText.body.copyWith(color: context.colors.onCanvas2),
      ),
    ),
  );
}

class _MissionBody extends StatelessWidget {
  const _MissionBody({required this.stats});

  final MissionStats stats;

  @override
  Widget build(BuildContext context) => ListView(
    padding: _bodyPadding,
    children: [
      _RingBlock(today: stats.today),
      const SizedBox(height: _sectionGap),
      _MetricGrid(stats: stats),
      const SizedBox(height: _sectionGap),
      _Chart(
        title: context.l10n.missionChartCompletions,
        total: stats.weekCompletions,
        days: stats.week,
        valueOf: (day) => day.completions,
        tone: ChartTone.accent,
        describe: context.l10n.missionChartDayCompletions,
      ),
      const SizedBox(height: _sectionGap),
      _Chart(
        title: context.l10n.missionChartExp,
        total: stats.weekExp,
        days: stats.week,
        valueOf: (day) => day.exp,
        tone: ChartTone.gold,
        describe: context.l10n.missionChartDayExp,
      ),
      if (stats.consistency.isNotEmpty) ...[
        const SizedBox(height: _sectionGap),
        _ConsistencyList(rows: stats.consistency),
      ],
    ],
  );
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.stats});

  final MissionStats stats;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final number = NumberFormat.decimalPattern(locale);
    final cards = [
      MetricCard(
        icon: 'flash',
        iconColor: colors.accent,
        value: number.format(stats.today.expToday),
        label: l10n.missionStatExpToday,
      ),
      MetricCard(
        icon: 'flame',
        iconColor: Palettes.flame,
        value: number.format(stats.bestStreak),
        label: l10n.missionStatBestStreak,
      ),
      MetricCard(
        icon: 'check',
        iconColor: colors.text,
        value: number.format(stats.completedLast7Days),
        label: l10n.missionStatLast7Days,
      ),
      MetricCard(
        icon: 'flash',
        iconColor: colors.gold,
        value: NumberFormat.percentPattern(locale).format(stats.weeklyRate),
        label: l10n.missionStatWeeklyRate,
      ),
    ];
    // With large text half a screen is too narrow: words would break apart.
    if (MediaQuery.textScalerOf(context).scale(1) > _maxTwoColumnScale) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Spacing.gridGap,
        children: cards,
      );
    }
    return TwoColumnGrid(children: cards);
  }
}

class _RingBlock extends StatelessWidget {
  const _RingBlock({required this.today});

  final TodaySummary today;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final count = l10n.missionRingCount(today.doneCount, today.dueCount);
    return Column(
      children: [
        // Its own node, so the line below is read separately.
        Semantics(
          container: true,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface,
              shape: BoxShape.circle,
            ),
            child: ProgressRing(
              value: today.questPct,
              size: _ringSize,
              semanticLabel: count,
              child: Padding(
                padding: _ringTextPadding,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        NumberFormat.percentPattern(locale)
                            .format(today.questPct),
                        style: AppText.levelXl.copyWith(color: colors.text),
                      ),
                      Text(
                        count,
                        style: AppText.micro.copyWith(color: colors.text2),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: Spacing.md),
        Text(
          _line(l10n),
          textAlign: TextAlign.center,
          style: AppText.caption.copyWith(color: colors.onCanvas2),
        ),
      ],
    );
  }

  String _line(AppLocalizations l10n) {
    if (today.dueCount == 0) return l10n.homeAllDone;
    if (today.allDone) return l10n.missionCompleted;
    return l10n.heroMissionProgress(
      today.doneCount,
      today.dueCount,
      today.expLeft,
    );
  }
}

class _Chart extends StatelessWidget {
  const _Chart({
    required this.title,
    required this.total,
    required this.days,
    required this.valueOf,
    required this.tone,
    required this.describe,
  });

  final String Function(int value) describe;

  final String title;
  final int total;
  final List<DayStats> days;
  final int Function(DayStats day) valueOf;
  final ChartTone tone;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: title,
          size: SectionSize.md,
          actionLabel: NumberFormat.decimalPattern(locale).format(total),
          wrapTitle: true,
        ),
        const SizedBox(height: Spacing.sm),
        WeeklyBarChart(
          days: days,
          valueOf: valueOf,
          tone: tone,
          describe: describe,
        ),
      ],
    );
  }
}

class _ConsistencyList extends StatelessWidget {
  const _ConsistencyList({required this.rows});

  final List<HabitConsistency> rows;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SectionHeader(
        title: context.l10n.missionConsistencyTitle,
        size: SectionSize.md,
        wrapTitle: true,
      ),
      for (final row in rows) ...[
        const SizedBox(height: Spacing.md),
        ConsistencyRow(
          key: ValueKey(row.habit.id),
          habit: row.habit,
          ratio: row.ratio,
          done: row.done,
        ),
      ],
    ],
  );
}
