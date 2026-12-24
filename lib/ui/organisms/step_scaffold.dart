import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:levelup/ui/atoms/step_segments.dart';
import 'package:levelup/ui/motion/pressable.dart';
import 'package:material_ui/material_ui.dart';

const _backIcon = 'back';
const _iconSize = 22.0;
const _maxTitleScale = 1.6;

/// Frame shared by the steps of the registration: back (when [onBack] is
/// given) and progress segments, eyebrow, title and description over the
/// [child], and the [footer] fixed at the bottom. The content scrolls, so it
/// stays reachable with the keyboard open. A new step is told to screen
/// readers.
class StepScaffold extends StatefulWidget {
  const StepScaffold({
    required this.step,
    required this.stepCount,
    required this.progressLabel,
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.footer,
    required this.backLabel,
    this.onBack,
    this.child,
    super.key,
  });

  final int step;
  final int stepCount;
  final String progressLabel;
  final String eyebrow;
  final String title;
  final String body;
  final Widget footer;
  final String backLabel;
  final VoidCallback? onBack;
  final Widget? child;

  @override
  State<StepScaffold> createState() => _StepScaffoldState();
}

class _StepScaffoldState extends State<StepScaffold> {
  String get _announcement => '${widget.progressLabel}. ${widget.title}';

  @override
  void didUpdateWidget(StepScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.step == widget.step) return;
    // Where one-off announcements are not supported (Android) the live region
    // of [_progress] speaks instead.
    if (!MediaQuery.supportsAnnounceOf(context)) return;
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        _announcement,
        Directionality.of(context),
      ),
    );
  }

  Widget _progress(BuildContext context) {
    final segments = StepSegments(
      step: widget.step,
      count: widget.stepCount,
      semanticLabel: widget.progressLabel,
    );
    if (MediaQuery.supportsAnnounceOf(context)) return segments;
    return Semantics(
      container: true,
      liveRegion: true,
      label: _announcement,
      excludeSemantics: true,
      child: segments,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final child = widget.child;
    final onBack = widget.onBack;
    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Spacing.lg,
                vertical: Spacing.sm,
              ),
              child: Row(
                children: [
                  if (onBack != null) ...[
                    _BackButton(label: widget.backLabel, onTap: onBack),
                    const SizedBox(width: Spacing.sm),
                  ],
                  Expanded(
                    // Keeps the row as tall as with the back button.
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppSizes.minTapTarget,
                      ),
                      child: Center(heightFactor: 1, child: _progress(context)),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                // A new step starts from the top.
                key: ValueKey(widget.step),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.all(Spacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      AppText.upper(widget.eyebrow),
                      style: AppText.overline.copyWith(color: colors.accent),
                    ),
                    const SizedBox(height: Spacing.md),
                    MediaQuery.withClampedTextScaling(
                      // Bigger than this, long words break in two.
                      maxScaleFactor: _maxTitleScale,
                      child: Semantics(
                        header: true,
                        child: Text(
                          widget.title,
                          style: AppText.title.copyWith(color: colors.text),
                        ),
                      ),
                    ),
                    const SizedBox(height: Spacing.sm),
                    Text(
                      widget.body,
                      style: AppText.body.copyWith(color: colors.text2),
                    ),
                    if (child != null) ...[
                      const SizedBox(height: Spacing.x2),
                      child,
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Spacing.xl,
                Spacing.sm,
                Spacing.xl,
                Spacing.lg,
              ),
              child: widget.footer,
            ),
          ],
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    scale: PressScale.small,
    semanticLabel: label,
    child: SizedBox.square(
      dimension: AppSizes.minTapTarget,
      child: Center(
        child: AppIcon(_backIcon, size: _iconSize, color: context.colors.text),
      ),
    ),
  );
}
