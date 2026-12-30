import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/l10n/l10n.dart';
import 'package:levelup/ui/molecules/linked_text.dart';
import 'package:levelup/ui/molecules/section_header.dart';
import 'package:levelup/ui/molecules/settings_card.dart';
import 'package:levelup/ui/molecules/settings_row.dart';
import 'package:levelup/ui/organisms/language_row.dart';
import 'package:levelup/ui/organisms/reminder_switch_row.dart';
import 'package:levelup/ui/organisms/sheet_header.dart';
import 'package:levelup/ui/organisms/theme_switch_row.dart';
import 'package:material_ui/material_ui.dart';

const _bodyPadding = EdgeInsets.fromLTRB(
  Spacing.lg,
  Spacing.sm,
  Spacing.lg,
  Spacing.x3,
);
const _sectionGap = Spacing.x2;

/// Full-height Settings: the dark theme switch, the cloud sync row (a
/// placeholder until that feature exists), the reminders switch and the
/// Credits.
class SettingsSheet extends StatelessWidget {
  const SettingsSheet({
    required this.onClose,
    required this.onEditProfile,
    super.key,
  });

  final VoidCallback onClose;
  final VoidCallback onEditProfile;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: context.colors.canvas,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetHeader(
              title: l10n.settingsTitle,
              closeLabel: l10n.sheetClose,
              onClose: onClose,
            ),
            Expanded(
              child: ListView(
                padding: _bodyPadding,
                children: [
                  _SettingsRows(onEditProfile: onEditProfile),
                  const SizedBox(height: _sectionGap),
                  const _Credits(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsRows extends StatelessWidget {
  const _SettingsRows({required this.onEditProfile});

  final VoidCallback onEditProfile;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SettingsCard(
      child: Column(
        children: [
          SettingsRow.value(
            label: l10n.settingsProfileLabel,
            onTap: onEditProfile,
          ),
          const ThemeSwitchRow(),
          const LanguageRow(),
          SettingsRow.status(
            label: l10n.settingsSyncLabel,
            status: l10n.settingsSyncOff,
          ),
          const ReminderSwitchRow(divider: false),
        ],
      ),
    );
  }
}

class _Credits extends StatelessWidget {
  const _Credits();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final style = AppText.caption.copyWith(color: colors.onCanvas2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.creditsTitle),
        const SizedBox(height: Spacing.md),
        LinkedText(l10n.creditsIcons, style: style),
        const SizedBox(height: Spacing.sm),
        LinkedText(l10n.creditsFont, style: style),
        const SizedBox(height: Spacing.md),
        SettingsCard(
          child: SettingsRow.value(
            label: l10n.creditsLicenses,
            divider: false,
            onTap: () => showLicensePage(
              context: context,
              applicationName: l10n.appTitle,
            ),
          ),
        ),
      ],
    );
  }
}
