import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/l10n/app_localizations.dart';
import 'package:levelup/ui/l10n/accent_labels.dart';

void main() {
  final it = lookupAppLocalizations(const Locale('it'));
  final en = lookupAppLocalizations(const Locale('en'));

  test('names every accent in Italian', () {
    expect(
      [for (final a in AccentKey.values) a.label(it)],
      ['Terra', 'Ambra', 'Salvia', 'Ardesia', 'Rosa'],
    );
  });

  test('names every accent in English', () {
    expect(
      [for (final a in AccentKey.values) a.label(en)],
      ['Terracotta', 'Amber', 'Sage', 'Slate', 'Rose'],
    );
  });
}
