import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/theme/overlay_colors.dart';
import 'package:levelup/ui/overlays/exp_overlay.dart';

import '../../helpers/widget_host.dart';

class _Probe {
  int closed = 0;
}

Widget _overlay(_Probe probe) => SizedBox(
  width: 360,
  height: 640,
  child: ExpOverlay(
    exp: 40,
    habitName: 'Allenamento in palestra',
    level: 6,
    levelExp: 80,
    expPerLevel: 100,
    onClose: () => probe.closed++,
  ),
);

List<String> _captureHaptics(WidgetTester tester) {
  final calls = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        calls.add(call.arguments as String);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return calls;
}

void main() {
  forBothThemes('shows the gain, the habit and the level progress in Italian', (
    tester,
    brightness,
  ) async {
    await tester.pumpWidget(
      widgetHost(_overlay(_Probe()), brightness: brightness),
    );
    await tester.pumpAndSettle();

    expect(find.text('HABIT COMPLETATA'), findsOneWidget);
    expect(find.text('+40 EXP'), findsOneWidget);
    expect(find.text('Allenamento in palestra'), findsOneWidget);
    expect(find.text('Livello 6 · 80/100 EXP'), findsOneWidget);
    expect(find.text('Continua'), findsOneWidget);
  });

  testWidgets('speaks English', (tester) async {
    await tester.pumpWidget(
      widgetHost(_overlay(_Probe()), locale: const Locale('en')),
    );
    await tester.pumpAndSettle();

    expect(find.text('HABIT COMPLETED'), findsOneWidget);
    expect(find.text('Level 6 · 80/100 EXP'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
  });

  forBothThemes('stays dark in both themes', (tester, brightness) async {
    await tester.pumpWidget(
      widgetHost(_overlay(_Probe()), brightness: brightness),
    );
    await tester.pumpAndSettle();

    final overline = tester.widget<Text>(find.text('HABIT COMPLETATA'));
    final name = tester.widget<Text>(find.text('Allenamento in palestra'));
    expect(overline.style?.color, OverlayColors.muted);
    expect(name.style?.color, OverlayColors.text);
  });

  testWidgets('the Continua button closes', (tester) async {
    final probe = _Probe();
    await tester.pumpWidget(widgetHost(_overlay(probe)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continua'));

    expect(probe.closed, 1);
  });

  testWidgets('a tap anywhere else closes too, once', (tester) async {
    final probe = _Probe();
    await tester.pumpWidget(widgetHost(_overlay(probe)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Allenamento in palestra'));
    expect(probe.closed, 1);

    await tester.tapAt(
      tester.getTopLeft(find.byType(ExpOverlay)) + const Offset(5, 5),
    );
    expect(probe.closed, 2);
  });

  testWidgets('the backdrop is announced as a close button', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(widgetHost(_overlay(_Probe())));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Chiudi'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('gives a light haptic tap when it appears', (tester) async {
    final haptics = _captureHaptics(tester);

    await tester.pumpWidget(widgetHost(_overlay(_Probe())));
    await tester.pumpAndSettle();

    expect(haptics, ['HapticFeedbackType.lightImpact']);
  });

  testWidgets('with reduced motion it still shows everything', (tester) async {
    await tester.pumpWidget(
      widgetHost(_overlay(_Probe()), disableAnimations: true),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('+40 EXP'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
