import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/notifications/local_notification_gateway.dart';
import 'package:levelup/notifications/notification_gateway.dart';

const _channel = MethodChannel('dexterous.com/flutter/local_notifications');
const _clockChannel = MethodChannel('levelup/reminder_clock');
const _settingsChannel = MethodChannel('com.spencerccf.app_settings/methods');

/// Far enough ahead that the plugin accepts it as future.
final _at = DateTime(2100, 6, 1, 8);

ReminderNotification _note() => ReminderNotification(
  id: 7,
  at: _at,
  title: 'Title',
  body: 'Body',
  channelName: 'Daily',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<MethodCall> calls;
  late Map<String, Object?> answers;
  late Set<String> failing;

  setUp(() {
    calls = [];
    failing = {};
    answers = {'initialize': true, 'timeZoneName': 'Asia/Tokyo'};
    messenger.setMockMethodCallHandler(_channel, (call) async {
      calls.add(call);
      if (failing.contains(call.method)) throw PlatformException(code: 'x');
      return answers[call.method];
    });
    messenger.setMockMethodCallHandler(_clockChannel, (call) async {
      calls.add(call);
      if (failing.contains(call.method)) throw PlatformException(code: 'x');
      return answers[call.method];
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(_clockChannel, null);
      messenger.setMockMethodCallHandler(_channel, null);
      debugDefaultTargetPlatformOverride = null;
    });
  });

  LocalNotificationGateway on(TargetPlatform platform) {
    debugDefaultTargetPlatformOverride = platform;
    if (platform == TargetPlatform.android) {
      AndroidFlutterLocalNotificationsPlugin.registerWith();
    } else {
      IOSFlutterLocalNotificationsPlugin.registerWith();
    }
    return LocalNotificationGateway();
  }

  MethodCall call(String method) =>
      calls.singleWhere((c) => c.method == method);
  Map<Object?, Object?> args(String method) =>
      call(method).arguments as Map<Object?, Object?>;

  test('initializes once, with the status bar icon', () async {
    final gateway = on(TargetPlatform.android);

    await gateway.pending();
    await gateway.cancel(1);

    expect(args('initialize')['defaultIcon'], 'ic_notification');
  });

  test('never asks for permission while initializing on iOS', () async {
    await on(TargetPlatform.iOS).pending();

    final settings = args('initialize');
    expect(settings['requestAlertPermission'], isFalse);
    expect(settings['requestSoundPermission'], isFalse);
    expect(settings['requestBadgePermission'], isFalse);
  });

  test('a failed initialization is tried again', () async {
    final gateway = on(TargetPlatform.android);
    failing.add('initialize');

    await expectLater(gateway.pending(), throwsA(isA<PlatformException>()));

    failing.clear();
    await gateway.pending();
    expect(calls.where((c) => c.method == 'initialize'), hasLength(2));
  });

  test('schedules the wall time of the device zone on Android', () async {
    await on(TargetPlatform.android).schedule(_note());

    final sent = args('zonedSchedule');
    expect(sent['id'], 7);
    expect(sent['title'], 'Title');
    expect(sent['body'], 'Body');
    expect(sent['timeZoneName'], 'Asia/Tokyo');
    expect(sent['scheduledDateTime'], '2100-06-01T08:00:00');
    // Tells the native side the entry holds a wall time.
    expect(sent['payload'], 'wall-clock');
    expect(sent, isNot(contains('matchDateTimeComponents')));
    final android = sent['platformSpecifics']! as Map<Object?, Object?>;
    expect(android['channelId'], 'daily_reminders');
    expect(android['channelName'], 'Daily');
    expect(android['scheduleMode'], 'inexactAllowWhileIdle');
  });

  test('creates the channel before the first notification on it', () async {
    final gateway = on(TargetPlatform.android);

    await gateway.schedule(_note());
    await gateway.schedule(_note());

    expect(
      calls
          .map((c) => c.method)
          .where((m) => m != 'initialize' && m != 'timeZoneName'),
      ['createNotificationChannel', 'zonedSchedule', 'zonedSchedule'],
    );
    final channel = args('createNotificationChannel');
    expect(channel['id'], 'daily_reminders');
    expect(channel['name'], 'Daily');
  });

  test('a new channel name renames the channel', () async {
    final gateway = on(TargetPlatform.android);
    await gateway.schedule(_note());
    calls.clear();

    await gateway.schedule(
      ReminderNotification(
        id: 7,
        at: _at,
        title: 'Title',
        body: 'Body',
        channelName: 'Giornalieri',
      ),
    );

    expect(args('createNotificationChannel')['name'], 'Giornalieri');
  });

  test('has no channel on iOS', () async {
    await on(TargetPlatform.iOS).schedule(_note());

    expect(
      calls.map((c) => c.method),
      isNot(contains('createNotificationChannel')),
    );
  });

  test('schedules on iOS with the offset of UTC', () async {
    await on(TargetPlatform.iOS).schedule(_note());

    final sent = args('zonedSchedule');
    expect(sent['scheduledDateTimeISO8601'], _at.toUtc().toIso8601String());
    expect(sent['timeZoneName'], 'Etc/UTC');
  });

  test('reads the device zone at every schedule on Android', () async {
    final gateway = on(TargetPlatform.android);
    await gateway.schedule(_note());
    calls.clear();
    answers['timeZoneName'] = 'America/New_York';

    await gateway.schedule(_note());

    expect(args('zonedSchedule')['timeZoneName'], 'America/New_York');
    expect(args('zonedSchedule')['scheduledDateTime'], '2100-06-01T08:00:00');
  });

  test('schedules nothing without the device zone', () async {
    final gateway = on(TargetPlatform.android);
    failing.add('timeZoneName');

    await expectLater(
      gateway.schedule(_note()),
      throwsA(isA<PlatformException>()),
    );

    expect(calls.map((c) => c.method), isNot(contains('zonedSchedule')));
  });

  test(
    'frees the pending ones from their zone after scheduling on iOS',
    () async {
      await on(TargetPlatform.iOS).schedule(_note());

      expect(calls.map((c) => c.method).where((m) => m != 'initialize'), [
        'zonedSchedule',
        'floatPendingReminders',
      ]);
    },
  );

  test('a failure to free them on iOS is not swallowed', () async {
    final gateway = on(TargetPlatform.iOS);
    failing.add('floatPendingReminders');

    await expectLater(
      gateway.schedule(_note()),
      throwsA(isA<PlatformException>()),
    );
  });

  test('has nothing to free on Android', () async {
    await on(TargetPlatform.android).schedule(_note());

    expect(
      calls.map((c) => c.method),
      isNot(contains('floatPendingReminders')),
    );
  });

  test('cancels by id and reads the pending ones', () async {
    final gateway = on(TargetPlatform.android);
    answers['pendingNotificationRequests'] = [
      {'id': 3, 'title': 't', 'body': 'b', 'payload': ''},
    ];

    final pending = await gateway.pending();
    await gateway.cancel(3);

    expect(pending.single.id, 3);
    expect(pending.single.title, 't');
    expect(pending.single.body, 'b');
    expect(args('cancel')['id'], 3);
  });

  test('reads and requests the permission on Android', () async {
    final gateway = on(TargetPlatform.android);
    answers['areNotificationsEnabled'] = true;
    answers['requestNotificationsPermission'] = false;

    expect(await gateway.isPermissionGranted(), isTrue);
    expect(await gateway.requestPermission(), isFalse);
  });

  Map<String, Object?> channel(String id, int importance) => {
    'id': id,
    'name': 'Daily',
    'description': null,
    'groupId': null,
    'showBadge': true,
    'importance': importance,
    'bypassDnd': false,
    'playSound': false,
    'enableLights': false,
    'enableVibration': true,
    'vibrationPattern': null,
    'ledColor': 0,
    'audioAttributesUsage': 5,
  };

  for (final (description, channels, granted) in [
    ('a blocked reminder channel', [('daily_reminders', 0)], false),
    ('a quiet reminder channel', [('daily_reminders', 1)], true),
    ('another blocked channel', [('other', 0)], true),
    ('no channel yet', <(String, int)>[], true),
  ]) {
    test('with $description the permission is $granted', () async {
      final gateway = on(TargetPlatform.android);
      answers['areNotificationsEnabled'] = true;
      answers['getNotificationChannels'] = [
        for (final (id, importance) in channels) channel(id, importance),
      ];

      expect(await gateway.isPermissionGranted(), granted);
    });
  }

  test('an unknown answer counts as not granted', () async {
    expect(await on(TargetPlatform.android).isPermissionGranted(), isFalse);
  });

  test('reads and requests the permission on iOS', () async {
    final gateway = on(TargetPlatform.iOS);
    answers['checkPermissions'] = {'isEnabled': true};
    answers['requestPermissions'] = true;

    expect(await gateway.isPermissionGranted(), isTrue);
    expect(await gateway.requestPermission(), isTrue);
    expect(args('requestPermissions')['alert'], isTrue);
    expect(args('requestPermissions')['sound'], isTrue);
    expect(args('requestPermissions')['badge'], isFalse);
  });

  test('a tap on a notification is announced', () async {
    final gateway = on(TargetPlatform.android);
    var taps = 0;
    final subscription = gateway.taps.listen((_) => taps++);
    addTearDown(subscription.cancel);
    await gateway.pending();

    await messenger.handlePlatformMessage(
      _channel.name,
      _channel.codec.encodeMethodCall(
        const MethodCall('didReceiveNotificationResponse', {
          'notificationId': 7,
          'notificationResponseType': 0,
          'payload': '',
        }),
      ),
      (_) {},
    );
    await Future<void>.delayed(Duration.zero);

    expect(taps, 1);
  });

  test('opens the notification settings of the system', () async {
    final opened = <MethodCall>[];
    messenger.setMockMethodCallHandler(_settingsChannel, (call) async {
      opened.add(call);
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(_settingsChannel, null),
    );

    await on(TargetPlatform.android).openSettings();

    expect(
      (opened.single.arguments as Map<Object?, Object?>)['type'],
      'notification',
    );
  });
}
