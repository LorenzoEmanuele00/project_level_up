import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/ui/motion/overlay_motion.dart';

Widget _host(Widget child, {bool disableAnimations = false}) => Directionality(
  textDirection: TextDirection.ltr,
  child: MediaQuery(
    data: MediaQueryData(disableAnimations: disableAnimations),
    child: child,
  ),
);

double _opacityOf(WidgetTester tester) =>
    tester.widget<FadeTransition>(find.byType(FadeTransition)).opacity.value;

void main() {
  group('PopIn', () {
    testWidgets('starts small and transparent and ends in place', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const PopIn(kind: PopKind.popIn, child: Text('x'))),
      );

      final start = tester.widget<Transform>(find.byType(Transform));
      expect(start.transform.entry(0, 0), lessThan(1));
      expect(_opacityOf(tester), lessThan(.5));

      await tester.pumpAndSettle();

      final end = tester.widget<Transform>(find.byType(Transform));
      expect(end.transform.getMaxScaleOnAxis(), closeTo(1, .001));
      expect(_opacityOf(tester), 1);
    });

    testWidgets('pop2 overshoots past its final size on the way', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const PopIn(kind: PopKind.pop2, child: Text('x'))),
      );

      await tester.pump(const Duration(milliseconds: 420));

      final mid = tester.widget<Transform>(find.byType(Transform));
      expect(mid.transform.getMaxScaleOnAxis(), greaterThan(1));
    });

    testWidgets('with reduced motion only fades in 150 ms, no scale', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const PopIn(kind: PopKind.popIn, child: Text('x')),
          disableAnimations: true,
        ),
      );

      expect(find.byType(Transform), findsNothing);
      expect(_opacityOf(tester), 0);

      await tester.pump(const Duration(milliseconds: 150));

      expect(_opacityOf(tester), 1);
    });
  });

  group('FloatUp', () {
    testWidgets('rises into place after its delay', (tester) async {
      await tester.pumpWidget(
        _host(
          const FloatUp(delay: Duration(milliseconds: 100), child: Text('x')),
        ),
      );

      expect(_opacityOf(tester), 0);

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 250));
      expect(_opacityOf(tester), inExclusiveRange(0, 1));

      await tester.pumpAndSettle();
      expect(_opacityOf(tester), 1);
    });

    testWidgets('with reduced motion fades in without a delay offset', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const FloatUp(delay: Duration(milliseconds: 100), child: Text('x')),
          disableAnimations: true,
        ),
      );

      await tester.pump(const Duration(milliseconds: 150));

      expect(_opacityOf(tester), 1);
    });

    testWidgets('turning motion off while it waits shortens it', (
      tester,
    ) async {
      const child = FloatUp(
        delay: Duration(milliseconds: 100),
        child: Text('x'),
      );
      await tester.pumpWidget(_host(child));

      await tester.pumpWidget(_host(child, disableAnimations: true));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));

      expect(_opacityOf(tester), 1);
    });
  });
}
