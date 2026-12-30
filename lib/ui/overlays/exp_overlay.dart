import 'dart:async';

import 'package:flutter/services.dart';
import 'package:levelup/theme/overlay_colors.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:levelup/ui/l10n/l10n.dart';
import 'package:levelup/ui/motion/overlay_motion.dart';
import 'package:levelup/ui/motion/pressable.dart';
import 'package:levelup/ui/overlays/overlay_backdrop.dart';
import 'package:material_ui/material_ui.dart';

const _ringSize = 96.0;
const _checkSize = 46.0;
const _checkIcon = 'check';
const _barWidth = 220.0;
const _barHeight = 9.0;
const _buttonMaxWidth = 200.0;
const _buttonHeight = 48.0;
const _floatDelay = Duration(milliseconds: 100);

/// What follows a completion that did not level up: the EXP earned, the habit
/// and where the hero stands in the current level.
///
/// Always dark. A tap anywhere, or the "Continua" button, calls [onClose].
/// It gives a light haptic tap when it appears.
class ExpOverlay extends StatefulWidget {
  const ExpOverlay({
    required this.exp,
    required this.habitName,
    required this.level,
    required this.levelExp,
    required this.expPerLevel,
    required this.onClose,
    super.key,
  });

  /// EXP earned by this completion.
  final int exp;
  final String habitName;

  /// Hero level and EXP inside it, after the completion.
  final int level;
  final int levelExp;
  final int expPerLevel;
  final VoidCallback onClose;

  @override
  State<ExpOverlay> createState() => _ExpOverlayState();
}

class _ExpOverlayState extends State<ExpOverlay> {
  @override
  void initState() {
    super.initState();
    unawaited(HapticFeedback.lightImpact());
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return OverlayBackdrop(
      decoration: const BoxDecoration(color: OverlayColors.scrim),
      onClose: widget.onClose,
      child: PopIn(
        kind: PopKind.popIn,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _CheckRing(color: colors.accent, background: colors.accentSoft),
            const SizedBox(height: 22),
            Text(
              AppText.upper(l10n.overlayExpTitle),
              textAlign: TextAlign.center,
              style: AppText.caption.copyWith(
                fontSize: 13,
                letterSpacing: 1.3,
                color: OverlayColors.muted,
              ),
            ),
            const SizedBox(height: 6),
            FloatUp(
              delay: _floatDelay,
              child: Text(
                l10n.habitExpGain(widget.exp),
                style: AppText.display.copyWith(
                  fontSize: 44,
                  letterSpacing: 0,
                  color: colors.accent,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.habitName,
              textAlign: TextAlign.center,
              style: AppText.label.copyWith(color: OverlayColors.text),
            ),
            const SizedBox(height: 22),
            _LevelBar(
              share: widget.levelExp / widget.expPerLevel,
              from: colors.accent,
              to: colors.accent2,
            ),
            const SizedBox(height: 10),
            Text(
              l10n.overlayExpProgress(
                widget.level,
                widget.levelExp,
                widget.expPerLevel,
              ),
              style: AppText.caption.copyWith(color: OverlayColors.muted),
            ),
            const SizedBox(height: 26),
            _ContinueButton(label: l10n.overlayContinue, onTap: widget.onClose),
          ],
        ),
      ),
    );
  }
}

class _CheckRing extends StatelessWidget {
  const _CheckRing({required this.color, required this.background});

  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(shape: BoxShape.circle, color: background),
    child: SizedBox.square(
      dimension: _ringSize,
      child: Center(
        child: AppIcon(_checkIcon, size: _checkSize, color: color),
      ),
    ),
  );
}

class _LevelBar extends StatelessWidget {
  const _LevelBar({required this.share, required this.from, required this.to});

  final double share;
  final Color from;
  final Color to;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.bar);
    return SizedBox(
      width: _barWidth,
      height: _barHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: OverlayColors.track,
          borderRadius: radius,
        ),
        child: Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: share.clamp(0.0, 1.0),
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                gradient: LinearGradient(colors: [from, to]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ContinueButton extends StatelessWidget {
  const _ContinueButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: _buttonMaxWidth,
        minHeight: _buttonHeight,
      ),
      child: Pressable(
        onTap: onTap,
        child: SizedBox(
          width: double.infinity,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.accent,
              borderRadius: BorderRadius.circular(AppRadius.field),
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
