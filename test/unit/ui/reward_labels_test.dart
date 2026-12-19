import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/l10n/app_localizations.dart';
import 'package:levelup/ui/l10n/reward_labels.dart';

void main() {
  final it = lookupAppLocalizations(const Locale('it'));
  final en = lookupAppLocalizations(const Locale('en'));

  test('names every rarity in Italian', () {
    expect(
      {for (final t in RewardTier.values) t: t.label(it)},
      {
        RewardTier.small: 'Piccola',
        RewardTier.medium: 'Media',
        RewardTier.large: 'Grande',
      },
    );
  });

  test('names every rarity in English', () {
    expect(
      {for (final t in RewardTier.values) t: t.label(en)},
      {
        RewardTier.small: 'Small',
        RewardTier.medium: 'Medium',
        RewardTier.large: 'Large',
      },
    );
  });
}
