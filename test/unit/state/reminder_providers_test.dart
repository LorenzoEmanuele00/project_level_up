import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/data/in_memory_game_repository.dart';
import 'package:levelup/data/sanitized_error.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/notifications/notification_gateway.dart';
import 'package:levelup/state/game_providers.dart';
import 'package:levelup/state/reminder_providers.dart';

import '../../helpers/fake_notification_gateway.dart';

final _now = DateTime(2026, 12, 17, 7);

class _Repo extends InMemoryGameRepository {
  Object? saveError;
  Stream<List<Habit>>? habits;

  @override
  Future<void> updateReminderSettings({
    required bool enabled,
    required DateTime now,
  }) async {
    if (saveError case final error?) throw error;
    return super.updateReminderSettings(enabled: enabled, now: now);
  }

  @override
  Stream<List<Habit>> watchHabits({bool includeArchived = false}) =>
      habits ?? super.watchHabits(includeArchived: includeArchived);
}

Future<void> _pump() => pumpEventQueue();

void main() {
  late _Repo repo;
  late FakeNotificationGateway gateway;
  late ProviderContainer container;
  late List<FlutterErrorDetails> reported;

  setUp(() {
    repo = _Repo();
    gateway = FakeNotificationGateway();
    reported = [];
    final previous = FlutterError.onError;
    FlutterError.onError = reported.add;
    addTearDown(() => FlutterError.onError = previous);
    container = ProviderContainer(
      overrides: [
        gameRepositoryProvider.overrideWithValue(repo),
        notificationGatewayProvider.overrideWithValue(gateway),
        clockProvider.overrideWithValue(() => _now),
      ],
    );
    addTearDown(container.dispose);
  });

  Future<void> seed() async {
    final hero = await repo.createHero(
      avatarMode: AvatarMode.initial,
      accent: AccentKey.sage,
      theme: ThemeKey.light,
      now: DateTime(2026, 12, 1),
    );
    await repo.createHabit(
      heroId: hero.id,
      name: 'Read',
      icon: 'book',
      difficulty: Difficulty.easy,
      frequency: Frequency.daily,
      hue: HabitHue.teal,
      now: DateTime(2026, 12, 1),
    );
  }

  /// Keeps the plan alive, as the app does.
  void watchPlan() {
    final sub = container.listen(reminderPlanProvider, (_, _) {});
    addTearDown(sub.close);
  }

  Future<bool> setEnabled(bool enabled) =>
      container.read(reminderActionsProvider).setEnabled(enabled);

  test('the default gateway does nothing', () {
    final plain = ProviderContainer();
    addTearDown(plain.dispose);

    expect(
      plain.read(notificationGatewayProvider),
      isA<NoopNotificationGateway>(),
    );
  });

  test('the plan is unknown while the sources load', () async {
    await seed();
    watchPlan();

    expect(container.read(reminderPlanProvider), isNull);
  });

  test('plans nothing while the reminders are off', () async {
    await seed();
    gateway.granted = true;
    watchPlan();
    await _pump();

    expect(container.read(reminderPlanProvider)!.reminders, isEmpty);
    expect(gateway.requests, 0);
  });

  test('turning on saves the wish, asks and plans', () async {
    await seed();
    watchPlan();
    await _pump();

    expect(await setEnabled(true), isTrue);
    await _pump();

    expect(gateway.requests, 1);
    expect(
      await repo.watchReminderSettings().first,
      const ReminderSettings(enabled: true),
    );
    expect(container.read(reminderPlanProvider)!.reminders, hasLength(56));
  });

  test('a refused permission keeps the wish and plans nothing', () async {
    await seed();
    gateway.grantOnRequest = false;
    watchPlan();

    await setEnabled(true);
    await _pump();

    expect((await repo.watchReminderSettings().first).enabled, isTrue);
    expect(container.read(reminderPlanProvider)!.reminders, isEmpty);
  });

  test('a permission granted later starts the plan at a refresh', () async {
    await seed();
    gateway.grantOnRequest = false;
    watchPlan();
    await setEnabled(true);
    await _pump();

    gateway.granted = true;
    await container.read(notificationPermissionProvider.notifier).refresh();
    await _pump();

    expect(container.read(reminderPlanProvider)!.reminders, hasLength(56));
  });

  test('turning off empties the plan without asking', () async {
    await seed();
    watchPlan();
    await setEnabled(true);

    await setEnabled(false);
    await _pump();

    expect(gateway.requests, 1);
    expect(container.read(reminderPlanProvider)!.reminders, isEmpty);
  });

  test('says whether the reminders are on and allowed', () async {
    await seed();
    watchPlan();
    await _pump();
    expect(container.read(reminderPlanProvider)!.active, isFalse);

    await setEnabled(true);
    await _pump();

    expect(container.read(reminderPlanProvider)!.active, isTrue);
  });

  test('plans nothing without a hero', () async {
    gateway.granted = true;
    await repo.updateReminderSettings(enabled: true, now: _now);
    watchPlan();
    await _pump();

    expect(container.read(reminderPlanProvider)!.reminders, isEmpty);
  });

  test('the plan is unknown when the habits fail', () async {
    await seed();
    await repo.updateReminderSettings(enabled: true, now: _now);
    gateway.granted = true;
    repo.habits = Stream.error(StateError('broken'));
    watchPlan();
    await _pump();

    expect(container.read(reminderPlanProvider), isNull);
  });

  test('a failed save returns false and asks nothing', () async {
    repo.saveError = StateError('secret');

    expect(await setEnabled(true), isFalse);

    expect(gateway.requests, 0);
    expect(reported.single.exception, isA<SanitizedError>());
  });

  test('a failed request is reported', () async {
    gateway.requestError = StateError('secret');

    expect(await setEnabled(true), isTrue);

    expect(reported.single.exception, isA<SanitizedError>());
  });

  test('a failed permission read is reported and plans nothing new', () async {
    await seed();
    await repo.updateReminderSettings(enabled: true, now: _now);
    gateway.readPermissionError = StateError('secret');
    watchPlan();
    await _pump();

    expect(container.read(reminderPlanProvider), isNull);
    expect(reported.single.exception, isA<SanitizedError>());

    gateway
      ..readPermissionError = null
      ..granted = true;
    await container.read(notificationPermissionProvider.notifier).refresh();
    await _pump();

    expect(container.read(reminderPlanProvider)!.reminders, hasLength(56));
  });
}
