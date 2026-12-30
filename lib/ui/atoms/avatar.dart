import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:levelup/domain/enums.dart' show AvatarMode;
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:levelup/ui/atoms/progress_ring.dart';
import 'package:levelup/ui/motion/pressable.dart';

const _ringWidth = 3.0;
const _discBorderWidth = 3.0;
const _iconRatio = .56;
const _gradientAngle = 155 * math.pi / 180;
const _fallbackInitial = 'E';

/// The two sizes of the avatar.
enum AvatarSize {
  /// 46 px, with room for the EXP ring around a 40 px disc.
  small(box: 46, disc: 40, initial: AppText.label),

  /// The 106 px preview of the registration: the disc alone.
  large(box: 106, disc: 106, initial: AppText.levelXl);

  const AvatarSize({
    required this.box,
    required this.disc,
    required this.initial,
  });

  final double box;
  final double disc;
  final TextStyle initial;
}

/// Round profile picture: gradient disc with the initial or an icon. The
/// small one can have an EXP ring around it and can be tapped; the large one
/// is a plain picture.
class Avatar extends StatelessWidget {
  const Avatar({
    required this.name,
    this.mode = AvatarMode.initial,
    this.icon,
    this.expProgress,
    this.onTap,
    this.semanticLabel,
    this.size = AvatarSize.small,
    super.key,
  }) : assert(
         size == AvatarSize.small || (expProgress == null && onTap == null),
         'the large avatar has no ring and no tap',
       ),
       assert(
         onTap == null || semanticLabel != null,
         'a tappable avatar needs a name for screen readers',
       );

  final AvatarSize size;

  final String name;
  final AvatarMode mode;

  /// Icon key for [AvatarMode.icon]; without it the initial is shown.
  final String? icon;

  /// Progress (0 to 1) of the ring around the disc. No ring when null.
  final double? expProgress;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final disc = _Disc(side: size.disc, content: _content(colors.onAccent));
    if (size == AvatarSize.large) return disc;
    final progress = expProgress;
    return Pressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: progress == null
          ? SizedBox.square(
              dimension: size.box,
              child: Center(child: disc),
            )
          : ProgressRing(
              value: progress,
              size: size.box,
              strokeWidth: _ringWidth,
              color: colors.accent,
              trackColor: colors.elev,
              child: disc,
            ),
    );
  }

  Widget _content(Color color) {
    final iconKey = icon;
    if (mode == AvatarMode.icon && iconKey != null) {
      return AppIcon(iconKey, size: size.disc * _iconRatio, color: color);
    }
    return Text(
      _initial(name),
      style: size.initial.copyWith(color: color),
      // The large initial already fills the disc.
      textScaler: size == AvatarSize.large ? TextScaler.noScaling : null,
    );
  }
}

String _initial(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return _fallbackInitial;
  return trimmed.characters.first.toUpperCase();
}

class _Disc extends StatelessWidget {
  const _Disc({required this.side, required this.content});

  final double side;
  final Widget content;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox.square(
      dimension: side,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment(
              -math.sin(_gradientAngle),
              math.cos(_gradientAngle),
            ),
            end: Alignment(math.sin(_gradientAngle), -math.cos(_gradientAngle)),
            colors: [colors.accent, colors.accentDeep],
          ),
          border: Border.all(color: colors.surface, width: _discBorderWidth),
        ),
        child: Center(child: content),
      ),
    );
  }
}
