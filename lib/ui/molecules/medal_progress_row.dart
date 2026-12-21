import 'package:flutter/widgets.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/medals.dart';
import 'package:levelup/theme/palettes.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/medal_badge.dart';
import 'package:levelup/ui/atoms/progress_bar.dart';
import 'package:levelup/ui/l10n/l10n.dart';
import 'package:levelup/ui/l10n/medal_labels.dart';

const _badgeColumnWidth = 60.0;
const _nextColumnWidth = 52.0;
const _gap = 14.0;
const _labelGap = 6.0;
const _barGap = 9.0;
const _noteGap = 7.0;

/// One medal track: the medal earned (or a locked one), the value, a bar
/// towards the next tier and the next medal on the right. At the top tier
/// there is no next medal and the bar is full gold.
class MedalProgressRow extends StatelessWidget {
  const MedalProgressRow({required this.progress, super.key});

  final MedalProgress progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final track = progress.track;
    final value = track.valueLabel(l10n, progress.value);
    final note = progress.isMaxed
        ? l10n.medalMaxReached
        : track.remainingLabel(l10n, progress.remaining);
    return Semantics(
      container: true,
      label:
          '${track.label(l10n)}, '
          '${progress.earned?.label(l10n) ?? l10n.medalStateLocked}, '
          '$value, $note',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border.all(color: colors.line),
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.lg,
            vertical: Spacing.lg - 1,
          ),
          child: Row(
            children: [
              SizedBox(width: _badgeColumnWidth, child: _earnedColumn(context)),
              const SizedBox(width: _gap),
              Expanded(child: _centre(context, value, note)),
              if (progress.next != null) ...[
                const SizedBox(width: _gap),
                SizedBox(width: _nextColumnWidth, child: _nextColumn(context)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _earnedColumn(BuildContext context) {
    final earned = progress.earned;
    final colors = context.colors;
    return _BadgeColumn(
      badge: MedalBadge(
        iconKey: progress.track.iconKey,
        tier: earned,
        state: earned == null ? MedalBadgeState.locked : MedalBadgeState.earned,
      ),
      label: earned?.label(context.l10n) ?? context.l10n.medalNone,
      color: earned == null ? colors.text3 : Palettes.medal(earned).ring,
    );
  }

  Widget _nextColumn(BuildContext context) {
    final next = progress.next!;
    return _BadgeColumn(
      badge: MedalBadge(
        iconKey: progress.track.iconKey,
        tier: next,
        state: MedalBadgeState.next,
      ),
      label: next.label(context.l10n),
      color: context.colors.text3,
    );
  }

  Widget _centre(BuildContext context, String value, String note) {
    final colors = context.colors;
    final next = progress.next;
    final goldRing = Palettes.medal(MedalTier.gold).ring;
    final nextTone = next == null ? null : Palettes.medal(next);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(
                progress.track.label(context.l10n),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.label.copyWith(color: colors.text),
              ),
            ),
            const SizedBox(width: Spacing.sm),
            Text(
              value,
              maxLines: 1,
              style: AppText.tag.copyWith(color: colors.text2),
            ),
          ],
        ),
        const SizedBox(height: _barGap),
        ProgressBar.tinted(
          value: progress.fraction,
          fillColors: nextTone == null
              ? [goldRing]
              : [nextTone.c1, nextTone.ring],
        ),
        const SizedBox(height: _noteGap),
        Text(note, style: AppText.micro.copyWith(color: colors.text3)),
      ],
    );
  }
}

class _BadgeColumn extends StatelessWidget {
  const _BadgeColumn({
    required this.badge,
    required this.label,
    required this.color,
  });

  final Widget badge;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      badge,
      const SizedBox(height: _labelGap),
      Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppText.statLabel.copyWith(
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    ],
  );
}
