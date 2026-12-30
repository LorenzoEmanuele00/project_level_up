import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/l10n/app_localizations.dart';

void main() {
  final it = lookupAppLocalizations(const Locale('it'));
  final en = lookupAppLocalizations(const Locale('en'));

  test('the card button states the cost or what is missing', () {
    expect(it.rewardCardUnlock(25), 'Sblocca · 25 punti');
    expect(it.rewardCardLocked(15), 'Servono 15 punti');
    expect(en.rewardCardUnlock(25), 'Unlock · 25 points');
    expect(en.rewardCardLocked(15), 'Needs 15 points');
  });

  test('the cost paid and the redemption line', () {
    expect(it.redeemedRowCost(60), '−60');
    expect(it.redeemedRowMeta('28 giu', 4), '28 giu · Liv. 4');
    expect(en.redeemedRowMeta('Jun 28', 4), 'Jun 28 · Lvl 4');
  });

  test('the toast tells how many points are missing', () {
    expect(
      it.insufficientPointsBody(30),
      'Ti mancano ancora 30 punti. Completa qualche habit e sali di livello.',
    );
    expect(
      en.insufficientPointsBody(30),
      'You still need 30 points. Complete a few habits and level up.',
    );
  });

  test('large numbers use the locale grouping', () {
    expect(it.insufficientPointsBody(1200), contains('1.200'));
    expect(en.insufficientPointsBody(1200), contains('1,200'));
  });

  test('the unlocked overlay texts', () {
    expect(it.rewardUnlockedOverline, 'Reward sbloccata');
    expect(it.rewardUnlockedCta, 'Fantastico');
    expect(
      it.rewardUnlockedBody,
      'Te la sei guadagnata. Ora vai e goditela davvero.',
    );
    expect(en.rewardUnlockedCta, 'Awesome');
  });

  test('the shop empty states', () {
    expect(it.rewardShopEmptyTitle, 'Nessuna reward ancora');
    expect(it.rewardShopEmptyCta, 'Crea reward');
    expect(it.rewardShopUnlockedEmptyTitle, 'Nessuna reward sbloccata');
    expect(en.rewardShopEmptyCta, 'Create reward');
  });

  test('the reward form states the cost and the level ups of a rarity', () {
    expect(it.rewardFormTierCost(25), '25 punti');
    expect(en.rewardFormTierCost(25), '25 points');
    expect(
      it.rewardFormLevelsNote(5, 5),
      '≈ 5 level up per sbloccarla. Guadagni 5 punti a ogni livello.',
    );
    expect(
      en.rewardFormLevelsNote(12, 5),
      '≈ 12 level ups to unlock it. You earn 5 points at every level.',
    );
    expect(
      en.rewardFormLevelsNote(1, 10),
      '≈ 1 level up to unlock it. You earn 10 points at every level.',
    );
  });

  test('the reward form titles and the delete texts', () {
    expect(it.rewardFormTitleNew, 'Nuova reward');
    expect(it.rewardFormTitleEdit, 'Modifica reward');
    expect(en.rewardFormTitleEdit, 'Edit reward');
    expect(it.rewardFormDeleteTitle, 'Eliminare questa reward?');
    expect(en.rewardFormDeleteConfirm, 'Delete');
  });
}
