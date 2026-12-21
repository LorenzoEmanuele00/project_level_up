import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/theme/overlay_colors.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:levelup/ui/overlays/reward_unlocked_overlay.dart';

import '../../helpers/widget_host.dart';

Widget _overlay(
  VoidCallback onClose, {
  bool disableAnimations = false,
  Locale locale = const Locale('it'),
}) => widgetHost(
  SizedBox(
    width: 360,
    height: 640,
    child: RewardUnlockedOverlay(name: 'Cena fuori', onClose: onClose),
  ),
  disableAnimations: disableAnimations,
  locale: locale,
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
  testWidgets('shows the overline, the reward name and the message', (
    tester,
  ) async {
    await tester.pumpWidget(_overlay(() {}));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('REWARD SBLOCCATA'), findsOneWidget);
    expect(find.text('Cena fuori'), findsOneWidget);
    expect(
      find.text('Te la sei guadagnata. Ora vai e goditela davvero.'),
      findsOneWidget,
    );
    expect(find.text('Fantastico'), findsOneWidget);
  });

  testWidgets('the button closes it', (tester) async {
    var closed = 0;
    await tester.pumpWidget(_overlay(() => closed++));
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.text('Fantastico'));

    expect(closed, 1);
  });

  testWidgets('a tap anywhere closes it', (tester) async {
    var closed = 0;
    await tester.pumpWidget(_overlay(() => closed++));
    await tester.pump(const Duration(seconds: 1));

    await tester.tapAt(
      tester.getTopLeft(find.byType(RewardUnlockedOverlay)) +
          const Offset(10, 10),
    );

    expect(closed, 1);
  });

  testWidgets('gives a haptic tap when it appears', (tester) async {
    final haptics = _captureHaptics(tester);

    await tester.pumpWidget(_overlay(() {}));
    await tester.pump(const Duration(seconds: 1));

    expect(haptics, ['HapticFeedbackType.mediumImpact']);
  });

  testWidgets('sits on the dark reward scrim', (tester) async {
    await tester.pumpWidget(_overlay(() {}));
    await tester.pump(const Duration(seconds: 1));

    final scrims = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .where(
          (b) =>
              (b.decoration as BoxDecoration).color ==
              OverlayColors.rewardScrim,
        );

    expect(scrims, isNotEmpty);
  });

  double giftTilt(WidgetTester tester) => tester
      .widgetList<Transform>(
        find.ancestor(
          of: find.byType(AppIcon),
          matching: find.byType(Transform),
        ),
      )
      .map((t) => t.transform.getRotation().entry(0, 1).abs())
      .fold(0.0, math.max);

  testWidgets('the gift wiggles', (tester) async {
    await tester.pumpWidget(_overlay(() {}));
    await tester.pump(const Duration(milliseconds: 500));

    // A quarter of the swing (50 ms into the second): at full tilt.
    await tester.pump(const Duration(milliseconds: 550));
    final tilted = giftTilt(tester);

    expect(tilted, greaterThan(0.05));
  });

  testWidgets('with reduced motion the gift stays still', (tester) async {
    await tester.pumpWidget(_overlay(() {}, disableAnimations: true));
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pump(const Duration(milliseconds: 50));

    expect(giftTilt(tester), 0);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('English texts', (tester) async {
    await tester.pumpWidget(_overlay(() {}, locale: const Locale('en')));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('REWARD UNLOCKED'), findsOneWidget);
    expect(find.text('Awesome'), findsOneWidget);
  });
}
