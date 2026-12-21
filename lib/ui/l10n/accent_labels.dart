import 'package:levelup/domain/enums.dart';
import 'package:levelup/l10n/app_localizations.dart';

/// Localized names of the accents. They live here, not in the domain.
extension AccentKeyLabel on AccentKey {
  String label(AppLocalizations l10n) => switch (this) {
    AccentKey.terracotta => l10n.accentTerracotta,
    AccentKey.amber => l10n.accentAmber,
    AccentKey.sage => l10n.accentSage,
    AccentKey.slate => l10n.accentSlate,
    AccentKey.rose => l10n.accentRose,
  };
}
