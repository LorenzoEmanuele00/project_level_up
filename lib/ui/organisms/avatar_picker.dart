import 'package:levelup/domain/enums.dart';
import 'package:levelup/theme/icons.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/avatar.dart';
import 'package:levelup/ui/atoms/icon_cell.dart';
import 'package:levelup/ui/atoms/segmented_control.dart';
import 'package:levelup/ui/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// The preview of the avatar and the choice of what it shows: the initial of
/// [name], or one of the icons.
class AvatarPicker extends StatelessWidget {
  const AvatarPicker({
    required this.name,
    required this.mode,
    required this.icon,
    required this.onModeChanged,
    required this.onIconChanged,
    super.key,
  });

  final String name;
  final AvatarMode mode;
  final String icon;
  final ValueChanged<AvatarMode> onModeChanged;
  final ValueChanged<String> onIconChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // A preview of the choices below, which are announced on their own.
        Center(
          child: ExcludeSemantics(
            child: Avatar(
              name: name,
              mode: mode,
              icon: icon,
              size: AvatarSize.large,
            ),
          ),
        ),
        const SizedBox(height: Spacing.x2),
        SegmentedControl<AvatarMode>(
          segments: [
            (value: AvatarMode.initial, label: l10n.registerAvatarInitial),
            (value: AvatarMode.icon, label: l10n.registerAvatarIcon),
          ],
          selected: mode,
          onChanged: onModeChanged,
        ),
        if (mode == AvatarMode.icon) ...[
          const SizedBox(height: Spacing.lg),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: Spacing.sm,
            runSpacing: Spacing.sm,
            children: [
              for (final (index, key) in AppIcons.picker.indexed)
                IconCell(
                  icon: key,
                  selected: icon == key,
                  semanticLabel: l10n.habitFormIconOption(
                    index + 1,
                    AppIcons.picker.length,
                  ),
                  onTap: () => onIconChanged(key),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
