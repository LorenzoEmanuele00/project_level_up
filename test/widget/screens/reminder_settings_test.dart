import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/data/in_memory_game_repository.dart';
import 'package:levelup/ui/molecules/info_note.dart';
import 'package:levelup/ui/molecules/settings_row.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app_fixture.dart';
import '../../helpers/fake_notification_gateway.dart';

class _FailingRepository extends InMemoryGameRepository {
  bool failing = true;

  @override
  Future<void> updateReminderSettings({
    required bool enabled,
    required DateTime now,
  }) async {
    if (failing) throw StateError('disk full');
    return super.updateReminderSettings(enabled: enabled, now: now);
  }
}

const _label = 'Notifiche promemoria';
const _denied =
    'Le notifiche di LevelUp sono bloccate. Attivale nelle impostazioni del '
    'telefono.';
const _openPhone = 'Apri le impostazioni del telefono';

Future<AppFixture> _open(
  WidgetTester tester,
  FakeNotificationGateway gateway, {
  InMemoryGameRepository? repository,
  Locale locale = const Locale('it'),
  bool enabled = false,
}) async {
  final f = AppFixture(tester, gateway: gateway, repository: repository);
  await f.seedHero();
  await f.addHabit('Read');
  if (enabled) {
    await tester.runAsync(
      () => f.repo.updateReminderSettings(enabled: true, now: fixtureNow),
    );
  }
  await f.pump(locale: locale);
  await tester.tap(
    find.bySemanticsLabel(RegExp('Apri il profilo|Open profile')),
  );
  await tester.pumpAndSettle();
  await tester.tap(
    find.bySemanticsLabel(RegExp('Apri le impostazioni|Open settings')),
  );
  await tester.pumpAndSettle();
  return f;
}

Finder _switchOf(String label) => find.descendant(
  of: find.widgetWithText(SettingsRow, label),
  matching: find.byType(Switch),
);

bool _isOn(WidgetTester tester, [String label = _label]) =>
    tester.widget<Switch>(_switchOf(label)).value;

Future<void> _flip(WidgetTester tester) async {
  await tester.tap(find.text(_label));
  await tester.pumpAndSettle();
}

Future<bool> _saved(WidgetTester tester, AppFixture f) async =>
    (await tester.runAsync(() => f.repo.watchReminderSettings().first))!
        .enabled;

