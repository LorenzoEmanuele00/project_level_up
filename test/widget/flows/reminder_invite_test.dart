import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/ui/screens/home_screen.dart';

import '../../helpers/app_fixture.dart';
import '../../helpers/fake_notification_gateway.dart';

const _question = 'Vuoi un promemoria mattina e sera?';

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

/// Registers with the default choices, up to the onboarding.
Future<AppFixture> _register(
  WidgetTester tester,
  FakeNotificationGateway gateway, {
  Locale locale = const Locale('it'),
}) async {
  final f = AppFixture(tester, gateway: gateway);
  await f.pump(locale: locale);
  final next = locale.languageCode == 'it' ? 'Avanti' : 'Next';
  for (var i = 0; i < 3; i++) {
    await _tap(tester, next);
  }
  await _tap(
    tester,
    locale.languageCode == 'it' ? 'Quasi fatto' : 'Almost done',
  );
  await _tap(
    tester,
    locale.languageCode == 'it' ? 'Salta per ora' : 'Skip for now',
  );
  return f;
}

Future<bool> _wanted(WidgetTester tester, AppFixture f) async =>
    (await tester.runAsync(() => f.repo.watchReminderSettings().first))!
        .enabled;

void main() {
  testWidgets('not shown while the onboarding is open', (tester) async {
    await _register(tester, FakeNotificationGateway());

    expect(find.text(_question), findsNothing);
  });

  testWidgets('shown when the onboarding is skipped', (tester) async {
    final gateway = FakeNotificationGateway();
    await _register(tester, gateway);

    await _tap(tester, 'Salta');

    expect(find.text(_question), findsOneWidget);
    expect(gateway.requests, 0);
  });

  testWidgets('shown when the onboarding is completed', (tester) async {
    await _register(tester, FakeNotificationGateway());
    for (var i = 0; i < 3; i++) {
      await _tap(tester, 'Avanti');
    }

    await _tap(tester, 'Inizia ora');

    expect(find.text(_question), findsOneWidget);
  });

  testWidgets('Non ora asks nothing and does not come back', (tester) async {
    final gateway = FakeNotificationGateway();
    final f = await _register(tester, gateway);
    await _tap(tester, 'Salta');

    await _tap(tester, 'Non ora');

    expect(find.text(_question), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(gateway.requests, 0);
    expect(await _wanted(tester, f), isFalse);
  });

  testWidgets('a tap outside is Non ora', (tester) async {
    final gateway = FakeNotificationGateway();
    final f = await _register(tester, gateway);
    await _tap(tester, 'Salta');

    await tester.tapAt(const Offset(2, 2));
    await tester.pumpAndSettle();

    expect(find.text(_question), findsNothing);
    expect(gateway.requests, 0);
    expect(await _wanted(tester, f), isFalse);
  });

  testWidgets('Attiva asks for the permission and schedules', (tester) async {
    final gateway = FakeNotificationGateway();
    final f = await _register(tester, gateway);
    await _tap(tester, 'Salta');

    await _tap(tester, 'Attiva');

    expect(find.text(_question), findsNothing);
    expect(gateway.requests, 1);
    expect(await _wanted(tester, f), isTrue);
    expect(gateway.scheduled, isNotEmpty);
  });

  testWidgets('the dialog is announced as a route, titled by a header', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _register(tester, FakeNotificationGateway());
    await _tap(tester, 'Salta');

    expect(
      tester.getSemantics(find.text(_question)),
      matchesSemantics(label: _question, isHeader: true, namesRoute: true),
    );
    expect(
      find.ancestor(
        of: find.text(_question),
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && (w.properties.scopesRoute ?? false),
        ),
      ),
      findsWidgets,
    );
    handle.dispose();
  });

  testWidgets('nothing says blocked while Attiva waits for the answer', (
    tester,
  ) async {
    final gateway = FakeNotificationGateway()
      ..grantOnRequest = false
      ..requestGate = Completer<void>();
    final f = await _register(tester, gateway);
    await _tap(tester, 'Salta');
    await _tap(tester, 'Attiva');
    expect(await _wanted(tester, f), isTrue);

    await tester.tap(find.bySemanticsLabel(RegExp('Apri il profilo')));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(RegExp('Apri le impostazioni')));
    await tester.pumpAndSettle();

    expect(find.text('Notifiche promemoria'), findsOneWidget);
    expect(find.text('Disattiva i promemoria'), findsNothing);

    gateway.requestGate!.complete();
    await tester.pumpAndSettle();

    expect(find.text('Disattiva i promemoria'), findsOneWidget);
  });

  testWidgets('speaks English', (tester) async {
    await _register(
      tester,
      FakeNotificationGateway(),
      locale: const Locale('en'),
    );

    await _tap(tester, 'Skip');

    expect(
      find.text('Would you like a morning and evening reminder?'),
      findsOneWidget,
    );
    expect(find.text('Turn on'), findsOneWidget);
    expect(find.text('Not now'), findsOneWidget);
  });
}
