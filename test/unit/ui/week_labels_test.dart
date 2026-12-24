import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:levelup/ui/l10n/week_labels.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(initializeDateFormatting);

  final monday = DateTime(2026, 12, 14);

  test('short and full weekday names follow the locale', () {
    expect(weekdayShort(monday, const Locale('it')), 'lun');
    expect(weekdayShort(monday, const Locale('en')), 'Mon');
    expect(weekdayFull(monday, const Locale('it')), 'lunedì');
    expect(weekdayFull(monday, const Locale('en')), 'Monday');
  });
}
