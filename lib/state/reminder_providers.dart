import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/domain/reminder_plan.dart';
import 'package:levelup/notifications/notification_gateway.dart';
import 'package:levelup/notifications/reminder_scheduler.dart';
import 'package:levelup/state/game_providers.dart';
import 'package:levelup/state/today_providers.dart';

/// The notifications of the system. It does nothing unless the app (or a
/// test) puts another one in its place.
final notificationGatewayProvider = Provider<NotificationGateway>(
  (ref) => const NoopNotificationGateway(),
);

final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => ReminderScheduler(
    ref.watch(notificationGatewayProvider),
    now: ref.watch(clockProvider),
  ),
);

/// What the user wants about the reminders.
final reminderSettingsProvider = StreamProvider<ReminderSettings>(
  (ref) => ref.watch(gameRepositoryProvider).watchReminderSettings(),
);

/// Whether the system lets the app notify. Read at launch and on [refresh]
/// (every resume); it asks the user only on [request].
class NotificationPermissionNotifier extends AsyncNotifier<bool> {
  /// Counts the reads, so that only the latest one decides.
  int _latest = 0;

  /// The latest [refresh] started.
  Future<void>? _latestRefresh;

  @override
  Future<bool> build() => _read();

  Future<void> refresh() => _latestRefresh = _refresh();

  Future<void> _refresh() async {
    final read = ++_latest;
    final next = await AsyncValue.guard(_read);
    if (ref.mounted && read == _latest) state = next;
  }

  Future<void> request() async {
    try {
      await ref.read(notificationGatewayProvider).requestPermission();
    } on Object catch (error, stackTrace) {
      reportReminderError(error, stackTrace, 'asking for the permission');
    }
    if (!ref.mounted) return;
    var awaited = refresh();
    await awaited;
    // A resume may have started a newer read, whose answer is the one that
    // counts: the request is over only when that is in.
    while (ref.mounted && awaited != _latestRefresh) {
      awaited = _latestRefresh!;
      await awaited;
    }
  }

  Future<bool> _read() async {
    try {
      return await ref.read(notificationGatewayProvider).isPermissionGranted();
    } on Object catch (error, stackTrace) {
      reportReminderError(error, stackTrace, 'reading the permission');
      rethrow;
    }
  }
}

final notificationPermissionProvider =
    AsyncNotifierProvider<NotificationPermissionNotifier, bool>(
      NotificationPermissionNotifier.new,
      // The next resume reads it again.
      retry: (_, _) => null,
    );

/// How many turn-ons are still waiting for the user's answer. Until it comes,
/// a permission not granted does not mean blocked.
class PendingPermissionNotifier extends Notifier<int> {
  @override
  int build() => 0;

  /// Runs [action] counting it as waiting for the answer.
  Future<T> during<T>(Future<T> Function() action) async {
    state++;
    try {
      return await action();
    } finally {
      if (ref.mounted) state--;
    }
  }
}

final pendingPermissionProvider =
    NotifierProvider<PendingPermissionNotifier, int>(
      PendingPermissionNotifier.new,
    );

/// Turns the reminders on and off.
class ReminderActions {
  const ReminderActions(this._ref);

  final Ref _ref;

  /// Saves the wish and, when turning on, asks for the permission. False when
  /// the wish could not be saved (the error is reported).
  Future<bool> setEnabled(bool enabled) {
    if (!enabled) return _save(enabled);
    // Counted from before the save: the wish shows as soon as it is stored.
    return _ref.read(pendingPermissionProvider.notifier).during(() async {
      if (!await _save(enabled)) return false;
      await _ref.read(notificationPermissionProvider.notifier).request();
      return true;
    });
  }

  Future<bool> _save(bool enabled) async {
    try {
      await _ref
          .read(gameRepositoryProvider)
          .updateReminderSettings(
            enabled: enabled,
            now: _ref.read(clockProvider)(),
          );
    } on Object catch (error, stackTrace) {
      reportReminderError(error, stackTrace, 'saving the reminder settings');
      return false;
    }
    return true;
  }

  Future<void> openSystemSettings() async {
    try {
      await _ref.read(notificationGatewayProvider).openSettings();
    } on Object catch (error, stackTrace) {
      reportReminderError(error, stackTrace, 'opening the system settings');
    }
  }
}

final reminderActionsProvider = Provider<ReminderActions>(ReminderActions.new);

/// What the schedule should be: the [reminders], and whether they are on and
/// allowed at all ([active]).
typedef ReminderPlan = ({bool active, List<Reminder> reminders});

const ReminderPlan _inactive = (active: false, reminders: []);

/// The wanted [ReminderPlan]; null while that is not known (loading or
/// failed), when the schedule is left alone.
final reminderPlanProvider = Provider<ReminderPlan?>((ref) {
  // A new day moves the window on.
  ref.watch(todayProvider);
  final settings = ref.watch(reminderSettingsProvider);
  if (!_isReady(settings)) return null;
  if (!settings.requireValue.enabled) return _inactive;
  final granted = ref.watch(notificationPermissionProvider);
  if (!_isReady(granted)) return null;
  if (!granted.requireValue) return _inactive;

  final hero = ref.watch(heroProvider);
  final habits = ref.watch(activeHabitsProvider);
  final completions = ref.watch(completionWindowProvider);
  if (!_isReady(hero) || !_isReady(habits) || !_isReady(completions)) {
    return null;
  }
  if (hero.requireValue == null) return (active: true, reminders: const []);
  return (
    active: true,
    reminders: planReminders(
      habits: habits.requireValue,
      completions: completions.requireValue,
      now: ref.read(clockProvider)(),
    ),
  );
});

/// Loaded and not loading again: a stale value is not good enough.
bool _isReady(AsyncValue<Object?> value) =>
    value.hasValue && !value.isLoading && !value.hasError;
