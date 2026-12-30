import 'package:flutter/foundation.dart';
import 'package:levelup/data/sanitized_error.dart';

/// Keeps the user's data out of the logs for the errors that no code of ours
/// catches: the ones Flutter catches on its own (build, layout, gestures) and
/// the uncaught asynchronous ones, providers included.
///
/// In debug ([sanitize] false) they are left complete: the log stays on the
/// developer's machine, and it is needed to understand the error.
void installErrorReporting({bool sanitize = !kDebugMode}) {
  if (!sanitize) return;
  FlutterError.onError = (details) {
    // Without the reset, after the first error only a summary is printed.
    FlutterError.resetErrorCount();
    FlutterError.presentError(_withoutData(details));
  };
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: sanitizedError(error),
        stack: stackTrace,
        library: 'platform dispatcher',
      ),
    );
    // Handled: otherwise the engine prints the raw error.
    return true;
  };
}

/// [details] without its data, whoever made the report: of it only the type
/// of the error, the stack and the library are kept. The context and the
/// collected information can describe widgets and their content, even when the
/// exception is already sanitized.
FlutterErrorDetails _withoutData(FlutterErrorDetails details) =>
    FlutterErrorDetails(
      exception: sanitizedError(details.exception),
      stack: details.stack,
      library: details.library,
      silent: details.silent,
    );
