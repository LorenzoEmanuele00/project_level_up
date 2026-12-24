import 'package:levelup/domain/enums.dart';
import 'package:levelup/l10n/app_localizations.dart';

/// Localized name and tagline of the hero classes.
extension HeroClassLabel on HeroClass {
  String label(AppLocalizations l10n) => switch (this) {
    HeroClass.warrior => l10n.heroClassWarrior,
    HeroClass.scholar => l10n.heroClassScholar,
    HeroClass.monk => l10n.heroClassMonk,
    HeroClass.creator => l10n.heroClassCreator,
    HeroClass.explorer => l10n.heroClassExplorer,
  };

  String tagline(AppLocalizations l10n) => switch (this) {
    HeroClass.warrior => l10n.heroClassWarriorTagline,
    HeroClass.scholar => l10n.heroClassScholarTagline,
    HeroClass.monk => l10n.heroClassMonkTagline,
    HeroClass.creator => l10n.heroClassCreatorTagline,
    HeroClass.explorer => l10n.heroClassExplorerTagline,
  };
}
