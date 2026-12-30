import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/hero_name.dart';
import 'package:levelup/state/register_controller.dart';
import 'package:levelup/state/theme_settings.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/accent_swatch.dart';
import 'package:levelup/ui/l10n/accent_labels.dart';
import 'package:levelup/ui/l10n/l10n.dart';
import 'package:levelup/ui/molecules/form_section.dart';
import 'package:levelup/ui/organisms/avatar_picker.dart';
import 'package:material_ui/material_ui.dart';

/// Step 2: what the avatar shows and the colour of the character.
class LookStep extends ConsumerWidget {
  const LookStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(registerControllerProvider);
    final controller = ref.read(registerControllerProvider.notifier);
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AvatarPicker(
          // The initial the Home will show for this draft.
          name: cleanHeroName(state.name) ?? l10n.heroFallbackName,
          mode: state.avatarMode,
          icon: state.avatarIcon,
          onModeChanged: controller.setAvatarMode,
          onIconChanged: controller.setAvatarIcon,
        ),
        const SizedBox(height: Spacing.x2),
        const _AccentPicker(),
      ],
    );
  }
}

class _AccentPicker extends ConsumerWidget {
  const _AccentPicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(themeSettingsProvider.select((s) => s.accent));
    final l10n = context.l10n;
    return FormSection(
      label: l10n.habitFormColorLabel,
      child: Row(
        children: [
          for (final (index, accent) in AccentKey.values.indexed) ...[
            if (index > 0) const SizedBox(width: Spacing.md),
            Expanded(
              child: AccentSwatch(
                accent: accent,
                label: accent.label(l10n),
                selected: accent == current,
                onTap: () => ref
                    .read(registerControllerProvider.notifier)
                    .chooseAccent(accent),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
