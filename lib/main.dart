import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/app/app.dart';
import 'package:levelup/app/bootstrap.dart';
import 'package:levelup/app/error_reporting.dart';
import 'package:levelup/notifications/local_notification_gateway.dart';
import 'package:levelup/state/reminder_providers.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  installErrorReporting();
  final container = await createAppContainer(
    overrides: [
      notificationGatewayProvider.overrideWithValue(LocalNotificationGateway()),
    ],
  );
  runApp(
    UncontrolledProviderScope(container: container, child: const LevelUpApp()),
  );
}
