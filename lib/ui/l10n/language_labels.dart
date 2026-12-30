import 'package:levelup/domain/enums.dart';
import 'package:levelup/l10n/app_localizations.dart';

/// The words of each language choice; null is the device's. Each language is
/// named in itself.
extension LanguageLabels on AppLanguage? {
  String label(AppLocalizations l10n) => switch (this) {
    null => l10n.languageDevice,
    AppLanguage.it => l10n.languageItalian,
    AppLanguage.en => l10n.languageEnglish,
  };
}
