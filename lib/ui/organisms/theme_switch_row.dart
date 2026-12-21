import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/state/theme_settings.dart';
import 'package:levelup/ui/l10n/l10n.dart';
import 'package:levelup/ui/molecules/settings_row.dart';
import 'package:material_ui/material_ui.dart';

/// The "Dark theme" row: a switch bound to the theme saved on the hero. The
/// theme changes at once and is saved.
class ThemeSwitchRow extends ConsumerWidget {
  const ThemeSwitchRow({this.divider = true, super.key});

  final bool divider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = ref.watch(themeSettingsProvider).brightness == Brightness.dark;
    return SettingsRow.toggle(
      label: context.l10n.profileThemeDark,
      value: dark,
      divider: divider,
      onChanged: (value) => unawaited(
        ref
            .read(themeSettingsProvider.notifier)
            .setBrightness(value ? Brightness.dark : Brightness.light),
      ),
    );
  }
}
