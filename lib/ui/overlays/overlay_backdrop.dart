import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:levelup/theme/overlay_colors.dart';
import 'package:levelup/ui/l10n/l10n.dart';

const _contentPadding = 34.0;

/// Full-area dark backdrop shared by the feedback overlays: a blurred
/// [decoration], and [child] centred over it.
///
/// A tap anywhere that is not a button inside [child] calls [onClose]. The
/// backdrop is announced as one close button, separate from the content, so
/// a screen reader finds "Chiudi" and then the texts and buttons.
class OverlayBackdrop extends StatelessWidget {
  const OverlayBackdrop({
    required this.decoration,
    required this.onClose,
    required this.child,
    super.key,
  });

  final BoxDecoration decoration;
  final VoidCallback onClose;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Semantics(
            button: true,
            label: context.l10n.overlayDismiss,
            onTap: onClose,
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: OverlayColors.blur,
                  sigmaY: OverlayColors.blur,
                ),
                child: DecoratedBox(decoration: decoration),
              ),
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: onClose,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(_contentPadding),
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
