import 'package:levelup/domain/enums.dart';
import 'package:levelup/l10n/app_localizations.dart';

/// Localized names of the habit enums. They live here, not in the domain.
extension FrequencyLabel on Frequency {
  String label(AppLocalizations l10n) => switch (this) {
    Frequency.daily => l10n.habitFrequencyDaily,
    Frequency.x5 => l10n.habitFrequencyX5,
    Frequency.x3 => l10n.habitFrequencyX3,
    Frequency.x2 => l10n.habitFrequencyX2,
  };
}

extension DifficultyLabel on Difficulty {
  String label(AppLocalizations l10n) => switch (this) {
    Difficulty.easy => l10n.habitDifficultyEasy,
    Difficulty.medium => l10n.habitDifficultyMedium,
    Difficulty.hard => l10n.habitDifficultyHard,
  };
}
