import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/theme/overlay_colors.dart';
import 'package:levelup/ui/overlays/confetti.dart';
import 'package:levelup/ui/overlays/level_up_overlay.dart';

import '../../helpers/widget_host.dart';

class _Probe {
  int closed = 0;
  int openedRewards = 0;
}

Widget _overlay(_Probe probe, {int level = 7, int rpGained = 5}) => SizedBox(
  width: 360,
  height: 640,
  child: LevelUpOverlay(
    level: level,
    rpGained: rpGained,
    rewardPoints: 35,
    onClose: () => probe.closed++,
    onOpenRewards: () => probe.openedRewards++,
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

void _tall(WidgetTester tester) {
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void _testTall(String description, Future<void> Function(WidgetTester) body) =>
    testWidgets(description, (tester) async {
      _tall(tester);
      await body(tester);
    });

void _forBothTall(
  String description,
  Future<void> Function(WidgetTester, Brightness) body,
) => forBothThemes(description, (tester, brightness) async {
  _tall(tester);
  await body(tester, brightness);
});

void main() {
  _forBothTall('shows the final level and the points earned in Italian', (
    tester,
    brightness,
  ) async {
    await tester.pumpWidget(
      widgetHost(_overlay(_Probe()), brightness: brightness),
    );
    await tester.pumpAndSettle();

    expect(find.text('LEVEL UP'), findsOneWidget);
    expect(find.text('LIVELLO'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    expect(find.text('Sei salito di livello!'), findsOneWidget);
    expect(find.text('+5 Reward Points'), findsOneWidget);
    expect(
      find.text(
        'Ora hai 35 punti. Spendili per sbloccare i premi che ti sei meritato.',
      ),
      findsOneWidget,
    );
    expect(find.text('Vai al Reward Shop'), findsOneWidget);
    expect(find.text('Continua più tardi'), findsOneWidget);
  });

  _testTall('after several levels it shows the final level and total RP', (
    tester,
  ) async {
    await tester.pumpWidget(
      widgetHost(_overlay(_Probe(), level: 9, rpGained: 15)),
    );
    await tester.pumpAndSettle();

    expect(find.text('9'), findsOneWidget);
    expect(find.text('+15 Reward Points'), findsOneWidget);
  });

  _testTall('speaks English', (tester) async {
    await tester.pumpWidget(
      widgetHost(_overlay(_Probe()), locale: const Locale('en')),
    );
    await tester.pumpAndSettle();

    expect(find.text('You levelled up!'), findsOneWidget);
    expect(find.text('LEVEL'), findsOneWidget);
    expect(find.text('Go to the Reward Shop'), findsOneWidget);
    expect(find.text('Continue later'), findsOneWidget);
  });

  _forBothTall('stays dark in both themes', (tester, brightness) async {
    await tester.pumpWidget(
      widgetHost(_overlay(_Probe()), brightness: brightness),
    );
    await tester.pumpAndSettle();

    final title = tester.widget<Text>(find.text('Sei salito di livello!'));
    final points = tester.widget<Text>(find.text('+5 Reward Points'));
    expect(title.style?.color, OverlayColors.text);
    expect(points.style?.color, OverlayColors.gold);
  });

  _testTall('"Vai al Reward Shop" opens the shop and does not close alone', (
    tester,
  ) async {
    final probe = _Probe();
    await tester.pumpWidget(widgetHost(_overlay(probe)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Vai al Reward Shop'));

    expect(probe.openedRewards, 1);
    expect(probe.closed, 0);
  });

  _testTall('"Continua più tardi" closes without opening the shop', (
    tester,
  ) async {
    final probe = _Probe();
    await tester.pumpWidget(widgetHost(_overlay(probe)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continua più tardi'));

    expect(probe.closed, 1);
    expect(probe.openedRewards, 0);
  });

  _testTall('a tap anywhere else closes', (tester) async {
    final probe = _Probe();
    await tester.pumpWidget(widgetHost(_overlay(probe)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sei salito di livello!'));

    expect(probe.closed, 1);
    expect(probe.openedRewards, 0);
  });

  _testTall('gives a heavy haptic tap when it appears', (tester) async {
    final haptics = _captureHaptics(tester);

    await tester.pumpWidget(widgetHost(_overlay(_Probe())));
    await tester.pumpAndSettle();

    expect(haptics, ['HapticFeedbackType.heavyImpact']);
  });

  _testTall('rains confetti, but not with reduced motion', (tester) async {
    await tester.pumpWidget(widgetHost(_overlay(_Probe())));
    await tester.pump();
    expect(find.byType(Confetti), findsOneWidget);
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      widgetHost(_overlay(_Probe()), disableAnimations: true),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(Confetti), findsNothing);
    expect(find.text('Sei salito di livello!'), findsOneWidget);
  });
}