void main() {
  testWidgets('off by default, with the times', (tester) async {
    final gateway = FakeNotificationGateway();
    await _open(tester, gateway);

    expect(_isOn(tester), isFalse);
    expect(find.text('08:00, 20:00'), findsOneWidget);
    expect(find.byType(InfoNote), findsNothing);
    expect(gateway.requests, 0);
  });

  testWidgets('turning on asks, saves and schedules', (tester) async {
    final gateway = FakeNotificationGateway();
    final f = await _open(tester, gateway);

    await _flip(tester);

    expect(_isOn(tester), isTrue);
    expect(gateway.requests, 1);
    expect(await _saved(tester, f), isTrue);
    expect(gateway.scheduled, isNotEmpty);
    expect(find.byType(InfoNote), findsNothing);
  });

  testWidgets('turning off saves and cancels', (tester) async {
    final gateway = FakeNotificationGateway()..granted = true;
    final f = await _open(tester, gateway, enabled: true);
    expect(_isOn(tester), isTrue);

    await _flip(tester);

    expect(_isOn(tester), isFalse);
    expect(await _saved(tester, f), isFalse);
    expect(gateway.scheduled, isEmpty);
    expect(gateway.requests, 0);
  });

  testWidgets('a refusal shows the switch off and how to fix it', (
    tester,
  ) async {
    final gateway = FakeNotificationGateway()..grantOnRequest = false;
    final f = await _open(tester, gateway);

    await _flip(tester);

    expect(_isOn(tester), isFalse);
    expect(await _saved(tester, f), isTrue);
    expect(find.text(_denied), findsOneWidget);

    await tester.tap(find.text(_openPhone));
    await tester.pumpAndSettle();

    expect(gateway.settingsOpened, 1);
  });

  testWidgets('a blocked wish can be withdrawn', (tester) async {
    final gateway = FakeNotificationGateway()..grantOnRequest = false;
    final f = await _open(tester, gateway);
    await _flip(tester);

    await tester.tap(find.text('Disattiva i promemoria'));
    await tester.pumpAndSettle();

    expect(await _saved(tester, f), isFalse);
    expect(find.text(_denied), findsNothing);
    expect(find.text('Disattiva i promemoria'), findsNothing);
    expect(gateway.requests, 1);
  });

  for (final refused in [true, false]) {
    final note = refused ? 'denial' : 'save failure';

    testWidgets('the $note note is announced', (tester) async {
      final previous = FlutterError.onError;
      FlutterError.onError = (_) {};
      final text = refused
          ? _denied
          : 'Non è stato possibile salvare. Riprova.';
      await _open(
        tester,
        FakeNotificationGateway()..grantOnRequest = false,
        repository: refused ? null : _FailingRepository(),
      );
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(supportsAnnounce: true);
      await tester.pump();
      tester.takeAnnouncements();

      await _flip(tester);
      FlutterError.onError = previous;

      expect(tester.takeAnnouncements().map((a) => a.message), [text]);
    });

    testWidgets('the $note note is a live region without announcements', (
      tester,
    ) async {
      final previous = FlutterError.onError;
      FlutterError.onError = (_) {};
      final handle = tester.ensureSemantics();
      final text = refused
          ? _denied
          : 'Non è stato possibile salvare. Riprova.';
      await _open(
        tester,
        FakeNotificationGateway()..grantOnRequest = false,
        repository: refused ? null : _FailingRepository(),
      );

      await _flip(tester);
      FlutterError.onError = previous;

      expect(
        tester.getSemantics(find.text(text)),
        matchesSemantics(label: text, isLiveRegion: true),
      );
      handle.dispose();
    });
  }

  for (final answer in [true, false]) {
    final outcome = answer ? 'granted' : 'refused';

    testWidgets('nothing says blocked until the dialog is $outcome', (
      tester,
    ) async {
      final gateway = FakeNotificationGateway()
        ..grantOnRequest = answer
        ..requestGate = Completer<void>();
      await _open(tester, gateway);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(supportsAnnounce: true);
      await tester.pump();
      tester.takeAnnouncements();

      await _flip(tester);

      expect(gateway.requests, 1);
      expect(find.text(_denied), findsNothing);
      expect(find.text(_openPhone), findsNothing);
      expect(find.text('Disattiva i promemoria'), findsNothing);
      expect(tester.takeAnnouncements(), isEmpty);

      gateway.requestGate!.complete();
      await tester.pumpAndSettle();

      expect(_isOn(tester), answer);
      expect(find.text(_denied), answer ? findsNothing : findsOneWidget);
      expect(tester.takeAnnouncements(), hasLength(answer ? 0 : 1));
    });
  }

  testWidgets('a resume overtaking the answer does not flash blocked', (
    tester,
  ) async {
    final gateway = FakeNotificationGateway()..requestGate = Completer<void>();
    await _open(tester, gateway);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(supportsAnnounce: true);
    await tester.pump();
    tester.takeAnnouncements();
    await _flip(tester);

    // The dialog closes: the request reads the permission, and the resume
    // starts a newer read before that one is back.
    final first = gateway.readGate = Completer<void>();
    gateway.requestGate!.complete();
    await tester.pump();
    final second = gateway.readGate = Completer<void>();
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
    first.complete();
    await tester.pumpAndSettle();

    expect(find.text(_denied), findsNothing);
    expect(tester.takeAnnouncements(), isEmpty);

    second.complete();
    await tester.pumpAndSettle();

    expect(_isOn(tester), isTrue);
    expect(find.text(_denied), findsNothing);
  });

  testWidgets('allowed in the system settings: on when coming back', (
    tester,
  ) async {
    final gateway = FakeNotificationGateway()..grantOnRequest = false;
    await _open(tester, gateway);
    await _flip(tester);

    gateway.granted = true;
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();

    expect(_isOn(tester), isTrue);
    expect(find.text(_denied), findsNothing);
    expect(gateway.scheduled, isNotEmpty);
  });

  testWidgets('a failed save says so and stays off', (tester) async {
    final previous = FlutterError.onError;
    FlutterError.onError = (_) {};
    final gateway = FakeNotificationGateway();
    final repository = _FailingRepository();
    await _open(tester, gateway, repository: repository);

    await _flip(tester);
    FlutterError.onError = previous;

    expect(_isOn(tester), isFalse);
    expect(
      find.text('Non è stato possibile salvare. Riprova.'),
      findsOneWidget,
    );
    expect(gateway.requests, 0);

    repository.failing = false;
    await _flip(tester);

    expect(_isOn(tester), isTrue);
    expect(find.text('Non è stato possibile salvare. Riprova.'), findsNothing);
  });

  testWidgets('speaks English', (tester) async {
    final gateway = FakeNotificationGateway()..grantOnRequest = false;
    await _open(tester, gateway, locale: const Locale('en'));

    await tester.tap(find.text('Reminders'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'LevelUp notifications are blocked. Turn them on in your phone '
        'settings.',
      ),
      findsOneWidget,
    );
    expect(find.text('Open phone settings'), findsOneWidget);
    expect(find.text('Turn off reminders'), findsOneWidget);
  });
}
