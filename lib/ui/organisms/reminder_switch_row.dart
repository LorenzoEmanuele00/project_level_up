import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/state/reminder_providers.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_button.dart';
import 'package:levelup/ui/l10n/l10n.dart';
import 'package:levelup/ui/l10n/reminder_labels.dart';
import 'package:levelup/ui/molecules/info_note.dart';
import 'package:levelup/ui/molecules/settings_row.dart';
import 'package:material_ui/material_ui.dart';

const _notePadding = EdgeInsets.fromLTRB(Spacing.lg, 0, Spacing.lg, Spacing.lg);

/// The reminders row: a switch that is on when the user wants the reminders
/// and the system allows them. When the system blocks them, a note and a
/// button to its settings follow, and another to give the reminders up; a
/// failed save is said too.
class ReminderSwitchRow extends ConsumerStatefulWidget {
  const ReminderSwitchRow({this.divider = true, super.key});

  final bool divider;

  @override
  ConsumerState<ReminderSwitchRow> createState() => _ReminderSwitchRowState();
}

class _ReminderSwitchRowState extends ConsumerState<ReminderSwitchRow> {
  bool _saveFailed = false;

  Future<void> _set(bool enabled) async {
    final saved = await ref.read(reminderActionsProvider).setEnabled(enabled);
    if (mounted) setState(() => _saveFailed = !saved);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final wanted = ref.watch(reminderSettingsProvider).value?.enabled ?? false;
    final granted = ref.watch(notificationPermissionProvider).value;
    // No answer yet is not a refusal.
    final asking = ref.watch(pendingPermissionProvider) > 0;
    final blocked = wanted && granted == false && !asking;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsRow.toggle(
          label: l10n.settingsRemindersLabel,
          detail: reminderTimes(Localizations.localeOf(context).toString()),
          value: wanted && (granted ?? false),
          divider: widget.divider && !blocked && !_saveFailed,
          onChanged: _set,
        ),
        if (_saveFailed)
          Padding(
            padding: _notePadding,
            child: _AnnouncedNote(text: l10n.reminderSaveError),
          ),
        if (blocked)
          Padding(
            padding: _notePadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _AnnouncedNote(text: l10n.reminderDenied),
                const SizedBox(height: Spacing.sm),
                AppButton(
                  label: l10n.reminderOpenSettings,
                  variant: AppButtonVariant.secondary,
                  onTap: () =>
                      ref.read(reminderActionsProvider).openSystemSettings(),
                ),
                const SizedBox(height: Spacing.sm),
                AppButton(
                  label: l10n.reminderTurnOff,
                  variant: AppButtonVariant.secondary,
                  onTap: () => _set(false),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// An [InfoNote] that screen readers speak when it appears.
class _AnnouncedNote extends StatefulWidget {
  const _AnnouncedNote({required this.text});

  final String text;

  @override
  State<_AnnouncedNote> createState() => _AnnouncedNoteState();
}

class _AnnouncedNoteState extends State<_AnnouncedNote> {
  bool _announced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Where one-off announcements are not supported (Android) the live region
    // speaks instead.
    if (_announced || !MediaQuery.supportsAnnounceOf(context)) return;
    _announced = true;
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        widget.text,
        Directionality.of(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final note = InfoNote(text: widget.text);
    if (MediaQuery.supportsAnnounceOf(context)) return note;
    return Semantics(container: true, liveRegion: true, child: note);
  }
}
