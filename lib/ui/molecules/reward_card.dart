import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:intl/intl.dart';
import 'package:levelup/domain/game_rules.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:levelup/ui/l10n/l10n.dart';
import 'package:levelup/ui/l10n/reward_labels.dart';
import 'package:levelup/ui/motion/pressable.dart';

const _padding = Spacing.lg;
const _tileSize = 44.0;
const _tileRadius = 12.0;
const _tileInset = 10.0;
const _gemIcon = 'gem';
const _glowSize = 80.0;
const _glowOffset = -20.0;
const _buttonRadius = 12.0;
const _buttonTopGap = 14.0;
const _lockedBorderAlpha = .5;

/// A reward of the shop: rarity, name, note, cost and the unlock button.
///
/// Whether it can be paid is always derived from [rewardPoints] with
/// `canRedeem`: affordable shows the accent "Unlock" button, the other an
/// outline "Needs N points". Both are tappable, so that the shop can explain
/// what is missing.
///
/// A long press (or, for screen readers, the "edit reward" action) calls
/// [onEdit]; without it the card cannot be edited.
class RewardCard extends StatelessWidget {
  const RewardCard({
    required this.reward,
    required this.rewardPoints,
    required this.onTap,
    this.onEdit,
    super.key,
  });

  final Reward reward;
  final int rewardPoints;
  final VoidCallback onTap;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final onEdit = this.onEdit;
    return Semantics(
      customSemanticsActions: onEdit == null
          ? null
          : {
              CustomSemanticsAction(label: context.l10n.rewardFormTitleEdit):
                  onEdit,
            },
      child: GestureDetector(onLongPress: onEdit, child: _body(context)),
    );
  }

  Widget _body(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final tone = colors.rewardTier(reward.tier);
    final affordable = canRedeem(points: rewardPoints, cost: reward.cost);
    final note = reward.note;
    final locale = Localizations.localeOf(context).toString();
    final cost = NumberFormat.decimalPattern(locale).format(reward.cost);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(
          color: affordable
              ? colors.line
              : colors.line.withValues(
                  alpha: colors.line.a * _lockedBorderAlpha,
                ),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.tile),
        child: Stack(
          children: [
            Positioned(
              right: _glowOffset,
              top: _glowOffset,
              child: IgnorePointer(
                child: Container(
                  width: _glowSize,
                  height: _glowSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [tone.tint, tone.tint.withValues(alpha: 0)],
                      stops: const [0, .7],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(_padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: tone.tint,
                          borderRadius: BorderRadius.circular(_tileRadius),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(_tileInset),
                          child: AppIcon(
                            _gemIcon,
                            size: _tileSize - 2 * _tileInset,
                            color: tone.ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: Spacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppText.upper(reward.tier.label(l10n)),
                              style: AppText.micro.copyWith(
                                letterSpacing: .8,
                                color: tone.ink,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              reward.name,
                              style: AppText.emphasis.copyWith(
                                color: colors.text,
                              ),
                            ),
                            if (note != null && note.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                note,
                                style: AppText.caption.copyWith(
                                  color: colors.text2,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: Spacing.md),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            cost,
                            style: AppText.statValue.copyWith(
                              color: colors.gold,
                            ),
                          ),
                          Text(
                            l10n.rewardCardPointsUnit,
                            style: AppText.micro.copyWith(color: colors.text3),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: _buttonTopGap),
                  _UnlockButton(
                    affordable: affordable,
                    label: affordable
                        ? l10n.rewardCardUnlock(reward.cost)
                        : l10n.rewardCardLocked(reward.cost - rewardPoints),
                    onTap: onTap,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UnlockButton extends StatelessWidget {
  const _UnlockButton({
    required this.affordable,
    required this.label,
    required this.onTap,
  });

  final bool affordable;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Pressable(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: affordable ? colors.accent : null,
            borderRadius: BorderRadius.circular(_buttonRadius),
            border: Border.all(color: affordable ? colors.accent : colors.line),
          ),
          child: Center(
            heightFactor: 1,
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: AppText.label.copyWith(
                color: affordable ? colors.onAccent : colors.text3,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
