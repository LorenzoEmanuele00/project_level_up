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

extension DifficultyIcon on Difficulty {
  /// Icon key shown in the habit form.
  String get icon => switch (this) {
    Difficulty.easy => 'leaf',
    Difficulty.medium => 'cog',
    Difficulty.hard => 'flame',
  };
}

extension DifficultyHint on Difficulty {
  /// Short description of the effort, shown in the habit form.
  String hint(AppLocalizations l10n) => switch (this) {
    Difficulty.easy => l10n.habitDifficultyHintEasy,
    Difficulty.medium => l10n.habitDifficultyHintMedium,
    Difficulty.hard => l10n.habitDifficultyHintHard,
  };
}

extension HueLabel on HabitHue {
  String label(AppLocalizations l10n) => switch (this) {
    HabitHue.red => l10n.habitHueRed,
    HabitHue.blue => l10n.habitHueBlue,
    HabitHue.teal => l10n.habitHueTeal,
    HabitHue.green => l10n.habitHueGreen,
    HabitHue.gold => l10n.habitHueGold,
  };
}

extension DifficultyLabel on Difficulty {
  String label(AppLocalizations l10n) => switch (this) {
    Difficulty.easy => l10n.habitDifficultyEasy,
    Difficulty.medium => l10n.habitDifficultyMedium,
    Difficulty.hard => l10n.habitDifficultyHard,
  };
}
