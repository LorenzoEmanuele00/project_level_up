import 'package:levelup/domain/enums.dart';
import 'package:levelup/l10n/app_localizations.dart';

/// Localized names of the reward rarities. They live here, not in the domain.
extension RewardTierLabel on RewardTier {
  String label(AppLocalizations l10n) => switch (this) {
    RewardTier.small => l10n.rewardTierSmall,
    RewardTier.medium => l10n.rewardTierMedium,
    RewardTier.large => l10n.rewardTierLarge,
  };
}
