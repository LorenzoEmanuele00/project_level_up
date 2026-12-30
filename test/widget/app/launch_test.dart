import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/app/launch.dart';
import 'package:levelup/app/startup_error_app.dart';
import 'package:levelup/data/sanitized_error.dart';
import 'package:material_ui/material_ui.dart';

const _secret = 'Ada Segreta';

/// Collects the reports instead of failing the test on them.
List<FlutterErrorDetails> _captureReports() {
  final reports = <FlutterErrorDetails>[];
  final previous = FlutterError.onError;
  FlutterError.onError = reports.add;
  addTearDown(() => FlutterError.onError = previous);
  return reports;
}

void main() {
  testWidgets('a successful start runs the app on its container', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    Widget? shown;

    await launchApp(start: () async => container, run: (app) => shown = app);

    expect(
      shown,
      isA<UncontrolledProviderScope>().having(
        (scope) => scope.container,
        'container',
        container,
      ),
    );
  });

  testWidgets('a failed start shows a message, not an empty app', (
    tester,
  ) async {
    final reports = _captureReports();
    Widget? shown;

    await launchApp(
      start: () async => throw StateError(_secret),
      run: (app) => shown = app,
    );
    FlutterError.onError = (details) => fail('$details');
    await tester.pumpWidget(shown!);
    await tester.pumpAndSettle();

    expect(find.byType(StartupErrorApp), findsOneWidget);
    expect(find.text("The app couldn't start"), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(reports.single.exception, isA<SanitizedError>());
    expect('${reports.single.exception}', isNot(contains(_secret)));
  });

  testWidgets('it speaks the language of the device', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('it')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    await tester.pumpWidget(StartupErrorApp(onRetry: () async {}));
    await tester.pumpAndSettle();

    expect(find.text("L'app non si è avviata"), findsOneWidget);
    expect(find.text('Riprova'), findsOneWidget);
  });

  testWidgets('retrying runs one attempt at a time and can fail again', (
    tester,
  ) async {
    var attempts = 0;
    var release = Completer<void>();
    await tester.pumpWidget(
      StartupErrorApp(
        onRetry: () {
          attempts++;
          return release.future;
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.tap(find.text('Try again'), warnIfMissed: false);
    expect(attempts, 1);

    release.complete();
    release = Completer<void>();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Try again'));
    expect(attempts, 2);
    release.complete();
  });

  testWidgets('a retry that succeeds replaces the error with the app', (
    tester,
  ) async {
    _captureReports();
    final container = ProviderContainer();
    addTearDown(container.dispose);
    var attempts = 0;
    final shown = <Widget>[];
    await launchApp(
      start: () async => ++attempts == 1 ? throw StateError('no') : container,
      run: shown.add,
    );
    FlutterError.onError = (details) => fail('$details');
    await tester.pumpWidget(shown.single);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(shown.last, isA<UncontrolledProviderScope>());
  });
}
