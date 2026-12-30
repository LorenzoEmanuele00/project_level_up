import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/ui/overlays/confetti.dart';

const _colors = [Color(0xFF000001), Color(0xFF000002), Color(0xFF000003)];

void main() {
  group('confettiPieces', () {
    final pieces = confettiPieces(_colors);

    test('is empty without colours to paint with', () {
      expect(confettiPieces(const []), isEmpty);
    });

    test('has the 22 pieces of the design', () {
      expect(pieces, hasLength(22));
    });

    test('spreads them across the width with the design formulas', () {
      expect(pieces[0].left, 0);
      expect(pieces[1].left, .37);
      expect(pieces[3].left, .11);
      expect(pieces.every((p) => p.left >= 0 && p.left < 1), isTrue);
    });

    test('sizes, delays and durations stay in the design ranges', () {
      for (final piece in pieces) {
        expect(piece.size, inInclusiveRange(5, 10));
        expect(piece.delay.inMilliseconds, inInclusiveRange(0, 390));
        expect(piece.duration.inMilliseconds, inInclusiveRange(750, 1240));
      }
    });

    test('cycles through the given colours', () {
      expect(pieces[0].color, _colors[0]);
      expect(pieces[1].color, _colors[1]);
      expect(pieces[3].color, _colors[0]);
    });
  });

  group('Confetti', () {
    testWidgets('paints without errors for its whole run and then settles', (
      tester,
    ) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            width: 360,
            height: 640,
            child: Confetti(colors: _colors),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.byType(Confetti), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('without colours it shows nothing and does not fail', (
    tester,
  ) async {
    await tester.pumpWidget(const Confetti(colors: []));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
