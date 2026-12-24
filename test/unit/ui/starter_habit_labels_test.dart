import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/starter_habits.dart';
import 'package:levelup/l10n/app_localizations.dart';
import 'package:levelup/ui/l10n/starter_habit_labels.dart';

void main() {
  List<String> names(String language) => [
    for (final habit in StarterHabit.values)
      habit.label(lookupAppLocalizations(Locale(language))),
  ];

  test('names every starter habit in Italian', () {
    expect(names('it'), [
      'Allenamento',
      'Lettura 20 min',
      'Meditazione',
      'Progetto creativo',
      'Corsa',
      'Bere acqua',
      'Studio 30 min',
      'Dormire presto',
    ]);
  });

  test('names every starter habit in English', () {
    expect(names('en'), [
      'Workout',
      'Read 20 min',
      'Meditation',
      'Creative project',
      'Running',
      'Drink water',
      'Study 30 min',
      'Sleep early',
    ]);
  });
}
