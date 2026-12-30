import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/ui/atoms/habit_check.dart';
import 'package:levelup/ui/overlays/exp_overlay.dart';
import 'package:levelup/ui/screens/home_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app_fixture.dart';

void main() {
  testWidgets('with a celebration on the Home, back closes it, not the app', (
    tester,
  ) async {
    // The framework reports back handling only to a running app.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final handlesBack = <bool>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.setFrameworkHandlesBack') {
          handlesBack.add(call.arguments as bool);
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
    final app = AppFixture(tester);
    await app.seedHero();
    await app.addHabit('Leggere');
    await app.pump();

    await tester.tap(find.byType(HabitCheck));
    await tester.pumpAndSettle();
    expect(find.byType(ExpOverlay), findsOneWidget);
    expect(handlesBack.last, isTrue, reason: 'Android must ask the app');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(ExpOverlay), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(handlesBack.last, isFalse, reason: 'back leaves the app again');
  });
}
