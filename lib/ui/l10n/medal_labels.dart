import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/medals.dart';
import 'package:levelup/l10n/app_localizations.dart';

/// How a medal is drawn: earned, out of reach, or the next milestone.
enum MedalBadgeState { earned, locked, next }

/// Localized names of the medal tiers. They live here, not in the domain.
extension MedalTierLabel on MedalTier {
  String label(AppLocalizations l10n) => switch (this) {
    MedalTier.bronze => l10n.medalTierBronze,
    MedalTier.silver => l10n.medalTierSilver,
    MedalTier.gold => l10n.medalTierGold,
  };
}

/// Localized texts and icon of a medal track.
extension MedalTrackLabel on MedalTrack {
  String label(AppLocalizations l10n) => switch (this) {
    MedalTrack.streak => l10n.medalTrackStreak,
    MedalTrack.total => l10n.medalTrackTotal,
    MedalTrack.level => l10n.medalTrackLevel,
    MedalTrack.reward => l10n.medalTrackReward,
  };

  /// The icon of the track (see `AppIcons`).
  String get iconKey => switch (this) {
    MedalTrack.streak => 'flame',
    MedalTrack.total => 'check',
    MedalTrack.level => 'flash',
    MedalTrack.reward => 'gift',
  };

  /// The current [value] with its unit, e.g. "12 giorni".
  String valueLabel(AppLocalizations l10n, int value) => switch (this) {
    MedalTrack.streak => l10n.medalValueStreak(value),
    MedalTrack.total => l10n.medalValueTotal(value),
    MedalTrack.level => l10n.medalValueLevel(value),
    MedalTrack.reward => l10n.medalValueReward(value),
  };

  /// What is [missing] to the next tier, e.g. "Mancano 38 giorni".
  String remainingLabel(AppLocalizations l10n, int missing) => switch (this) {
    MedalTrack.streak => l10n.medalRemainingStreak(missing),
    MedalTrack.total => l10n.medalRemainingTotal(missing),
    MedalTrack.level => l10n.medalRemainingLevel(missing),
    MedalTrack.reward => l10n.medalRemainingReward(missing),
  };
}
