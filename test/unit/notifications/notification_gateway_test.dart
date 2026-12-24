import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/notifications/notification_gateway.dart';

void main() {
  test('the no-op gateway does nothing and grants nothing', () async {
    const gateway = NoopNotificationGateway();

    await gateway.schedule(
      ReminderNotification(
        id: 1,
        at: DateTime(2030),
        title: 't',
        body: 'b',
        channelName: 'c',
      ),
    );
    await gateway.cancel(1);
    await gateway.openSettings();

    expect(await gateway.isPermissionGranted(), isFalse);
    expect(await gateway.requestPermission(), isFalse);
    expect(await gateway.pending(), isEmpty);
    expect(await gateway.taps.isEmpty, isTrue);
  });
}
