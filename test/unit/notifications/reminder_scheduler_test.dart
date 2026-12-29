import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/data/sanitized_error.dart';
import 'package:levelup/domain/reminder_plan.dart';
import 'package:levelup/notifications/notification_gateway.dart';
import 'package:levelup/notifications/reminder_scheduler.dart';

import '../../helpers/fake_notification_gateway.dart';

var _now = DateTime(2026, 12, 17, 7);

/// The id of the morning reminder of [n] days after 17 December.
int _id(int n) =>
    reminderIdOf(DateTime(2026, 12, 17 + n), ReminderSlot.morning);

ReminderNotification _note(int n, {String title = 'Title', DateTime? at}) =>
    ReminderNotification(
      id: _id(n),
      at: at ?? DateTime(2026, 12, 17 + n, 8),
      title: title,
      body: 'Body',
      channelName: 'Channel',
    );

void main() {
  late FakeNotificationGateway gateway;
  late ReminderScheduler scheduler;
  late List<FlutterErrorDetails> reported;

  setUp(() {
    _now = DateTime(2026, 12, 17, 7);
    gateway = FakeNotificationGateway();
    scheduler = ReminderScheduler(gateway, now: () => _now);
    reported = [];
    final previous = FlutterError.onError;
    FlutterError.onError = reported.add;
    addTearDown(() => FlutterError.onError = previous);
  });

  Future<void> sync(List<ReminderNotification> wanted, {bool active = true}) =>
      scheduler.sync(wanted, active: active);

  test('the first sync cancels what is obsolete and schedules all', () async {
    gateway.stale.add(PendingReminder(id: _id(9), title: 'Old', body: 'Old'));
    gateway.stale.add(
      PendingReminder(id: _id(1), title: 'Title', body: 'Body'),
    );

    await sync([_note(1), _note(2)]);

    expect(gateway.log, ['-${_id(9)}', '+${_id(1)}', '+${_id(2)}']);
  });

  test('later syncs apply only the difference', () async {
    await sync([_note(1), _note(2)]);
    gateway.log.clear();

    await sync([_note(2), _note(3)]);

    expect(gateway.log, ['-${_id(1)}', '+${_id(3)}']);
    expect(gateway.pendingReads, 1);
  });

  test('an unchanged plan touches nothing', () async {
    await sync([_note(1)]);
    gateway.log.clear();

    await sync([_note(1)]);

    expect(gateway.log, isEmpty);
  });

  test('a new text or time schedules the reminder again', () async {
    await sync([_note(1), _note(2)]);
    gateway.log.clear();

    await sync([
      _note(1, title: 'Titolo'),
      _note(2, at: DateTime(2026, 12, 19, 9)),
    ]);

    expect(gateway.log, ['+${_id(1)}', '+${_id(2)}']);
  });

  test('a past reminder is left alone while the reminders are on', () async {
    await sync([_note(0)]);
    gateway.log.clear();
    _now = DateTime(2026, 12, 17, 9);

    await sync([]);

    expect(gateway.log, isEmpty);
  });

  test('a cold start keeps a delayed reminder that is past', () async {
    final delayed = gateway.holdDelayed(
      DateTime(2026, 12, 17),
      ReminderSlot.morning,
    );
    _now = DateTime(2026, 12, 17, 8, 30);

    await sync([_note(1)]);
    await sync([]);

    expect(gateway.log, ['+${_id(1)}', '-${_id(1)}']);
    expect(gateway.stale.map((p) => p.id), [delayed]);
  });

  test('turning off cancels the past ones too', () async {
    final delayed = gateway.holdDelayed(
      DateTime(2026, 12, 17),
      ReminderSlot.morning,
    );
    _now = DateTime(2026, 12, 17, 8, 30);
    await sync([_note(1)]);
    gateway.log.clear();

    await sync([], active: false);

    expect(gateway.log, unorderedEquals(['-$delayed', '-${_id(1)}']));
  });

  test('a time already past is never handed to the system', () async {
    _now = DateTime(2026, 12, 18, 9);

    await sync([_note(1), _note(2)]);

    expect(gateway.log, ['+${_id(2)}']);
    expect(reported, isEmpty);
  });

  test('overlapping syncs run one at a time and the latest wins', () async {
    gateway.gate = Completer<void>();
    final first = sync([_note(1), _note(4)]);
    // The first run is now waiting inside the first schedule.
    await Future<void>.delayed(Duration.zero);
    final second = sync([_note(2)]);
    final third = sync([_note(3)]);
    gateway.gate!.complete();
    await Future.wait([first, second, third]);

    // 4 of the old plan is never scheduled and 2 never seen.
    expect(gateway.log, ['+${_id(1)}', '-${_id(1)}', '+${_id(3)}']);
    expect(gateway.scheduled.keys, [_id(3)]);
  });

  test('a failed schedule is reported without data and retried', () async {
    gateway.scheduleError = StateError('secret habit name');

    await sync([_note(1), _note(2)]);

    expect(reported, hasLength(2));
    expect(reported.first.exception, isA<SanitizedError>());
    expect('${reported.first.exception}', isNot(contains('secret')));

    gateway.scheduleError = null;
    await sync([_note(1), _note(2)]);

    expect(gateway.scheduled.keys, [_id(1), _id(2)]);
  });

  test('a failed cancel is retried', () async {
    await sync([_note(1)]);
    gateway.cancelError = StateError('no');

    await sync([]);
    expect(reported, hasLength(1));

    gateway.cancelError = null;
    await sync([]);

    expect(gateway.scheduled, isEmpty);
  });

  test('a failed read of the pending ones is retried whole', () async {
    gateway.pendingError = StateError('no');

    await sync([_note(1)]);

    expect(reported, hasLength(1));
    expect(gateway.log, isEmpty);

    gateway.pendingError = null;
    gateway.stale.add(PendingReminder(id: _id(9), title: 'Old', body: 'Old'));
    await sync([_note(1)]);

    expect(gateway.log, ['-${_id(9)}', '+${_id(1)}']);
  });

  test('a failed first cancel is retried by the next sync', () async {
    gateway.stale.add(PendingReminder(id: _id(9), title: 'Old', body: 'Old'));
    gateway.cancelError = StateError('no');

    await sync([_note(1)]);
    gateway.cancelError = null;
    await sync([_note(1)]);

    expect(gateway.log, ['+${_id(1)}', '-${_id(9)}']);
  });
}
