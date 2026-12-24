import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The native code that keeps the reminders at their local time relies on
/// internals of this version of flutter_local_notifications:
///
/// - Android (`ReminderZoneReceiver`): the `scheduled_notifications`
///   preferences, the `timeZoneName`, `scheduledDateTime` and `payload` fields
///   of their entries, the request code of the alarms and the reschedule done
///   by `ScheduledNotificationBootReceiver`.
/// - iOS (`ReminderClock`): calendar triggers carrying a time zone and the
///   `NotificationId` key of `userInfo`.
///
/// Check them all again before changing it.
const _reliedOn = '23.2.0';

void main() {
  test('the lock file has the version whose internals are relied on', () {
    final version = RegExp(
      r'\n  flutter_local_notifications:\n(?:    .*\n|      .*\n)*?'
      r'    version: "([^"]+)"',
    ).firstMatch(File('pubspec.lock').readAsStringSync())?.group(1);

    expect(version, _reliedOn);
  });

  test('pubspec pins it exactly', () {
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains('\n  flutter_local_notifications: $_reliedOn\n'),
    );
  });
}
