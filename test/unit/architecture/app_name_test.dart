import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The name under the icon on the phone is the brand.
void main() {
  const name = 'LevelUp';

  test('iOS shows the brand name', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();

    expect(
      plist,
      matches(
        RegExp('<key>CFBundleDisplayName</key>\\s*<string>$name</string>'),
      ),
    );
  });

  test('Android shows the brand name', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();

    expect(manifest, contains('android:label="$name"'));
  });
}
