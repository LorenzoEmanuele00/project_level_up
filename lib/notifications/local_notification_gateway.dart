import 'dart:async';

import 'package:app_settings/app_settings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:levelup/notifications/notification_gateway.dart';
import 'package:timezone/timezone.dart' as tz;

/// Drawable of the status bar icon (kept in release by `res/raw/keep.xml`).
const _androidIcon = 'ic_notification';
const _androidChannelId = 'daily_reminders';

/// [NotificationGateway] on the plugins of Android and iOS.
class LocalNotificationGateway implements NotificationGateway {
  final _plugin = FlutterLocalNotificationsPlugin();
  final _taps = StreamController<void>.broadcast();
  Future<void>? _initialization;

  /// The name the Android channel was last created with.
  String? _channelName;

  @override
  Stream<void> get taps => _taps.stream;

  /// Initializes the plugin on first use; a failure is tried again later.
  Future<void> _ready() =>
      _initialization ??= _initialize().onError<Object>((error, stackTrace) {
        _initialization = null;
        Error.throwWithStackTrace(error, stackTrace);
      });

  Future<void> _initialize() async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_androidIcon),
        // The permission is asked only when the user turns the reminders on.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (_) => _taps.add(null),
    );
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  @override
  Future<bool> isPermissionGranted() async {
    await _ready();
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return (await _ios?.checkPermissions())?.isEnabled ?? false;
    }
    final enabled = await _android?.areNotificationsEnabled() ?? false;
    return enabled && !await _isChannelBlocked();
  }

  /// Whether the user turned off the reminder channel alone, which leaves the
  /// app permission granted. A channel not created yet is not blocked.
  Future<bool> _isChannelBlocked() async {
    final channels = await _android?.getNotificationChannels() ?? const [];
    return channels.any(
      (c) => c.id == _androidChannelId && c.importance == Importance.none,
    );
  }

  @override
  Future<bool> requestPermission() async {
    await _ready();
    final granted = defaultTargetPlatform == TargetPlatform.iOS
        ? await _ios?.requestPermissions(alert: true, sound: true)
        : await _android?.requestNotificationsPermission();
    return granted ?? false;
  }

  @override
  Future<List<PendingReminder>> pending() async {
    await _ready();
    final requests = await _plugin.pendingNotificationRequests();
    return [
      for (final r in requests)
        PendingReminder(id: r.id, title: r.title, body: r.body),
    ];
  }

  /// The instant goes to the system as UTC, so no time zone database is
  /// needed: the local time was already turned into an instant.
  @override
  Future<void> schedule(ReminderNotification notification) async {
    await _ready();
    await _ensureChannel(notification.channelName);
    await _plugin.zonedSchedule(
      id: notification.id,
      title: notification.title,
      body: notification.body,
      scheduledDate: tz.TZDateTime.from(notification.at, tz.UTC),
      // Inexact: no permission for exact alarms.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _androidChannelId,
          notification.channelName,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  }

  /// Creates the Android channel, or renames it when the language changed:
  /// scheduling alone creates a channel but never renames it.
  Future<void> _ensureChannel(String name) async {
    final android = _android;
    if (defaultTargetPlatform != TargetPlatform.android ||
        android == null ||
        name == _channelName) {
      return;
    }
    await android.createNotificationChannel(
      AndroidNotificationChannel(_androidChannelId, name),
    );
    _channelName = name;
  }

  @override
  Future<void> cancel(int id) async {
    await _ready();
    await _plugin.cancel(id: id);
  }

  @override
  Future<void> openSettings() =>
      AppSettings.openAppSettings(type: AppSettingsType.notification);
}
