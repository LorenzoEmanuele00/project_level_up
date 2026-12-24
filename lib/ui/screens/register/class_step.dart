import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/domain/class_presets.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/state/register_controller.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/l10n/hero_class_labels.dart';
import 'package:levelup/ui/l10n/l10n.dart';
import 'package:levelup/ui/molecules/class_card.dart';
import 'package:material_ui/material_ui.dart';

/// Step 3: an optional class. Tapping the chosen one again removes it.
class ClassStep extends ConsumerWidget {
  const ClassStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(
      registerControllerProvider.select((s) => s.heroClass),
    );
    final controller = ref.read(registerControllerProvider.notifier);
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, heroClass) in HeroClass.values.indexed) ...[
          if (index > 0) const SizedBox(height: Spacing.gridGap),
          ClassCard(
            icon: presetOf(heroClass).icon,
            name: heroClass.label(l10n),
            tagline: heroClass.tagline(l10n),
            selected: selected == heroClass,
            onTap: () => controller.chooseClass(heroClass),
          ),
        ],
      ],
    );
  }
}
