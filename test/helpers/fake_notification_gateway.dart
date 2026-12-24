import 'dart:async';

import 'package:levelup/domain/reminder_plan.dart';
import 'package:levelup/notifications/notification_gateway.dart';

/// Records what reaches the operating system and lets the test decide how it
/// answers.
class FakeNotificationGateway implements NotificationGateway {
  /// The notifications scheduled and not cancelled, by id.
  final scheduled = <int, ReminderNotification>{};

  /// Every call that changes the schedule, in order: `+id` or `-id`.
  final log = <String>[];

  /// What [pending] returns besides [scheduled].
  final stale = <PendingReminder>[];

  /// An inexact alarm of [day] and [slot] that the system has not shown yet.
  int holdDelayed(DateTime day, ReminderSlot slot) {
    final id = reminderIdOf(day, slot);
    stale.add(PendingReminder(id: id, title: 'Delayed', body: 'Delayed'));
    return id;
  }

  bool granted = false;

  /// What [requestPermission] makes [granted] become.
  bool grantOnRequest = true;

  /// While set, [requestPermission] stays unanswered, like the system dialog.
  Completer<void>? requestGate;

  /// While set, [isPermissionGranted] waits for it.
  Completer<void>? readGate;

  int requests = 0;
  int settingsOpened = 0;
  int pendingReads = 0;

  /// Errors thrown by the matching calls while not null.
  Object? readPermissionError;
  Object? requestError;
  Object? pendingError;
  Object? scheduleError;
  Object? cancelError;
  Object? openSettingsError;

  /// While set, [schedule] waits for it.
  Completer<void>? gate;

  final _taps = StreamController<void>.broadcast(sync: true);

  void tap() => _taps.add(null);

  @override
  Stream<void> get taps => _taps.stream;

  @override
  Future<bool> isPermissionGranted() async {
    await readGate?.future;
    if (readPermissionError case final error?) throw error;
    return granted;
  }

  @override
  Future<bool> requestPermission() async {
    requests++;
    await requestGate?.future;
    if (requestError case final error?) throw error;
    return granted = grantOnRequest;
  }

  @override
  Future<List<PendingReminder>> pending() async {
    pendingReads++;
    if (pendingError case final error?) throw error;
    return [
      ...stale,
      for (final n in scheduled.values)
        PendingReminder(id: n.id, title: n.title, body: n.body),
    ];
  }

  @override
  Future<void> schedule(ReminderNotification notification) async {
    await gate?.future;
    if (scheduleError case final error?) throw error;
    log.add('+${notification.id}');
    scheduled[notification.id] = notification;
  }

  @override
  Future<void> cancel(int id) async {
    if (cancelError case final error?) throw error;
    log.add('-$id');
    scheduled.remove(id);
    stale.removeWhere((p) => p.id == id);
  }

  @override
  Future<void> openSettings() async {
    if (openSettingsError case final error?) throw error;
    settingsOpened++;
  }
}
