import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/ui/molecules/app_toast.dart';
import 'package:levelup/ui/overlays/insufficient_toast.dart';

import '../../helpers/widget_host.dart';

Widget _toast(VoidCallback onClose, {bool disableAnimations = false}) =>
    widgetHost(
      SizedBox(
        width: 360,
        height: 640,
        child: InsufficientToast(missing: 30, onClose: onClose),
      ),
      disableAnimations: disableAnimations,
    );

void main() {
  testWidgets('says how many points are missing', (tester) async {
    await tester.pumpWidget(_toast(() {}));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Punti insufficienti'), findsOneWidget);
    expect(
      find.text(
        'Ti mancano ancora 30 punti. Completa qualche habit e sali di livello.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('is anchored at the bottom with 16 at the sides and 30 below', (
    tester,
  ) async {
    await tester.pumpWidget(_toast(() {}));
    await tester.pump(const Duration(seconds: 1));
    final overlay = tester.getRect(find.byType(InsufficientToast));

    final card = tester.getRect(find.byType(AppToast));

    expect(card.left - overlay.left, 16);
    expect(overlay.right - card.right, 16);
    expect(overlay.bottom - card.bottom, 30);
  });

  testWidgets('it is announced to screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_toast(() {}));
    await tester.pump(const Duration(seconds: 1));

    final node = tester.getSemantics(find.text('Punti insufficienti'));

    expect(node.flagsCollection.isLiveRegion, isTrue);
    handle.dispose();
  });

  testWidgets('a tap closes it', (tester) async {
    var closed = 0;
    await tester.pumpWidget(_toast(() => closed++));
    await tester.pump(const Duration(seconds: 1));

    await tester.tapAt(
      tester.getTopLeft(find.byType(InsufficientToast)) + const Offset(40, 50),
    );

    expect(closed, 1);
  });

  testWidgets('with reduced motion it only fades in', (tester) async {
    await tester.pumpWidget(_toast(() {}, disableAnimations: true));

    await tester.pump(const Duration(milliseconds: 160));

    expect(tester.hasRunningAnimations, isFalse);
    expect(find.text('Punti insufficienti'), findsOneWidget);
  });
}
