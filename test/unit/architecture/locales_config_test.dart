import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/enums.dart';

/// The languages the system settings offer for the app are the ones it has.
void main() {
  final codes = [for (final language in AppLanguage.values) language.name];

  test('Android lists every language', () {
    final config = File('android/app/src/main/res/xml/locales_config.xml')
        .readAsStringSync();
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();

    expect([
      for (final match in RegExp('android:name="(\\w+)"').allMatches(config))
        match[1],
    ], unorderedEquals(codes));
    expect(manifest, contains('android:localeConfig="@xml/locales_config"'));
  });

  test('iOS lists every language', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    final list = RegExp(
      r'<key>CFBundleLocalizations</key>\s*<array>(.*?)</array>',
      dotAll: true,
    ).firstMatch(plist)![1]!;

    expect([
      for (final match in RegExp(r'<string>(\w+)</string>').allMatches(list))
        match[1],
    ], unorderedEquals(codes));
  });
}
