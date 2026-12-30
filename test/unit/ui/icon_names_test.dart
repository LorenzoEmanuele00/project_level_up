import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/l10n/app_localizations.dart';
import 'package:levelup/theme/icons.dart';
import 'package:material_ui/material_ui.dart' show Locale;

void main() {
  for (final language in ['it', 'en']) {
    test('every icon of the picker has its own name ($language)', () {
      final l10n = lookupAppLocalizations(Locale(language));
      final names = AppIcons.picker.map(l10n.iconName).toList();
      final fallback = l10n.iconName('unknown');

      expect(names, isNot(contains(fallback)));
      expect(names.toSet(), hasLength(AppIcons.picker.length));
    });
  }
}
