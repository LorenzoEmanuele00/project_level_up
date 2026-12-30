import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:levelup/ui/l10n/reminder_labels.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  for (final locale in ['it', 'en']) {
    test('the times shown are those of the slots ($locale)', () {
      expect(reminderTimes(locale), '08:00, 20:00');
    });
  }
}
