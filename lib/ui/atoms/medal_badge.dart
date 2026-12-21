import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/theme/palettes.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:levelup/ui/l10n/medal_labels.dart';

const _defaultSize = 54.0;
const _nextSize = 46.0;
const _ringWidth = 2.0;
const _lockedOpacity = .6;
const _nextIconOpacity = .55;
const _iconFraction = .46;
const _dashLength = 5.0;
const _dashGap = 4.0;

/// A round medal: the track [iconKey] on the gradient of its [tier].
///
/// - [MedalBadgeState.earned]: tier gradient, inset ring and soft shadow.
/// - [MedalBadgeState.locked]: flat elev disc, faded; [tier] is not used.
/// - [MedalBadgeState.next]: smaller, with a dashed ring in the tier colour.
///
/// The badge is decoration: it announces nothing, the row or strip around it
/// describes the medal.
class MedalBadge extends StatelessWidget {
  const MedalBadge({
    required this.iconKey,
    required this.tier,
    required this.state,
    this.size,
    super.key,
  });

  final String iconKey;

  /// The tier drawn; null for a locked badge.
  final MedalTier? tier;
  final MedalBadgeState state;

  /// Diameter; defaults to 54, or 46 for the next milestone.
  final double? size;

  double get _size =>
      size ?? (state == MedalBadgeState.next ? _nextSize : _defaultSize);

  @override
  Widget build(BuildContext context) {
    final diameter = _size;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: diameter,
        child: switch (state) {
          MedalBadgeState.earned => _earned(context, diameter),
          MedalBadgeState.locked => _locked(context, diameter),
          MedalBadgeState.next => _next(context, diameter),
        },
      ),
    );
  }

  Widget _earned(BuildContext context, double diameter) {
    final tone = Palettes.medal(tier ?? MedalTier.bronze);
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: tone.gradient,
        boxShadow: [
          BoxShadow(color: tone.ring, spreadRadius: -_ringWidth / 2),
          ...Shadows.medal(context.colors.text.withValues(alpha: .4)),
        ],
      ),
      foregroundDecoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: tone.ring, width: _ringWidth),
      ),
      alignment: Alignment.center,
      child: AppIcon(
        iconKey,
        size: diameter * _iconFraction,
        color: context.colors.onAccent,
      ),
    );
  }

  Widget _locked(BuildContext context, double diameter) {
    final colors = context.colors;
    return Opacity(
      opacity: _lockedOpacity,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.elev,
          border: Border.all(color: colors.line, width: _ringWidth),
        ),
        alignment: Alignment.center,
        child: AppIcon(
          iconKey,
          size: diameter * _iconFraction,
          color: colors.text3,
        ),
      ),
    );
  }

  Widget _next(BuildContext context, double diameter) {
    final colors = context.colors;
    final ring = Palettes.medal(tier ?? MedalTier.bronze).ring;
    return Container(
      decoration: BoxDecoration(shape: BoxShape.circle, color: colors.elev),
      foregroundDecoration: _DashedRing(ring),
      alignment: Alignment.center,
      child: Opacity(
        opacity: _nextIconOpacity,
        child: AppIcon(
          iconKey,
          size: diameter * _iconFraction,
          color: colors.text3,
        ),
      ),
    );
  }
}

/// A circular border drawn as dashes, which `BoxDecoration` cannot do.
class _DashedRing extends Decoration {
  const _DashedRing(this.color);

  final Color color;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _DashedRingPainter(color);

  @override
  bool operator ==(Object other) =>
      other is _DashedRing && other.color == color;

  @override
  int get hashCode => color.hashCode;
}

class _DashedRingPainter extends BoxPainter {
  _DashedRingPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size;
    if (size == null) return;
    final radius = size.shortestSide / 2 - _ringWidth / 2;
    final center = offset + size.center(Offset.zero);
    final circumference = 2 * math.pi * radius;
    final dashCount = math.max(
      1,
      (circumference / (_dashLength + _dashGap)).round(),
    );
    final sweep =
        2 * math.pi / dashCount * (_dashLength / (_dashLength + _dashGap));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _ringWidth
      ..strokeCap = StrokeCap.butt;
    for (var i = 0; i < dashCount; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        2 * math.pi * i / dashCount,
        sweep,
        false,
        paint,
      );
    }
  }
}
