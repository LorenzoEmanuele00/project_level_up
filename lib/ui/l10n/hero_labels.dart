import 'package:levelup/domain/models.dart';
import 'package:levelup/l10n/app_localizations.dart';

/// The name to show for a hero: the localized "hero" when it has none (or a
/// blank one).
extension HeroNameLabel on GameHero {
  String shownName(AppLocalizations l10n) {
    final trimmed = name?.trim() ?? '';
    return trimmed.isEmpty ? l10n.heroFallbackName : trimmed;
  }
}
