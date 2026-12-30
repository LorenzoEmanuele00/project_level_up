import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/app/app.dart';
import 'package:levelup/app/startup_error_app.dart';
import 'package:levelup/data/sanitized_error.dart';
import 'package:material_ui/material_ui.dart';

/// Runs the app on the container made by [start]. When that fails (the
/// database does not open, a migration fails) an error screen is run instead,
/// which tries again. Nothing is deleted. [run] is `runApp`.
Future<void> launchApp({
  required Future<ProviderContainer> Function() start,
  required void Function(Widget app) run,
}) async {
  final ProviderContainer container;
  try {
    container = await start();
  } catch (error, stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: sanitizedError(error),
        stack: stackTrace,
        library: 'app launch',
        context: ErrorDescription('while starting the app'),
      ),
    );
    run(
      StartupErrorApp(
        onRetry: () => launchApp(start: start, run: run),
      ),
    );
    return;
  }
  run(
    UncontrolledProviderScope(container: container, child: const LevelUpApp()),
  );
}
