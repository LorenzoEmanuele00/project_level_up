import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/l10n/app_localizations.dart';
import 'package:levelup/ui/l10n/hero_class_labels.dart';

void main() {
  List<(String, String)> texts(String language) {
    final l10n = lookupAppLocalizations(Locale(language));
    return [for (final c in HeroClass.values) (c.label(l10n), c.tagline(l10n))];
  }

  test('names and describes every class in Italian', () {
    expect(texts('it'), [
      ('Guerriero', 'Forza & fitness'),
      ('Studioso', 'Mente & apprendimento'),
      ('Monaco', 'Equilibrio & mindfulness'),
      ('Creatore', 'Creatività & progetti'),
      ('Esploratore', 'Energia & avventura'),
    ]);
  });

  test('names and describes every class in English', () {
    expect(texts('en'), [
      ('Warrior', 'Strength & fitness'),
      ('Scholar', 'Mind & learning'),
      ('Monk', 'Balance & mindfulness'),
      ('Creator', 'Creativity & projects'),
      ('Explorer', 'Energy & adventure'),
    ]);
  });
}
