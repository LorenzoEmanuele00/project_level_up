import 'package:flutter/foundation.dart';
import 'package:levelup/data/sanitized_error.dart';
import 'package:levelup/domain/reminder_plan.dart';
import 'package:levelup/notifications/notification_gateway.dart';

/// Reports a failure of the notifications without any of its data.
void reportReminderError(Object error, StackTrace stackTrace, String doing) =>
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: sanitizedError(error),
        stack: stackTrace,
        library: 'reminders',
        context: ErrorDescription('while $doing'),
      ),
    );

/// Makes the schedule of the system match a plan.
///
/// The first sync reads what is pending, cancels what is not wanted and
/// schedules all the rest again (the time zone may have changed); it never
/// wipes everything first. The next ones apply only the difference. While the
/// reminders are active, one whose time is past is never cancelled: its
/// inexact alarm may still have to fire. Syncs run
/// one at a time and the latest plan wins. Failures are reported, never
/// thrown, and tried again by the next sync.
class ReminderScheduler {
  ReminderScheduler(this._gateway, {required this._now});

  final NotificationGateway _gateway;
  final DateTime Function() _now;

  /// What this process put (or found) in the system, by id; a null value is
  /// a pending notification found at the first sync and not cancelled yet.
  /// Null until that first sync read the pending ones.
  Map<int, ReminderNotification?>? _known;

  ({List<ReminderNotification> wanted, bool active})? _next;
  Future<void>? _running;

  /// [active] is whether the reminders are on and allowed; when they are not,
  /// everything is cancelled.
  Future<void> sync(List<ReminderNotification> wanted, {required bool active}) {
    _next = (wanted: List.unmodifiable(wanted), active: active);
    return _running ??= _drain().whenComplete(() => _running = null);
  }

  Future<void> _drain() async {
    for (var plan = _next; plan != null; plan = _next) {
      _next = null;
      await _apply(plan.wanted, active: plan.active);
    }
  }

  Future<void> _apply(
    List<ReminderNotification> wanted, {
    required bool active,
  }) async {
    var known = _known;
    if (known == null) {
      final pending = await _attempt('reading the pending', _gateway.pending);
      if (pending == null) return;
      known = _known = {for (final p in pending) p.id: null};
    }

    final ids = {for (final n in wanted) n.id};
    for (final id in known.keys.where((id) => !ids.contains(id)).toList()) {
      if (active && !reminderTimeOfId(id).isAfter(_now())) continue;
      if (await _succeeds('cancelling', () => _gateway.cancel(id))) {
        known.remove(id);
      }
    }
    for (final notification in wanted) {
      // A newer plan is waiting: it redoes the rest.
      if (_next != null) return;
      if (known[notification.id] == notification) continue;
      // Its time passed after the plan was made: the system would reject it.
      if (!notification.at.isAfter(_now())) continue;
      if (await _succeeds(
        'scheduling',
        () => _gateway.schedule(notification),
      )) {
        known[notification.id] = notification;
      }
    }
  }

  Future<bool> _succeeds(String doing, Future<void> Function() action) async =>
      await _attempt(doing, () async {
        await action();
        return true;
      }) ??
      false;

  Future<T?> _attempt<T>(String doing, Future<T> Function() action) async {
    try {
      return await action();
    } on Object catch (error, stackTrace) {
      reportReminderError(error, stackTrace, '$doing notifications');
      return null;
    }
  }
}
