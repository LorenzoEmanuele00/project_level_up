import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/reminder_plan.dart';
import 'package:levelup/l10n/app_localizations.dart';
import 'package:levelup/ui/l10n/reminder_labels.dart';

void main() {
  test('every slot has its own title and body in every language', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(Locale(locale.languageCode));
      final titles = {for (final s in ReminderSlot.values) s.title(l10n)};
      final bodies = {for (final s in ReminderSlot.values) s.body(l10n)};

      expect(titles, hasLength(ReminderSlot.values.length));
      expect(bodies, hasLength(ReminderSlot.values.length));
      expect([...titles, ...bodies], everyElement(isNotEmpty));
    }
  });

  test('uses the agreed Italian and English texts', () {
    final it = lookupAppLocalizations(const Locale('it'));
    final en = lookupAppLocalizations(const Locale('en'));

    expect(ReminderSlot.morning.title(it), 'La missione di oggi ti aspetta');
    expect(ReminderSlot.evening.title(en), 'Today’s mission is still open');
  });
}
