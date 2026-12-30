// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'LevelUp';

  @override
  String habitExpGain(int exp) {
    final intl.NumberFormat expNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String expString = expNumberFormat.format(exp);

    return '+$expString EXP';
  }

  @override
  String habitCheckComplete(String name) {
    return 'Complete $name';
  }

  @override
  String habitCheckDone(String name) {
    return '$name completed';
  }

  @override
  String homeGreetingMorning(String name) {
    return 'Good morning, $name';
  }

  @override
  String homeGreetingAfternoon(String name) {
    return 'Good afternoon, $name';
  }

  @override
  String homeGreetingEvening(String name) {
    return 'Good evening, $name';
  }

  @override
  String get heroFallbackName => 'Hero';

  @override
  String heroMissionProgress(int done, int due, int exp) {
    final intl.NumberFormat expNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String expString = expNumberFormat.format(exp);

    return '$done/$due completed · +$expString EXP left';
  }

  @override
  String get statDone => 'Done';

  @override
  String get statExp => 'EXP';

  @override
  String get statStreak => 'Streak';

  @override
  String get statLevel => 'Level';

  @override
  String get homeTodayTitle => 'Today';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeAllDone => 'All done for today';

  @override
  String get homeLoadError => 'Couldn\'t load your habits';

  @override
  String get homeOpenProfile => 'Open profile';

  @override
  String homeOpenRewards(int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return 'Reward points: $pointsString. Open the reward shop';
  }

  @override
  String get homeOpenMission => 'Open today\'s mission';

  @override
  String get sheetClose => 'Close';

  @override
  String get missionTitle => 'Today\'s mission';

  @override
  String missionRingCount(int done, int due) {
    final intl.NumberFormat doneNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String doneString = doneNumberFormat.format(done);
    final intl.NumberFormat dueNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String dueString = dueNumberFormat.format(due);

    return '$doneString of $dueString';
  }

  @override
  String get missionCompleted => 'Mission complete';

  @override
  String get missionLoadError => 'Couldn\'t load your stats';

  @override
  String get missionStatExpToday => 'EXP today';

  @override
  String get missionStatBestStreak => 'Longest streak';

  @override
  String get missionStatLast7Days => 'Done in 7 days';

  @override
  String get missionStatWeeklyRate => 'Weekly rate';

  @override
  String get missionChartCompletions => 'Done this week';

  @override
  String get missionChartExp => 'EXP this week';

  @override
  String get missionConsistencyTitle => 'Consistency by habit';

  @override
  String get missionConsistencyDoneToday => 'Done today';

  @override
  String get overlayExpTitle => 'Habit completed';

  @override
  String overlayExpProgress(int level, int exp, int total) {
    final intl.NumberFormat expNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String expString = expNumberFormat.format(exp);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'Level $level · $expString/$totalString EXP';
  }

  @override
  String get overlayContinue => 'Continue';

  @override
  String get overlayDismiss => 'Close';

  @override
  String get overlayLevelUpOverline => 'Level Up';

  @override
  String get overlayLevelLabel => 'Level';

  @override
  String get overlayLevelUpTitle => 'You levelled up!';

  @override
  String overlayLevelUpPoints(int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return '+$pointsString Reward Points';
  }

  @override
  String overlayLevelUpBalance(int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return 'You now have $pointsString points. Spend them to unlock the rewards you earned.';
  }

  @override
  String get overlayGoToRewards => 'Go to the Reward Shop';

  @override
  String get overlayLater => 'Continue later';

  @override
  String get habitFrequencyDaily => 'Every day';

  @override
  String get habitFrequencyX5 => '5x/wk';

  @override
  String get habitFrequencyX3 => '3x/wk';

  @override
  String get habitFrequencyX2 => '2x/wk';

  @override
  String get habitDifficultyEasy => 'Easy';

  @override
  String get habitDifficultyMedium => 'Medium';

  @override
  String get habitDifficultyHard => 'Hard';

  @override
  String habitDetailSubtitle(String frequency, String difficulty) {
    return '$frequency · $difficulty';
  }

  @override
  String get habitDetailStatExp => 'EXP each time';

  @override
  String get habitDetailStatStreak => 'Streak';

  @override
  String get habitDetailStatTotal => 'Total';

  @override
  String get habitDetailComplete => 'Complete now';

  @override
  String get habitDetailCompleted => 'Already completed today';

  @override
  String get habitDetailEdit => 'Edit';

  @override
  String get habitDetailArchive => 'Archive';

  @override
  String get habitRestore => 'Restore';

  @override
  String get allHabitsTitle => 'All habits';

  @override
  String get allHabitsAdd => 'New habit';

  @override
  String get allHabitsShowArchived => 'Show archived';

  @override
  String get allHabitsEmpty => 'No habits';

  @override
  String get allHabitsArchivedTag => 'Archived';

  @override
  String get allHabitsLoadError => 'Could not load the habits';

  @override
  String get habitFormTitleNew => 'New habit';

  @override
  String get habitFormTitleEdit => 'Edit habit';

  @override
  String get habitFormCancel => 'Cancel';

  @override
  String get habitFormSave => 'Save';

  @override
  String get habitFormNameLabel => 'HABIT NAME';

  @override
  String get habitFormNameHint => 'E.g. Gym workout';

  @override
  String get habitFormColorLabel => 'COLOR';

  @override
  String get habitFormIconLabel => 'ICON';

  @override
  String get habitFormDifficultyLabel => 'DIFFICULTY';

  @override
  String get habitFormFrequencyLabel => 'FREQUENCY';

  @override
  String habitFormIconOption(int position, int total) {
    return 'Icon $position of $total';
  }

  @override
  String habitFormExpValue(int exp) {
    final intl.NumberFormat expNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String expString = expNumberFormat.format(exp);

    return '+$expString';
  }

  @override
  String get habitFormExpNote =>
      'EXP is fixed by difficulty. Reward points only come with a level up.';

  @override
  String get habitFormFrequencyNote =>
      'The new frequency also applies to the current week.';

  @override
  String get formDiscardTitle => 'Discard changes?';

  @override
  String get formDiscardBody => 'What you changed will not be saved.';

  @override
  String get formDiscardConfirm => 'Discard';

  @override
  String get formDiscardKeep => 'Keep editing';

  @override
  String get habitFormNotFound => 'This habit no longer exists.';

  @override
  String get habitFormLoadError => 'Couldn\'t load the habit.';

  @override
  String get habitHueRed => 'Accent';

  @override
  String get habitHueBlue => 'Blue';

  @override
  String get habitHueTeal => 'Teal';

  @override
  String get habitHueGreen => 'Green';

  @override
  String get habitHueGold => 'Gold';

  @override
  String get habitDifficultyHintEasy => 'Light everyday gestures';

  @override
  String get habitDifficultyHintMedium => 'Some effort';

  @override
  String get habitDifficultyHintHard => 'Real, steady effort';

  @override
  String get rewardShopTitle => 'Reward Shop';

  @override
  String get rewardShopAdd => 'New reward';

  @override
  String get rewardShopTabAvailable => 'Available';

  @override
  String get rewardShopTabUnlocked => 'Unlocked';

  @override
  String get rewardShopBalance => 'Available points';

  @override
  String get rewardShopLoadError => 'Could not load the rewards';

  @override
  String get rewardShopEmptyTitle => 'No rewards yet';

  @override
  String get rewardShopEmptyBody => 'Create the first prize you want to earn';

  @override
  String get rewardShopEmptyCta => 'Create reward';

  @override
  String get rewardShopUnlockedEmptyTitle => 'No unlocked rewards';

  @override
  String get rewardShopUnlockedEmptyBody =>
      'The rewards you unlock show up here';

  @override
  String get rewardTierSmall => 'Small';

  @override
  String get rewardTierMedium => 'Medium';

  @override
  String get rewardTierLarge => 'Large';

  @override
  String get rewardCardPointsUnit => 'points';

  @override
  String get rewardFormTitleNew => 'New reward';

  @override
  String get rewardFormTitleEdit => 'Edit reward';

  @override
  String get rewardFormCancel => 'Cancel';

  @override
  String get rewardFormSave => 'Save';

  @override
  String get rewardFormNameLabel => 'REWARD NAME';

  @override
  String get rewardFormNameHint => 'E.g. Dinner out';

  @override
  String get rewardFormNoteLabel => 'NOTE (OPTIONAL)';

  @override
  String get rewardFormNoteHint => 'E.g. The restaurant I want to try';

  @override
  String get rewardFormTierLabel => 'RARITY';

  @override
  String rewardFormTierCost(int cost) {
    final intl.NumberFormat costNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String costString = costNumberFormat.format(cost);

    return '$costString points';
  }

  @override
  String rewardFormLevelsNote(int levels, int points) {
    final intl.NumberFormat levelsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String levelsString = levelsNumberFormat.format(levels);
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    String _temp0 = intl.Intl.pluralLogic(
      levels,
      locale: localeName,
      other: '$levelsString level ups',
      one: '1 level up',
    );
    return '≈ $_temp0 to unlock it. You earn $pointsString points at every level.';
  }

  @override
  String get rewardFormDelete => 'Delete reward';

  @override
  String get rewardFormDeleteTitle => 'Delete this reward?';

  @override
  String get rewardFormDeleteBody =>
      'It will disappear from the Shop. This cannot be undone.';

  @override
  String get rewardFormDeleteKeep => 'Keep it';

  @override
  String get rewardFormDeleteConfirm => 'Delete';

  @override
  String get rewardFormNotFound => 'This reward no longer exists.';

  @override
  String get rewardFormActionError => 'That did not work. Try again.';

  @override
  String get rewardFormLoadError => 'Could not load the reward.';

  @override
  String rewardCardUnlock(int cost) {
    final intl.NumberFormat costNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String costString = costNumberFormat.format(cost);

    return 'Unlock · $costString points';
  }

  @override
  String rewardCardLocked(int cost) {
    final intl.NumberFormat costNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String costString = costNumberFormat.format(cost);

    return 'Needs $costString points';
  }

  @override
  String redeemedRowMeta(String date, int level) {
    final intl.NumberFormat levelNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String levelString = levelNumberFormat.format(level);

    return '$date · Lvl $levelString';
  }

  @override
  String redeemedRowCost(int cost) {
    final intl.NumberFormat costNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String costString = costNumberFormat.format(cost);

    return '−$costString';
  }

  @override
  String get rewardUnlockedOverline => 'Reward unlocked';

  @override
  String get rewardUnlockedBody => 'You earned it. Now go and really enjoy it.';

  @override
  String get rewardUnlockedCta => 'Awesome';

  @override
  String get insufficientPointsTitle => 'Not enough points';

  @override
  String insufficientPointsBody(int missing) {
    final intl.NumberFormat missingNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String missingString = missingNumberFormat.format(missing);

    return 'You still need $missingString points. Complete a few habits and level up.';
  }

  @override
  String get medalTierBronze => 'Bronze';

  @override
  String get medalTierSilver => 'Silver';

  @override
  String get medalTierGold => 'Gold';

  @override
  String get medalTrackStreak => 'Streak';

  @override
  String get medalTrackTotal => 'Completions';

  @override
  String get medalTrackLevel => 'Level';

  @override
  String get medalTrackReward => 'Rewards';

  @override
  String medalValueStreak(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString days',
      one: '$countString day',
    );
    return '$_temp0';
  }

  @override
  String medalValueTotal(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString total',
      one: '$countString total',
    );
    return '$_temp0';
  }

  @override
  String medalValueLevel(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Lvl $countString';
  }

  @override
  String medalValueReward(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString redeemed',
      one: '$countString redeemed',
    );
    return '$_temp0';
  }

  @override
  String medalRemainingStreak(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString days to go',
      one: '$countString day to go',
    );
    return '$_temp0';
  }

  @override
  String medalRemainingTotal(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString completions to go',
      one: '$countString completion to go',
    );
    return '$_temp0';
  }

  @override
  String medalRemainingLevel(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString levels to go',
      one: '$countString level to go',
    );
    return '$_temp0';
  }

  @override
  String medalRemainingReward(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString redemptions to go',
      one: '$countString redemption to go',
    );
    return '$_temp0';
  }

  @override
  String get medalMaxReached => 'Top milestone reached';

  @override
  String get medalNone => '—';

  @override
  String get medalStateLocked => 'locked';

  @override
  String get medalsTitle => 'Medals';

  @override
  String get medalsSeeAll => 'See all →';

  @override
  String get accentTerracotta => 'Terracotta';

  @override
  String get accentAmber => 'Amber';

  @override
  String get accentSage => 'Sage';

  @override
  String get accentSlate => 'Slate';

  @override
  String get accentRose => 'Rose';

  @override
  String get profileTitle => 'Profile';

  @override
  String profileExpLine(int exp, int total, int missing, int next) {
    return '$exp / $total EXP · $missing to level $next';
  }

  @override
  String get profileStatTotal => 'Total completions';

  @override
  String get profileStatBestStreak => 'Longest streak';

  @override
  String get profileStatActiveHabits => 'Active habits';

  @override
  String get profileStatMedals => 'Medals';

  @override
  String get profileAccentTitle => 'Accent';

  @override
  String get profileThemeDark => 'Dark theme';

  @override
  String get profileOpenSettings => 'Open settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSyncLabel => 'Cloud sync';

  @override
  String get settingsSyncOff => 'Not active';

  @override
  String get settingsRemindersLabel => 'Reminders';

  @override
  String get creditsTitle => 'Credits';

  @override
  String get creditsIcons =>
      'Icons: Streamline (https://github.com/webalys-hq/streamline-vectors), CC BY 4.0 license (https://creativecommons.org/licenses/by/4.0/).';

  @override
  String get creditsFont =>
      'Font: Space Mono, SIL Open Font License 1.1 (https://openfontlicense.org).';

  @override
  String get creditsLicenses => 'Open source licences';

  @override
  String get registerBack => 'Back';

  @override
  String registerProgress(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get registerNext => 'Next';

  @override
  String get registerAlmostDone => 'Almost done';

  @override
  String get registerNameEyebrow => 'Step 1 · Your hero';

  @override
  String get registerNameTitle => 'What is your name, hero?';

  @override
  String get registerNameBody => 'The name you will level up with. Optional.';

  @override
  String get registerNameLabel => 'Hero name';

  @override
  String get registerNameHint => 'Your hero name';

  @override
  String get registerLookEyebrow => 'Step 2 · Look';

  @override
  String get registerLookTitle => 'Give your hero a face';

  @override
  String get registerLookBody => 'Initial or icon, and your character colour.';

  @override
  String get registerClassEyebrow => 'Step 3 · Class';

  @override
  String get registerClassTitle => 'Choose your class';

  @override
  String get registerClassBody =>
      'It sets your style and suggests your first habits.';

  @override
  String get registerHabitsEyebrow => 'Step 4 · First quests';

  @override
  String get registerHabitsTitle => 'Your first habits';

  @override
  String get registerHabitsBody => 'Turn on the ones you want to start today.';

  @override
  String get registerAccountEyebrow => 'Step 5 · Account';

  @override
  String get registerAccountTitle => 'Save your progress';

  @override
  String get registerAccountBody =>
      'For now your progress stays on this phone. You can create an account later.';

  @override
  String get registerSkip => 'Skip for now';

  @override
  String get registerSaveError => 'Could not save. Try again.';

  @override
  String registerSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '1 selected',
    );
    return '$_temp0';
  }

  @override
  String get starterHabitWorkout => 'Workout';

  @override
  String get starterHabitReading => 'Read 20 min';

  @override
  String get starterHabitMeditation => 'Meditation';

  @override
  String get starterHabitCreative => 'Creative project';

  @override
  String get starterHabitRun => 'Running';

  @override
  String get starterHabitWater => 'Drink water';

  @override
  String get starterHabitStudy => 'Study 30 min';

  @override
  String get starterHabitSleep => 'Sleep early';

  @override
  String get registerAvatarInitial => 'Initial';

  @override
  String get registerAvatarIcon => 'Icon';

  @override
  String get heroClassWarrior => 'Warrior';

  @override
  String get heroClassScholar => 'Scholar';

  @override
  String get heroClassMonk => 'Monk';

  @override
  String get heroClassCreator => 'Creator';

  @override
  String get heroClassExplorer => 'Explorer';

  @override
  String get heroClassWarriorTagline => 'Strength & fitness';

  @override
  String get heroClassScholarTagline => 'Mind & learning';

  @override
  String get heroClassMonkTagline => 'Balance & mindfulness';

  @override
  String get heroClassCreatorTagline => 'Creativity & projects';

  @override
  String get heroClassExplorerTagline => 'Energy & adventure';

  @override
  String get onboardingHeader => 'How it works';

  @override
  String onboardingPosition(int position, int total) {
    return '$position / $total';
  }

  @override
  String get onboardingCompleteTitle => 'Complete your habits';

  @override
  String get onboardingCompleteBody =>
      'Every habit you tick off is worth a fixed EXP based on its difficulty.';

  @override
  String get onboardingExpTitle => 'Earn EXP and level up';

  @override
  String get onboardingExpBody =>
      'EXP fills your bar. The more habits you complete, the faster you grow.';

  @override
  String get onboardingPointsTitle => 'Every level gives you reward points';

  @override
  String get onboardingPointsBody =>
      'You get points at every level up. They are the only currency of the game.';

  @override
  String get onboardingRewardsTitle => 'Unlock the rewards you want';

  @override
  String get onboardingRewardsBody =>
      'Spend your points on real rewards you create. Then the loop starts again.';

  @override
  String get onboardingStart => 'Start now';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get reminderMorningTitle => 'Today’s mission is waiting';

  @override
  String get reminderMorningBody => 'Open LevelUp and pick your first habit.';

  @override
  String get reminderEveningTitle => 'Today’s mission is still open';

  @override
  String get reminderEveningBody =>
      'There’s still time: finish your remaining habits and earn EXP.';

  @override
  String get reminderChannelName => 'Daily reminders';

  @override
  String get reminderDenied =>
      'LevelUp notifications are blocked. Turn them on in your phone settings.';

  @override
  String get reminderOpenSettings => 'Open phone settings';

  @override
  String get reminderSaveError => 'Could not save. Try again.';

  @override
  String get reminderInviteTitle =>
      'Would you like a morning and evening reminder?';

  @override
  String get reminderInviteAccept => 'Turn on';

  @override
  String get reminderInviteLater => 'Not now';

  @override
  String get reminderTurnOff => 'Turn off reminders';

  @override
  String get settingsLanguageLabel => 'Language';

  @override
  String get languageDevice => 'Device';

  @override
  String get languageItalian => 'Italiano';

  @override
  String get languageEnglish => 'English';

  @override
  String get errorToastTitle => 'That didn\'t work';

  @override
  String get errorToastCompletion => 'Habit not completed. Try again.';

  @override
  String get errorToastRedeem => 'Reward not redeemed. Try again.';

  @override
  String get errorToastArchive => 'The habit was not archived. Try again.';

  @override
  String get errorToastRestore => 'The habit was not restored. Try again.';

  @override
  String iconName(String icon) {
    String _temp0 = intl.Intl.selectLogic(icon, {
      'gym': 'Gym',
      'book': 'Book',
      'code': 'Code',
      'yoga': 'Yoga',
      'run': 'Running',
      'candy': 'Sweets',
      'water': 'Water',
      'leaf': 'Leaf',
      'sleep': 'Sleep',
      'pencil': 'Pencil',
      'paint': 'Painting',
      'wallet': 'Wallet',
      'phone': 'Phone',
      'target': 'Target',
      'star': 'Star',
      'crown': 'Crown',
      'rocket': 'Rocket',
      'moon': 'Moon',
      'trophy': 'Trophy',
      'medal': 'Medal',
      'list': 'List',
      'lock': 'Lock',
      'other': 'Icon',
    });
    return '$_temp0';
  }

  @override
  String get errorToastHabitSave => 'The habit was not saved. Try again.';

  @override
  String get startupErrorTitle => 'The app couldn\'t start';

  @override
  String get startupErrorMessage =>
      'Your data has not been deleted. Try again.';

  @override
  String get startupErrorRetry => 'Try again';

  @override
  String get profileUnavailable => 'Profile unavailable.';

  @override
  String get settingsProfileLabel => 'Name and avatar';

  @override
  String get profileEditTitle => 'Name and avatar';

  @override
  String get profileEditSaveError => 'Couldn\'t save. Try again.';

  @override
  String missionChartDayCompletions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count completions',
      one: '1 completion',
    );
    return '$_temp0';
  }

  @override
  String missionChartDayExp(int count) {
    return '$count EXP';
  }
}
