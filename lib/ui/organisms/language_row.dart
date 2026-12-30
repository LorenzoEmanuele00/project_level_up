import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/state/language_providers.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/segmented_control.dart';
import 'package:levelup/ui/l10n/l10n.dart';
import 'package:levelup/ui/l10n/language_labels.dart';
import 'package:material_ui/material_ui.dart';

/// The "Language" row of the Settings: the device's, or one of the app's.
class LanguageRow extends ConsumerWidget {
  const LanguageRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final chosen = ref.watch(languageProvider).value;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: Spacing.md,
          horizontal: Spacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Spacing.sm,
          children: [
            Text(
              l10n.settingsLanguageLabel,
              style: AppText.body.copyWith(color: colors.onCanvas),
            ),
            SegmentedControl<AppLanguage?>(
              segments: [
                for (final language in [null, ...AppLanguage.values])
                  (value: language, label: language.label(l10n)),
              ],
              selected: chosen,
              onChanged: (language) =>
                  unawaited(ref.read(languageActionsProvider).choose(language)),
            ),
          ],
        ),
      ),
    );
  }
}
