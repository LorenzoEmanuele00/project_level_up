import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:levelup/app/router.dart';
import 'package:levelup/ui/screens/habit_detail_sheet.dart';
import 'package:levelup/ui/screens/habit_form_screen.dart';
import 'package:levelup/ui/screens/home_screen.dart';
import 'package:levelup/ui/screens/profile_sheet.dart';
import 'package:levelup/ui/screens/register/register_flow.dart';
import 'package:levelup/ui/screens/reward_form_screen.dart';
import 'package:levelup/ui/screens/settings_sheet.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app_fixture.dart';
import '../../helpers/fake_notification_gateway.dart';

final _gateway = FakeNotificationGateway();

Future<AppFixture> _start(WidgetTester tester) async {
  final f = AppFixture(tester, gateway: _gateway);
  await f.seedHero();
  await f.addHabit('Read');
  await f.pump();
  return f;
}

Future<void> _push(WidgetTester tester, String path) async {
  // The top page: whatever is visible can reach the router.
  GoRouter.of(tester.element(find.byType(Scaffold).last)).push(path);
  await tester.pumpAndSettle();
}

Future<void> _tapReminder(WidgetTester tester) async {
  _gateway.tap();
  await tester.pumpAndSettle();
}

void _expectHomeOnly() {
  expect(find.byType(HomeScreen), findsOneWidget);
  expect(find.byType(ProfileSheet), findsNothing);
  expect(find.byType(SettingsSheet), findsNothing);
  expect(find.byType(HabitDetailSheet), findsNothing);
}

void main() {
  testWidgets('on the Home it stays there', (tester) async {
    await _start(tester);

    await _tapReminder(tester);

    _expectHomeOnly();
  });

  testWidgets('from stacked sheets it goes to the Home', (tester) async {
    await _start(tester);
    await _push(tester, AppRoutes.profile);
    await _push(tester, AppRoutes.settings);

    await _tapReminder(tester);

    _expectHomeOnly();
  });

  testWidgets('it closes the habit detail', (tester) async {
    await _start(tester);
    await tester.tap(find.text('Read'));
    await tester.pumpAndSettle();
    expect(find.byType(HabitDetailSheet), findsOneWidget);

    await _tapReminder(tester);

    _expectHomeOnly();
  });

  testWidgets('an open new habit form stays, with what was typed', (
    tester,
  ) async {
    await _start(tester);
    await _push(tester, AppRoutes.habits);
    await _push(tester, AppRoutes.habitNew);
    await tester.enterText(find.byType(TextField), 'Half written');

    await _tapReminder(tester);

    expect(find.byType(HabitFormScreen), findsOneWidget);
    expect(find.text('Half written'), findsOneWidget);
  });

  for (final path in [
    AppRoutes.rewardNew,
    AppRoutes.habitEdit('any'),
    AppRoutes.rewardEdit('any'),
  ]) {
    testWidgets('the form at $path stays', (tester) async {
      await _start(tester);
      await _push(tester, path);
      final forms = find.byWidgetPredicate(
        (w) => w is RewardFormScreen || w is HabitFormScreen,
      );
      expect(forms, findsOneWidget);

      await _tapReminder(tester);

      expect(forms, findsOneWidget);
    });
  }

  testWidgets('without a hero the registration stays where it was', (
    tester,
  ) async {
    await AppFixture(tester, gateway: _gateway).pump();
    await tester.tap(find.text('Avanti'));
    await tester.pumpAndSettle();

    await _tapReminder(tester);

    expect(find.byType(RegisterFlow), findsOneWidget);
    expect(find.text('Dai un volto al tuo eroe'), findsOneWidget);
  });
}
