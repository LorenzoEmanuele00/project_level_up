import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:levelup/theme/color_math.dart';
import 'package:levelup/theme/overlay_colors.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:levelup/ui/l10n/l10n.dart';
import 'package:levelup/ui/motion/overlay_motion.dart';
import 'package:levelup/ui/motion/pressable.dart';
import 'package:levelup/ui/overlays/confetti.dart';
import 'package:levelup/ui/overlays/overlay_backdrop.dart';

const _medalSize = 130.0;
const _medalRing = 6.0;
const _gemIcon = 'gem';
const _gemSize = 22.0;
const _ctaWidth = 220.0;
const _ctaHeight = 50.0;
const _balanceMaxWidth = 260.0;
const _badgeDelay = Duration(milliseconds: 150);
const _glowCenterY = -.2;
const _glowRadius = 1.4;
const _confettiDarkerShade = -.15;

/// The celebration of a level up: confetti, the new level, the reward points
/// it paid and the way to spend them.
///
/// With several levels gained at once it shows the final [level] and the
/// total [rpGained]. Always dark. A tap anywhere, or "Continua più tardi",
/// calls [onClose]; the main button calls [onOpenRewards]. It gives a heavy
/// haptic tap when it appears and, with reduced motion, no confetti.
class LevelUpOverlay extends StatefulWidget {
  const LevelUpOverlay({
    required this.level,
    required this.rpGained,
    required this.rewardPoints,
    required this.onClose,
    required this.onOpenRewards,
    super.key,
  });

  /// Level the hero has reached.
  final int level;

  /// Reward points earned by this completion.
  final int rpGained;

  /// Reward points the hero has now.
  final int rewardPoints;
  final VoidCallback onClose;
  final VoidCallback onOpenRewards;

  @override
  State<LevelUpOverlay> createState() => _LevelUpOverlayState();
}

class _LevelUpOverlayState extends State<LevelUpOverlay> {
  @override
  void initState() {
    super.initState();
    unawaited(HapticFeedback.heavyImpact());
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Stack(
      fit: StackFit.expand,
      children: [
        OverlayBackdrop(
          decoration: BoxDecoration(
            color: OverlayColors.levelBase,
            gradient: RadialGradient(
              center: const Alignment(0, _glowCenterY),
              radius: _glowRadius,
              colors: [colors.obGlow, OverlayColors.levelScrim],
            ),
          ),
          onClose: widget.onClose,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FloatUp(
                child: Text(
                  AppText.upper(l10n.overlayLevelUpOverline),
                  style: AppText.caption.copyWith(
                    fontSize: 13,
                    letterSpacing: 2.34,
                    color: OverlayColors.gold,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              PopIn(
                kind: PopKind.pop2,
                child: _Medal(level: widget.level, accent: colors.accent),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.overlayLevelUpTitle,
                textAlign: TextAlign.center,
                style: AppText.section.copyWith(
                  fontSize: 24,
                  color: OverlayColors.text,
                ),
              ),
              const SizedBox(height: 16),
              FloatUp(
                delay: _badgeDelay,
                child: _PointsBadge(points: widget.rpGained),
              ),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _balanceMaxWidth),
                child: Text(
                  l10n.overlayLevelUpBalance(widget.rewardPoints),
                  textAlign: TextAlign.center,
                  style: AppText.body.copyWith(
                    fontSize: 13,
                    color: OverlayColors.muted,
                  ),
                ),
              ),
              const SizedBox(height: 26),
              _PrimaryButton(
                label: l10n.overlayGoToRewards,
                onTap: widget.onOpenRewards,
              ),
              const SizedBox(height: Spacing.xs),
              _LaterButton(label: l10n.overlayLater, onTap: widget.onClose),
            ],
          ),
        ),
        if (!Motion.reduced(context))
          Positioned.fill(
            child: Confetti(
              colors: [
                colors.accent,
                OverlayColors.gold,
                OverlayColors.confettiTeal,
                OverlayColors.confettiGreen,
                OverlayColors.confettiBlue,
                shade(colors.accent, _confettiDarkerShade),
              ],
            ),
          ),
      ],
    );
  }
}

class _Medal extends StatelessWidget {
  const _Medal({required this.level, required this.accent});

  final int level;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(shape: BoxShape.circle, color: accent),
      child: Padding(
        padding: const EdgeInsets.all(_medalRing),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: OverlayColors.medalCore,
          ),
          child: SizedBox.square(
            dimension: _medalSize - 2 * _medalRing,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  AppText.upper(l10n.overlayLevelLabel),
                  style: AppText.micro.copyWith(
                    letterSpacing: 1.6,
                    color: OverlayColors.muted,
                  ),
                ),
                Text(
                  '$level',
                  style: AppText.display.copyWith(
                    letterSpacing: 0,
                    color: context.colors.onAccent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PointsBadge extends StatelessWidget {
  const _PointsBadge({required this.points});

  final int points;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: OverlayColors.goldSoft,
      borderRadius: BorderRadius.circular(AppRadius.cta),
      border: Border.all(color: OverlayColors.goldLine),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: Spacing.md),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppIcon(_gemIcon, size: _gemSize, color: OverlayColors.gold),
          const SizedBox(width: 9),
          Flexible(
            child: Text(
              context.l10n.overlayLevelUpPoints(points),
              textAlign: TextAlign.center,
              style: AppText.statValue.copyWith(color: OverlayColors.gold),
            ),
          ),
        ],
      ),
    ),
  );
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: _ctaWidth,
        minHeight: _ctaHeight,
      ),
      child: Pressable(
        onTap: onTap,
        child: SizedBox(
          width: double.infinity,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.accent,
              borderRadius: BorderRadius.circular(15),
              boxShadow: Shadows.ctaGlow(colors.accent),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Spacing.md,
                vertical: Spacing.md,
              ),
              child: Center(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AppText.emphasis.copyWith(color: colors.onAccent),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LaterButton extends StatelessWidget {
  const _LaterButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: SizedBox(
      height: AppSizes.minTapTarget,
      child: Center(
        child: Text(
          label,
          style: AppText.label.copyWith(
            fontSize: 13,
            color: OverlayColors.subtle,
          ),
        ),
      ),
    ),
  );
}
