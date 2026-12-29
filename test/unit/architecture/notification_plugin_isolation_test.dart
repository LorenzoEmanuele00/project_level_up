import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The notification plugins are reached through one file only, so the rest of
/// the app depends on `NotificationGateway` and runs without them in tests.
const _allowed = 'lib/notifications/local_notification_gateway.dart';

final _pluginImport = RegExp(
  r'''(import|export)\s+['"]package:(flutter_local_notifications|timezone|app_settings)''',
);

void main() {
  test('detects an import of a notification plugin', () {
    expect(
      _pluginImport.hasMatch("import 'package:timezone/timezone.dart';"),
      isTrue,
    );
  });

  test('only the local gateway imports the notification plugins', () {
    final offenders = [
      for (final entity in Directory('lib').listSync(recursive: true))
        if (entity is File &&
            entity.path.endsWith('.dart') &&
            entity.path != _allowed &&
            _pluginImport.hasMatch(entity.readAsStringSync()))
          entity.path,
    ];

    expect(offenders, isEmpty);
    expect(File(_allowed).existsSync(), isTrue);
  });
}
