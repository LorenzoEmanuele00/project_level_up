import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:levelup/theme/overlay_colors.dart';
import 'package:levelup/ui/l10n/l10n.dart';
import 'package:levelup/ui/molecules/app_toast.dart';
import 'package:levelup/ui/motion/overlay_motion.dart';

const _lockIcon = 'lock';
const _sideInset = 16.0;
const _bottomInset = 30.0;
const _riseDuration = Duration(milliseconds: 300);

/// "Not enough points": a toast anchored at the bottom of its parent over a
/// dark, blurred scrim. A tap anywhere calls [onClose]. It rises in 300 ms
/// (a 150 ms fade with reduced motion).
class InsufficientToast extends StatelessWidget {
  const InsufficientToast({
    required this.missing,
    required this.onClose,
    super.key,
  });

  /// Reward points still needed.
  final int missing;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Stack(
      fit: StackFit.expand,
      children: [
        Semantics(
          button: true,
          label: l10n.overlayDismiss,
          onTap: onClose,
          child: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: OverlayColors.toastBlur,
                sigmaY: OverlayColors.toastBlur,
              ),
              child: const ColoredBox(color: OverlayColors.toastScrim),
            ),
          ),
        ),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: onClose,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                _sideInset,
                0,
                _sideInset,
                _bottomInset,
              ),
              child: FloatUp(
                duration: _riseDuration,
                child: Semantics(
                  liveRegion: true,
                  child: AppToast(
                    icon: _lockIcon,
                    title: l10n.insufficientPointsTitle,
                    message: l10n.insufficientPointsBody(missing),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
