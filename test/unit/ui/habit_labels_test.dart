import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/l10n/app_localizations.dart';
import 'package:levelup/ui/l10n/habit_labels.dart';

void main() {
  final it = lookupAppLocalizations(const Locale('it'));
  final en = lookupAppLocalizations(const Locale('en'));

  group('Frequency.label', () {
    test('names every frequency in Italian', () {
      expect(
        {for (final f in Frequency.values) f: f.label(it)},
        {
          Frequency.daily: 'Ogni giorno',
          Frequency.x5: '5x/sett',
          Frequency.x3: '3x/sett',
          Frequency.x2: '2x/sett',
        },
      );
    });

    test('names every frequency in English', () {
      expect(
        {for (final f in Frequency.values) f: f.label(en)},
        {
          Frequency.daily: 'Every day',
          Frequency.x5: '5x/wk',
          Frequency.x3: '3x/wk',
          Frequency.x2: '2x/wk',
        },
      );
    });
  });

  group('Difficulty.label', () {
    test('names every difficulty in Italian', () {
      expect(
        {for (final d in Difficulty.values) d: d.label(it)},
        {
          Difficulty.easy: 'Facile',
          Difficulty.medium: 'Media',
          Difficulty.hard: 'Difficile',
        },
      );
    });

    test('names every difficulty in English', () {
      expect(
        {for (final d in Difficulty.values) d: d.label(en)},
        {
          Difficulty.easy: 'Easy',
          Difficulty.medium: 'Medium',
          Difficulty.hard: 'Hard',
        },
      );
    });
  });

  test('habitDetailSubtitle joins frequency and difficulty', () {
    expect(
      it.habitDetailSubtitle('3x/sett', 'Difficile'),
      '3x/sett · Difficile',
    );
    expect(en.habitDetailSubtitle('3x/wk', 'Hard'), '3x/wk · Hard');
  });
}
