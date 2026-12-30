import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:levelup/theme/tokens.dart';

/// The two pop entrances of the overlays.
enum PopKind {
  /// `popIn`: scale .86 to 1.03 (at 60%) to 1, fading in; 450 ms.
  popIn(duration: Motion.popShort, from: .86, peak: 1.03, peakAt: .6),

  /// `pop2`: scale 0 to 1.22 (at 70%) to 1 with a turn of -20 to 6 to 0
  /// degrees; 600 ms.
  pop2(
    duration: Motion.popLong,
    from: 0,
    peak: 1.22,
    peakAt: .7,
    turnFrom: -20,
    turnPeak: 6,
  );

  const PopKind({
    required this.duration,
    required this.from,
    required this.peak,
    required this.peakAt,
    this.turnFrom = 0,
    this.turnPeak = 0,
  });

  final Duration duration;
  final double from;
  final double peak;
  final double peakAt;
  final double turnFrom;
  final double turnPeak;
}

/// Plays a [PopKind] entrance once when first built. With reduced motion only
/// a 150 ms fade remains (no scale, no turn).
class PopIn extends StatefulWidget {
  const PopIn({required this.kind, required this.child, super.key});

  final PopKind kind;
  final Widget child;

  @override
  State<PopIn> createState() => _PopInState();
}

class _PopInState extends State<PopIn> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.duration = Motion.duration(context, widget.kind.duration);
    if (_started) return;
    _started = true;
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Eased up to the peak, then eased down to rest.
  double _blend(double t, double from, double peak, double rest) {
    final peakAt = widget.kind.peakAt;
    if (t < peakAt) {
      return from + (peak - from) * Curves.easeOut.transform(t / peakAt);
    }
    final settle = Curves.easeInOut.transform((t - peakAt) / (1 - peakAt));
    return peak + (rest - peak) * settle;
  }

  @override
  Widget build(BuildContext context) {
    final reduced = Motion.reduced(context);
    final kind = widget.kind;
    final animated = AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final t = _controller.value;
        if (reduced) return child!;
        final scale = _blend(t, kind.from, kind.peak, 1);
        final turn = _blend(t, kind.turnFrom, kind.turnPeak, 0);
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..rotateZ(turn * math.pi / 180)
            ..scaleByDouble(scale, scale, 1, 1),
          child: child,
        );
      },
    );
    // A transition, not an Opacity: no layer is saved on each frame.
    return FadeTransition(
      opacity: reduced
          ? _controller
          : _controller.drive(CurveTween(curve: Interval(0, kind.peakAt))),
      child: animated,
    );
  }
}

/// `floatUp`: fades in while rising 14 px, 500 ms, after [delay]. With
/// reduced motion it is a 150 ms fade with no delay and no offset.
class FloatUp extends StatefulWidget {
  const FloatUp({
    required this.child,
    this.delay = Duration.zero,
    this.duration = _defaultDuration,
    super.key,
  });

  static const _defaultDuration = Duration(milliseconds: 500);

  final Widget child;
  final Duration delay;

  /// How long the rise takes (without [delay]).
  final Duration duration;

  @override
  State<FloatUp> createState() => _FloatUpState();
}

class _FloatUpState extends State<FloatUp> with SingleTickerProviderStateMixin {
  static const _offset = 14.0;

  late final AnimationController _controller = AnimationController(vsync: this);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final duration = Motion.reduced(context)
        ? Motion.reducedFade
        : widget.delay + widget.duration;
    if (_started && duration == _controller.duration) return;
    _started = true;
    _controller.duration = duration;
    // Also restarts a running animation with the new duration.
    if (!_controller.isCompleted) _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = Motion.reduced(context);
    final delayShare = reduced
        ? 0.0
        : widget.delay.inMicroseconds /
              (widget.delay + widget.duration).inMicroseconds;
    final rise = _controller.drive(
      CurveTween(curve: Interval(delayShare, 1, curve: Curves.easeOut)),
    );
    return FadeTransition(
      opacity: rise,
      child: reduced
          ? widget.child
          : AnimatedBuilder(
              animation: rise,
              child: widget.child,
              builder: (context, child) => Transform.translate(
                offset: Offset(0, _offset * (1 - rise.value)),
                child: child,
              ),
            ),
    );
  }
}
