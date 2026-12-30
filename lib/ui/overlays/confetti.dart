import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Number of pieces in the level up confetti.
const confettiPieceCount = 22;

/// Vertical distance a piece falls, in logical pixels.
const _fallDistance = 460.0;
const _startOffset = -14.0;
const _turnDegrees = 600.0;
const _pieceRadius = 2.0;
const _fallCurve = Cubic(.3, .5, .6, 1);

/// One piece of confetti: where it starts and how it falls.
@immutable
class ConfettiPiece {
  const ConfettiPiece({
    required this.left,
    required this.size,
    required this.delay,
    required this.duration,
    required this.color,
  });

  /// Horizontal position as a share of the width, from 0 to 1.
  final double left;

  /// Side of the square piece.
  final double size;
  final Duration delay;
  final Duration duration;
  final Color color;

  Duration get end => delay + duration;
}

/// The 22 pieces of the design, deterministic so the shower always looks the
/// same: position, size, delay (up to .39 s) and fall time (.75 to 1.24 s)
/// follow the formulas of the design system; colours cycle through [colors].
List<ConfettiPiece> confettiPieces(List<Color> colors) => [
  for (var i = 0; i < (colors.isEmpty ? 0 : confettiPieceCount); i++)
    ConfettiPiece(
      left: ((i * 37) % 100) / 100,
      size: (5 + (i * 7) % 6).toDouble(),
      delay: Duration(milliseconds: ((i * 13) % 40) * 10),
      duration: Duration(milliseconds: 750 + ((i * 17) % 50) * 10),
      color: colors[i % colors.length],
    ),
];

/// A shower of confetti over the whole area it is given, played once.
class Confetti extends StatefulWidget {
  const Confetti({required this.colors, super.key});

  final List<Color> colors;

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti>
    with SingleTickerProviderStateMixin {
  late final List<ConfettiPiece> _pieces;
  late final Duration _total;
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _pieces = confettiPieces(widget.colors);
    _total = _pieces.fold(
      Duration.zero,
      (total, piece) => piece.end > total ? piece.end : total,
    );
    _controller = AnimationController(vsync: this, duration: _total)..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: CustomPaint(
        size: Size.infinite,
        painter: _ConfettiPainter(
          pieces: _pieces,
          progress: _controller.view,
          total: _total,
        ),
      ),
    ),
  );
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({
    required this.pieces,
    required this.progress,
    required this.total,
  }) : super(repaint: progress);

  final List<ConfettiPiece> pieces;
  final Animation<double> progress;
  final Duration total;

  @override
  void paint(Canvas canvas, Size size) {
    final now = total * progress.value;
    for (final piece in pieces) {
      final raw =
          (now - piece.delay).inMicroseconds / piece.duration.inMicroseconds;
      if (raw < 0) continue;
      final t = raw.clamp(0.0, 1.0);
      final fall = _fallCurve.transform(t);
      final paint = Paint()..color = piece.color.withValues(alpha: 1 - t);
      canvas
        ..save()
        ..translate(
          piece.left * size.width + piece.size / 2,
          _startOffset + _fallDistance * fall + piece.size / 2,
        )
        ..rotate(_turnDegrees * fall * math.pi / 180)
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: piece.size,
              height: piece.size,
            ),
            const Radius.circular(_pieceRadius),
          ),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) =>
      old.pieces != pieces || old.total != total;
}
