/// A notification to show once, at [at].
class ReminderNotification {
  const ReminderNotification({
    required this.id,
    required this.at,
    required this.title,
    required this.body,
    required this.channelName,
  });

  final int id;
  final DateTime at;
  final String title;
  final String body;

  /// Name of the Android channel, as shown in the system settings.
  final String channelName;

  @override
  bool operator ==(Object other) =>
      other is ReminderNotification &&
      other.id == id &&
      other.at == at &&
      other.title == title &&
      other.body == body &&
      other.channelName == channelName;

  @override
  int get hashCode => Object.hash(id, at, title, body, channelName);
}

/// A notification the system still has to show.
class PendingReminder {
  const PendingReminder({required this.id, this.title, this.body});

  final int id;
  final String? title;
  final String? body;
}

/// The notifications of the operating system. Calls may throw.
abstract interface class NotificationGateway {
  /// One event each time the user taps a notification while the app lives.
  Stream<void> get taps;

  /// Whether the system lets the app show notifications. Never asks.
  Future<bool> isPermissionGranted();

  /// Asks the user (the system decides whether a dialog appears) and returns
  /// whether notifications are allowed.
  Future<bool> requestPermission();

  Future<List<PendingReminder>> pending();

  /// Schedules [notification], replacing the one with the same id.
  Future<void> schedule(ReminderNotification notification);

  Future<void> cancel(int id);

  /// Opens the notification settings of the app in the system.
  Future<void> openSettings();
}

/// Does nothing: the default, and what tests get unless they ask otherwise.
class NoopNotificationGateway implements NotificationGateway {
  const NoopNotificationGateway();

  @override
  Stream<void> get taps => const Stream.empty();

  @override
  Future<bool> isPermissionGranted() async => false;

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<List<PendingReminder>> pending() async => const [];

  @override
  Future<void> schedule(ReminderNotification notification) async {}

  @override
  Future<void> cancel(int id) async {}

  @override
  Future<void> openSettings() async {}
}
