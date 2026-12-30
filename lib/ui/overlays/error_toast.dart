import 'dart:async';

import 'package:levelup/state/error_notice.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/l10n/error_notice_labels.dart';
import 'package:levelup/ui/l10n/l10n.dart';
import 'package:levelup/ui/molecules/app_toast.dart';
import 'package:levelup/ui/motion/overlay_motion.dart';
import 'package:material_ui/material_ui.dart';

const _visibleFor = Duration(seconds: 4);
const _riseDuration = Duration(milliseconds: 300);
const _closeIcon = 'close';

/// A failed save, told at the bottom of the screen without blocking it. It
/// calls [onClose] on a tap or after a few seconds.
class ErrorToast extends StatefulWidget {
  const ErrorToast({required this.notice, required this.onClose, super.key});

  final ErrorNotice notice;
  final VoidCallback onClose;

  @override
  State<ErrorToast> createState() => _ErrorToastState();
}

class _ErrorToastState extends State<ErrorToast> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(_visibleFor, () => widget.onClose());
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Spacing.lg),
          child: FloatUp(
            duration: _riseDuration,
            child: GestureDetector(
              onTap: widget.onClose,
              child: Semantics(
                liveRegion: true,
                // Outside the pages: it needs its own text style.
                child: Material(
                  type: MaterialType.transparency,
                  child: AppToast(
                    icon: _closeIcon,
                    title: l10n.errorToastTitle,
                    message: widget.notice.message(l10n),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
