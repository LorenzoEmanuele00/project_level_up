import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:levelup/theme/overlay_colors.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:levelup/ui/l10n/l10n.dart';
import 'package:levelup/ui/motion/overlay_motion.dart';
import 'package:levelup/ui/motion/pressable.dart';
import 'package:levelup/ui/overlays/overlay_backdrop.dart';

const _giftIcon = 'gift';
const _tileSize = 100.0;
const _tileRadius = 28.0;
const _tileInset = 24.0;
const _bodyMaxWidth = 240.0;
const _ctaMaxWidth = 200.0;
const _ctaHeight = 48.0;
const _ctaRadius = 14.0;
const _wiggleDuration = Duration(seconds: 1);
const _wiggleDegrees = 8.0;

/// The celebration of a redeemed reward: a wiggling gift, the reward's [name]
/// and a "Fantastico" button, on a dark scrim in both themes.
///
/// A tap anywhere, or the button, calls [onClose]. It gives a haptic tap when
/// it appears; with reduced motion the gift stays still.
class RewardUnlockedOverlay extends StatefulWidget {
  const RewardUnlockedOverlay({
    required this.name,
    required this.onClose,
    super.key,
  });

  final String name;
  final VoidCallback onClose;

  @override
  State<RewardUnlockedOverlay> createState() => _RewardUnlockedOverlayState();
}

class _RewardUnlockedOverlayState extends State<RewardUnlockedOverlay> {
  @override
  void initState() {
    super.initState();
    unawaited(HapticFeedback.mediumImpact());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return OverlayBackdrop(
      decoration: const BoxDecoration(color: OverlayColors.rewardScrim),
      onClose: widget.onClose,
      child: PopIn(
        kind: PopKind.popIn,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _WigglingGift(),
            const SizedBox(height: 22),
            Text(
              AppText.upper(l10n.rewardUnlockedOverline),
              style: AppText.caption.copyWith(
                fontSize: 13,
                letterSpacing: 1.56,
                color: OverlayColors.gold,
              ),
            ),
            const SizedBox(height: Spacing.sm),
            Text(
              widget.name,
              textAlign: TextAlign.center,
              style: AppText.section.copyWith(
                fontSize: 26,
                color: OverlayColors.text,
              ),
            ),
            const SizedBox(height: 10),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _bodyMaxWidth),
              child: Text(
                l10n.rewardUnlockedBody,
                textAlign: TextAlign.center,
                style: AppText.body.copyWith(
                  fontSize: 14,
                  color: OverlayColors.muted,
                ),
              ),
            ),
            const SizedBox(height: 26),
            _GoldButton(label: l10n.rewardUnlockedCta, onTap: widget.onClose),
          ],
        ),
      ),
    );
  }
}

class _WigglingGift extends StatefulWidget {
  const _WigglingGift();

  @override
  State<_WigglingGift> createState() => _WigglingGiftState();
}

class _WigglingGiftState extends State<_WigglingGift>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _wiggleDuration,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      unawaited(_controller.repeat());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const tile = DecoratedBox(
      decoration: BoxDecoration(
        color: OverlayColors.goldTile,
        borderRadius: BorderRadius.all(Radius.circular(_tileRadius)),
      ),
      child: SizedBox.square(
        dimension: _tileSize,
        child: Padding(
          padding: EdgeInsets.all(_tileInset),
          child: AppIcon(
            _giftIcon,
            size: _tileSize - 2 * _tileInset,
            color: OverlayColors.gold,
          ),
        ),
      ),
    );
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        child: tile,
        builder: (context, child) {
          // Two quick swings in the first third of each second, then rest.
          final t = _controller.value;
          final swing = t < .4 ? math.sin(t / .4 * 4 * math.pi) : 0.0;
          return Transform.rotate(
            angle: swing * _wiggleDegrees * math.pi / 180,
            child: child,
          );
        },
      ),
    );
  }
}

class _GoldButton extends StatelessWidget {
  const _GoldButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(
      maxWidth: _ctaMaxWidth,
      minHeight: _ctaHeight,
    ),
    child: Pressable(
      onTap: onTap,
      child: SizedBox(
        width: double.infinity,
        height: _ctaHeight,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: OverlayColors.gold,
            borderRadius: BorderRadius.circular(_ctaRadius),
          ),
          child: Center(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: AppText.emphasis.copyWith(color: OverlayColors.onGold),
            ),
          ),
        ),
      ),
    ),
  );
}
