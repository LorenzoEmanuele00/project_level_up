import 'package:flutter/widgets.dart';
import 'package:levelup/domain/medals.dart';
import 'package:levelup/theme/palettes.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/medal_badge.dart';
import 'package:levelup/ui/l10n/l10n.dart';
import 'package:levelup/ui/l10n/medal_labels.dart';
import 'package:levelup/ui/motion/pressable.dart';

const _padding = 18.0;
const _headerGap = 15.0;
const _columnGap = 8.0;
const _badgeSize = 52.0;
const _labelGap = 7.0;

/// One medal per track, showing the highest tier earned ("—" and a locked
/// medal when there is none), under a "Medals" heading. The "see all" link
/// shows only with [onSeeAll].
class MedalStrip extends StatelessWidget {
  const MedalStrip({required this.progress, this.onSeeAll, super.key});

  final List<MedalProgress> progress;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.line),
        borderRadius: BorderRadius.circular(AppRadius.sheet),
      ),
      child: Padding(
        padding: const EdgeInsets.all(_padding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _header(context),
            const SizedBox(height: _headerGap),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < progress.length; i++) ...[
                  if (i > 0) const SizedBox(width: _columnGap),
                  Expanded(child: _MedalColumn(progress: progress[i])),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              l10n.medalsTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.sheetTitle.copyWith(color: colors.text),
            ),
          ),
        ),
        if (onSeeAll != null)
          Pressable(
            onTap: onSeeAll,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: AppSizes.minTapTarget,
                minHeight: AppSizes.minTapTarget,
              ),
              child: Center(
                widthFactor: 1,
                child: Text(
                  l10n.medalsSeeAll,
                  maxLines: 1,
                  style: AppText.caption.copyWith(color: colors.accent),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _MedalColumn extends StatelessWidget {
  const _MedalColumn({required this.progress});

  final MedalProgress progress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final earned = progress.earned;
    final track = progress.track.label(l10n);
    final tierLabel = earned?.label(l10n);
    return Semantics(
      container: true,
      label: '$track, ${tierLabel ?? l10n.medalStateLocked}',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MedalBadge(
            iconKey: progress.track.iconKey,
            tier: earned,
            state: earned == null
                ? MedalBadgeState.locked
                : MedalBadgeState.earned,
            size: _badgeSize,
          ),
          const SizedBox(height: _labelGap),
          Text(
            tierLabel ?? l10n.medalNone,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.statLabel.copyWith(
              fontWeight: FontWeight.w700,
              color: earned == null
                  ? colors.text3
                  : Palettes.medal(earned).ring,
            ),
          ),
        ],
      ),
    );
  }
}
