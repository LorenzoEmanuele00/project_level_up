import 'package:levelup/l10n/app_localizations.dart';
import 'package:levelup/state/error_notice.dart';

/// What the toast says for each failure.
extension ErrorNoticeLabels on ErrorNotice {
  String message(AppLocalizations l10n) => switch (this) {
    ErrorNotice.completion => l10n.errorToastCompletion,
    ErrorNotice.redeem => l10n.errorToastRedeem,
    ErrorNotice.archive => l10n.errorToastArchive,
    ErrorNotice.restore => l10n.errorToastRestore,
    ErrorNotice.habitSave => l10n.errorToastHabitSave,
  };
}
