/// What the user wants about the daily reminders. Local to the device: it is
/// not part of the cloud sync.
class ReminderSettings {
  const ReminderSettings({required this.enabled});

  /// Reminders are off until the user turns them on.
  static const off = ReminderSettings(enabled: false);

  final bool enabled;

  @override
  bool operator ==(Object other) =>
      other is ReminderSettings && other.enabled == enabled;

  @override
  int get hashCode => enabled.hashCode;
}
