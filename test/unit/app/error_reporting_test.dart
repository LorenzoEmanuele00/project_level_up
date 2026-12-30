import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/app/error_reporting.dart';
import 'package:levelup/data/sanitized_error.dart';

const _secret = 'Ada Segreta';

/// Installs the handlers and returns what would be printed, restoring the
/// global hooks afterwards.
List<FlutterErrorDetails> _install({bool? sanitize}) {
  final printed = <FlutterErrorDetails>[];
  final onError = FlutterError.onError;
  final present = FlutterError.presentError;
  final dispatcher = PlatformDispatcher.instance.onError;
  addTearDown(() {
    FlutterError.onError = onError;
    FlutterError.presentError = present;
    PlatformDispatcher.instance.onError = dispatcher;
  });
  FlutterError.onError = printed.add;
  FlutterError.presentError = printed.add;
  PlatformDispatcher.instance.onError = null;
  sanitize == null
      ? installErrorReporting()
      : installErrorReporting(sanitize: sanitize);
  return printed;
}

String _everyPart(FlutterErrorDetails details) => [
  details.exception,
  details.context,
  details.library,
  ...?details.informationCollector?.call(),
].join('\n');

void main() {
  test('a framework error is printed without its data', () {
    final printed = _install(sanitize: true);
    final stack = StackTrace.current;

    FlutterError.reportError(
      FlutterErrorDetails(
        exception: const FormatException(_secret),
        stack: stack,
        context: ErrorDescription('while building $_secret'),
        informationCollector: () => [ErrorDescription(_secret)],
      ),
    );

    final details = printed.single;
    expect(_everyPart(details), isNot(contains(_secret)));
    expect('${details.exception}', contains('FormatException'));
    expect(details.stack, stack);
  });

  test('a sanitized exception does not make the rest of a report safe', () {
    final printed = _install(sanitize: true);
    final exception = sanitizedError(StateError(_secret));

    FlutterError.reportError(
      FlutterErrorDetails(
        exception: exception,
        library: 'app bootstrap',
        context: ErrorDescription('while saving $_secret'),
        informationCollector: () => [ErrorDescription(_secret)],
      ),
    );

    final details = printed.single;
    expect(_everyPart(details), isNot(contains(_secret)));
    expect(details.exception, same(exception));
    expect(details.library, 'app bootstrap');
  });

  test('an uncaught error is reported without its data and handled', () {
    final printed = _install(sanitize: true);

    final handled = PlatformDispatcher.instance.onError!(
      StateError(_secret),
      StackTrace.current,
    );

    expect(handled, isTrue, reason: 'the engine must not print it raw');
    expect(_everyPart(printed.single), isNot(contains(_secret)));
    expect('${printed.single.exception}', contains('StateError'));
  });

  test('in debug the errors are left complete', () {
    final printed = _install(sanitize: false);

    FlutterError.reportError(
      const FlutterErrorDetails(exception: FormatException(_secret)),
    );

    expect('${printed.single.exception}', contains(_secret));
    expect(PlatformDispatcher.instance.onError, isNull);
  });

  test('by default a debug build keeps the errors complete', () {
    final printed = _install();

    FlutterError.reportError(
      const FlutterErrorDetails(exception: FormatException(_secret)),
    );

    expect('${printed.single.exception}', contains(_secret));
    expect(PlatformDispatcher.instance.onError, isNull);
  });

  test('every error keeps its stack trace, not only the first', () {
    _install(sanitize: true);
    FlutterError.presentError = FlutterError.dumpErrorToConsole;
    final log = <String?>[];
    final previous = debugPrint;
    debugPrint = (message, {wrapWidth}) => log.add(message);
    addTearDown(() => debugPrint = previous);

    for (var i = 0; i < 2; i++) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: StateError(_secret),
          stack: StackTrace.fromString('#0 marker_$i (file.dart:1:1)'),
        ),
      );
    }

    expect(log.join('\n'), allOf(contains('marker_0'), contains('marker_1')));
  });

  test('an error nobody handles in a provider reaches the zone', () async {
    final uncaught = <Object>[];
    final failing = Provider<int>((ref) => throw StateError('broken'));

    runZonedGuarded(() {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.listen(failing, (_, _) {}, fireImmediately: true);
    }, (error, _) => uncaught.add(error));
    await Future<void>.delayed(Duration.zero);

    expect(uncaught, isNotEmpty);
  });

  test('the handlers are installed before anything can fail', () {
    final main = File('lib/main.dart').readAsStringSync();

    final installed = main.indexOf(
      RegExp(r'^\s*installErrorReporting\(\);', multiLine: true),
    );

    expect(installed, isNonNegative);
    expect(installed, lessThan(main.indexOf('createAppContainer(')));
  });
}
