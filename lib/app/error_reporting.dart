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
        context: ErrorDescription('while running an uncaught task'),
      ),
    );
    // Handled: otherwise the engine prints the raw error.
    return true;
  };
}

/// [details] without its data. Our own reports are sanitized where they are
/// made; of the others the context and the collected information are dropped,
/// because they can describe widgets and their content.
FlutterErrorDetails _withoutData(FlutterErrorDetails details) {
  if (details.exception is SanitizedError) return details;
  return FlutterErrorDetails(
    exception: sanitizedError(details.exception),
    stack: details.stack,
    library: 'flutter framework',
    silent: details.silent,
  );
}
