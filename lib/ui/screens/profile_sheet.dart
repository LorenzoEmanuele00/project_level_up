import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/game_config.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/state/game_providers.dart';
import 'package:levelup/state/medal_providers.dart';
import 'package:levelup/state/theme_settings.dart';
import 'package:levelup/theme/palettes.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/accent_swatch.dart';
import 'package:levelup/ui/atoms/progress_bar.dart';
import 'package:levelup/ui/atoms/progress_ring.dart';
import 'package:levelup/ui/l10n/hero_labels.dart';
import 'package:levelup/ui/l10n/accent_labels.dart';
import 'package:levelup/ui/l10n/l10n.dart';
import 'package:levelup/ui/molecules/medal_progress_row.dart';
import 'package:levelup/ui/molecules/section_header.dart';
import 'package:levelup/ui/molecules/settings_card.dart';
import 'package:levelup/ui/molecules/stat_card.dart';
import 'package:levelup/ui/molecules/two_column_grid.dart';
import 'package:levelup/ui/organisms/sheet_header.dart';
import 'package:levelup/ui/organisms/theme_switch_row.dart';
import 'package:material_ui/material_ui.dart';

const _ringSize = 100.0;
const _cogIcon = 'cog';
const _bodyPadding = EdgeInsets.fromLTRB(
  Spacing.lg,
  Spacing.sm,
  Spacing.lg,
  Spacing.x3,
);
const _sectionGap = Spacing.x2;
const _swatchGap = Spacing.sm;
const _barWidth = 220.0;

/// Full-height Profile: the level ring with EXP, four stats, the accent
/// picker, the dark theme switch and the progress of every medal track.
///
/// The gear in the header shows only with [onOpenSettings].
class ProfileSheet extends ConsumerWidget {
  const ProfileSheet({required this.onClose, this.onOpenSettings, super.key});

  final VoidCallback onClose;
  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final hero = ref.watch(heroProvider);
    return Scaffold(
      backgroundColor: context.colors.canvas,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetHeader(
              title: l10n.profileTitle,
              closeLabel: l10n.sheetClose,
              onClose: onClose,
              actionLabel: l10n.profileOpenSettings,
              onAction: onOpenSettings,
              actionIcon: _cogIcon,
            ),
            Expanded(
              child: switch (hero) {
                AsyncValue(value: final hero?) => _ProfileBody(hero: hero),
                AsyncLoading() => const Center(
                  child: CircularProgressIndicator(),
                ),
                _ => const _Unavailable(),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable();

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: _bodyPadding,
      child: Text(
        context.l10n.profileUnavailable,
        textAlign: TextAlign.center,
        style: AppText.body.copyWith(color: context.colors.onCanvas2),
      ),
    ),
  );
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({required this.hero});

  final GameHero hero;

  @override
  Widget build(BuildContext context) => ListView(
    padding: _bodyPadding,
    children: [
      _LevelBlock(hero: hero),
      const SizedBox(height: _sectionGap),
      const _StatGrid(),
      const SizedBox(height: _sectionGap),
      const _AccentPicker(),
      const SizedBox(height: Spacing.lg),
      const SettingsCard(child: ThemeSwitchRow(divider: false)),
      const SizedBox(height: _sectionGap),
      const _MedalList(),
    ],
  );
}

class _LevelBlock extends StatelessWidget {
  const _LevelBlock({required this.hero});

  final GameHero hero;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final expPerLevel = GameConfig.standard.expPerLevel;
    final progress = (hero.exp / expPerLevel).clamp(0.0, 1.0);
    return Column(
      children: [
        ProgressRing(
          value: progress,
          size: _ringSize,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppText.upper(l10n.statLevel),
                style: AppText.statLabel.copyWith(color: colors.text2),
              ),
              Text(
                '${hero.level}',
                style: AppText.title.copyWith(color: colors.text),
              ),
            ],
          ),
        ),
        const SizedBox(height: Spacing.md),
        Text(
          hero.shownName(l10n),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.title.copyWith(color: colors.onCanvas),
        ),
        const SizedBox(height: Spacing.xs),
        Text(
          l10n.profileExpLine(
            hero.exp,
            expPerLevel,
            expPerLevel - hero.exp,
            hero.level + 1,
          ),
          textAlign: TextAlign.center,
          style: AppText.caption.copyWith(color: colors.onCanvas2),
        ),
        const SizedBox(height: Spacing.md),
        SizedBox(
          width: _barWidth,
          child: ProgressBar.exp(value: progress),
        ),
      ],
    );
  }
}

class _StatGrid extends ConsumerWidget {
  const _StatGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final metrics = ref.watch(medalMetricsProvider).value;
    final habits = ref.watch(activeHabitsProvider).value ?? const [];
    final medals = ref.watch(medalProgressProvider).value ?? const [];
    final earned = medals.fold(
      0,
      (sum, m) => sum + (m.earned == null ? 0 : m.earned!.index + 1),
    );
    final cards = [
      StatCard(
        kind: StatKind.peach,
        icon: 'check',
        value: '${metrics?.totalCompletions ?? 0}',
        label: l10n.profileStatTotal,
      ),
      StatCard(
        kind: StatKind.butter,
        icon: 'flame',
        value: '${metrics?.bestStreak ?? 0}',
        label: l10n.profileStatBestStreak,
      ),
      StatCard(
        kind: StatKind.mint,
        icon: 'list',
        value: '${habits.length}',
        label: l10n.profileStatActiveHabits,
      ),
      StatCard(
        kind: StatKind.sky,
        icon: 'medal',
        value: '$earned',
        label: l10n.profileStatMedals,
      ),
    ];
    return TwoColumnGrid(children: cards);
  }
}

class _AccentPicker extends ConsumerWidget {
  const _AccentPicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final current = ref.watch(themeSettingsProvider).accent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.profileAccentTitle),
        const SizedBox(height: Spacing.md),
        Row(
          children: [
            for (final (index, accent) in AccentKey.values.indexed) ...[
              if (index > 0) const SizedBox(width: _swatchGap),
              Expanded(
                child: AccentSwatch(
                  accent: accent,
                  label: accent.label(l10n),
                  selected: accent == current,
                  onTap: () => unawaited(
                    ref.read(themeSettingsProvider.notifier).setAccent(accent),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _MedalList extends ConsumerWidget {
  const _MedalList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medals = ref.watch(medalProgressProvider).value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: context.l10n.medalsTitle),
        const SizedBox(height: Spacing.md),
        for (final (index, progress) in medals.indexed) ...[
          if (index > 0) const SizedBox(height: Spacing.md),
          MedalProgressRow(progress: progress),
        ],
      ],
    );
  }
}
