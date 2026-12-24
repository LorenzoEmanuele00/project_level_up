import 'dart:ui';

import 'package:intl/intl.dart';

// Weekday names of the weekly charts. [locale] is explicit, never the device
// default.

/// "lun" in Italian, "Mon" in English.
String weekdayShort(DateTime day, Locale locale) =>
    DateFormat.E(locale.toString()).format(day);

/// "lunedì" in Italian, "Monday" in English.
String weekdayFull(DateTime day, Locale locale) =>
    DateFormat.EEEE(locale.toString()).format(day);
