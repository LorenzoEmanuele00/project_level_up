import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/medals.dart';
import 'package:levelup/l10n/app_localizations.dart';
import 'package:levelup/ui/l10n/medal_labels.dart';

void main() {
  final it = lookupAppLocalizations(const Locale('it'));
  final en = lookupAppLocalizations(const Locale('en'));

  test('names every tier in Italian and English', () {
    expect(
      {for (final t in MedalTier.values) t: t.label(it)},
      {
        MedalTier.bronze: 'Bronzo',
        MedalTier.silver: 'Argento',
        MedalTier.gold: 'Oro',
      },
    );
    expect(
      {for (final t in MedalTier.values) t: t.label(en)},
      {
        MedalTier.bronze: 'Bronze',
        MedalTier.silver: 'Silver',
        MedalTier.gold: 'Gold',
      },
    );
  });

  test('names every track in Italian and English', () {
    expect(
      [for (final t in MedalTrack.values) t.label(it)],
      ['Streak', 'Completamenti', 'Livello', 'Ricompense'],
    );
    expect(
      [for (final t in MedalTrack.values) t.label(en)],
      ['Streak', 'Completions', 'Level', 'Rewards'],
    );
  });

  test('every track names its icon', () {
    expect(
      [for (final t in MedalTrack.values) t.iconKey],
      ['flame', 'check', 'flash', 'gift'],
    );
  });

  test('formats the value with its unit and plural', () {
    expect(MedalTrack.streak.valueLabel(it, 12), '12 giorni');
    expect(MedalTrack.streak.valueLabel(it, 1), '1 giorno');
    expect(MedalTrack.total.valueLabel(it, 30), '30 totali');
    expect(MedalTrack.level.valueLabel(it, 31), 'Liv. 31');
    expect(MedalTrack.reward.valueLabel(it, 1), '1 riscattata');
    expect(MedalTrack.level.valueLabel(en, 31), 'Lvl 31');
    expect(MedalTrack.reward.valueLabel(en, 5), '5 redeemed');
  });

  test('formats what is missing to the next tier', () {
    expect(MedalTrack.streak.remainingLabel(it, 38), 'Mancano 38 giorni');
    expect(MedalTrack.streak.remainingLabel(it, 1), 'Manca 1 giorno');
    expect(MedalTrack.total.remainingLabel(it, 70), 'Mancano 70 completamenti');
    expect(MedalTrack.level.remainingLabel(it, 2), 'Mancano 2 livelli');
    expect(MedalTrack.reward.remainingLabel(it, 4), 'Mancano 4 riscatti');
    expect(MedalTrack.streak.remainingLabel(en, 38), '38 days to go');
  });
}
