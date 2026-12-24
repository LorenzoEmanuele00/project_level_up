import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/reminder_plan.dart';
import 'package:levelup/notifications/notification_gateway.dart';
import 'package:levelup/ui/screens/home_screen.dart';

import '../../helpers/app_fixture.dart';
import '../../helpers/fake_notification_gateway.dart';

Future<AppFixture> _start(
  WidgetTester tester,
  FakeNotificationGateway gateway, {
  bool enabled = true,
  Locale locale = const Locale('it'),
}) async {
  final f = AppFixture(tester, gateway: gateway);
  await f.seedHero();
  await f.addHabit('Read');
  if (enabled) {
    await tester.runAsync(
      () => f.repo.updateReminderSettings(enabled: true, now: fixtureNow),
    );
  }
  await f.pump(locale: locale);
  return f;
}

List<ReminderNotification> _ordered(FakeNotificationGateway gateway) =>
    gateway.scheduled.values.toList()..sort((a, b) => a.at.compareTo(b.at));

Future<void> _resume(WidgetTester tester) async {
  for (final state in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('launch schedules the window without asking', (tester) async {
    final gateway = FakeNotificationGateway()..granted = true;
    final obsolete = gateway.holdDelayed(
      DateTime(2027, 6, 1),
      ReminderSlot.morning,
    );

    await _start(tester, gateway);

    // The fixture is at 09:00: this morning is past.
    final scheduled = _ordered(gateway);
    expect(scheduled, hasLength(55));
    expect(scheduled.first.at, DateTime(2026, 12, 17, 20));
    expect(scheduled.first.title, 'Missione di oggi ancora aperta');
    expect(scheduled[1].title, 'La missione di oggi ti aspetta');
    expect(scheduled[1].body, 'Apri LevelUp e scegli da quale habit partire.');
    expect(scheduled.first.channelName, 'Promemoria giornalieri');
    expect(gateway.log.first, '-$obsolete');
    expect(gateway.requests, 0);
  });

  testWidgets('reminders off cancel what is pending', (tester) async {
    final gateway = FakeNotificationGateway()..granted = true;
    gateway.stale.add(const PendingReminder(id: 1));

    await _start(tester, gateway, enabled: false);

    expect(gateway.log, ['-1']);
    expect(gateway.requests, 0);
  });

  testWidgets('a cold start keeps this morning’s delayed reminder', (
    tester,
  ) async {
    final gateway = FakeNotificationGateway()..granted = true;
    final delayed = gateway.holdDelayed(fixtureNow, ReminderSlot.morning);

    await _start(tester, gateway);

    expect(gateway.log, isNot(contains('-$delayed')));
    expect(gateway.stale.map((p) => p.id), [delayed]);
  });

  testWidgets('a failed cancel is tried again on resume', (tester) async {
    final gateway = FakeNotificationGateway()
      ..granted = true
      ..cancelError = StateError('busy');
    gateway.stale.add(const PendingReminder(id: 1));
    final previous = FlutterError.onError;
    FlutterError.onError = (_) {};
    await _start(tester, gateway, enabled: false);
    FlutterError.onError = previous;
    expect(gateway.stale, hasLength(1));

    gateway.cancelError = null;
    await _resume(tester);

    expect(gateway.stale, isEmpty);
  });

  testWidgets('completing the mission cancels tonight only', (tester) async {
    final gateway = FakeNotificationGateway()..granted = true;
    final f = await _start(tester, gateway);
    final tonight = _ordered(gateway).first.id;
    final habit = (await tester.runAsync(() => f.repo.watchHabits().first))!
        .single;
    gateway.log.clear();

    await f.complete(habit);
    await tester.pumpAndSettle();

    expect(gateway.log, ['-$tonight']);
  });

  testWidgets('resume follows the permission', (tester) async {
    final gateway = FakeNotificationGateway();
    await _start(tester, gateway);
    expect(gateway.scheduled, isEmpty);

    gateway.granted = true;
    await _resume(tester);
    expect(gateway.scheduled, hasLength(55));

    gateway.granted = false;
    await _resume(tester);
    expect(gateway.scheduled, isEmpty);
    expect(gateway.requests, 0);
  });

  testWidgets('midnight moves the window by a day', (tester) async {
    final gateway = FakeNotificationGateway()..granted = true;
    final f = await _start(tester, gateway);

    f.now = DateTime(2026, 12, 18, 0, 0, 1);
    await tester.pump(const Duration(hours: 16));
    await tester.pumpAndSettle();

    // Last night's one was shown: it is left in the notification center.
    final scheduled = [
      for (final n in _ordered(gateway))
        if (n.at.isAfter(f.now)) n,
    ];
    expect(scheduled.first.at, DateTime(2026, 12, 18, 8));
    expect(scheduled.last.at, DateTime(2027, 1, 14, 20));
    expect(scheduled, hasLength(56));
  });

  testWidgets('a new language writes the reminders again', (tester) async {
    final gateway = FakeNotificationGateway()..granted = true;
    await _start(tester, gateway);

    tester.platformDispatcher.localesTestValue = [const Locale('en')];
    await tester.pumpAndSettle();

    final scheduled = _ordered(gateway);
    expect(scheduled, hasLength(55));
    expect(scheduled.first.title, 'Today’s mission is still open');
    expect(scheduled.first.channelName, 'Daily reminders');
  });

  testWidgets('a broken plugin does not stop the app', (tester) async {
    final gateway = FakeNotificationGateway()
      ..readPermissionError = StateError('no plugin')
      ..pendingError = StateError('no plugin');
    final reported = <Object>[];
    final previous = FlutterError.onError;
    FlutterError.onError = (details) => reported.add(details.exception);
    final f = await _start(tester, gateway);
    final habit = (await tester.runAsync(() => f.repo.watchHabits().first))!
        .single;

    await f.complete(habit);
    await tester.pumpAndSettle();
    FlutterError.onError = previous;

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(reported, isNotEmpty);
  });
}
