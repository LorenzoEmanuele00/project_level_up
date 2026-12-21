import 'package:levelup/theme/palettes.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:material_ui/material_ui.dart';

const _padding = 16.0;
const _iconSize = 22.0;
const _iconGap = 14.0;
const _labelGap = 2.0;
const _minHeight = 134.0;
const _cardRadius = 22.0;

/// Big pastel card of the Profile: an [icon], a large [value] and a [label]
/// that may wrap. Colours are the same in both themes.
class StatCard extends StatelessWidget {
  const StatCard({
    required this.kind,
    required this.icon,
    required this.value,
    required this.label,
    super.key,
  });

  final StatKind kind;

  /// Icon key (see `AppIcons`).
  final String icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final tone = Palettes.stat(kind);
    return MergeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _minHeight),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tone.fill,
            borderRadius: BorderRadius.circular(_cardRadius),
          ),
          child: Padding(
            padding: const EdgeInsets.all(_padding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: AppIcon(icon, size: _iconSize, color: tone.label),
                ),
                const SizedBox(height: _iconGap),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    maxLines: 1,
                    style: AppText.title.copyWith(color: tone.value),
                  ),
                ),
                const SizedBox(height: _labelGap),
                Text(label, style: AppText.small.copyWith(color: tone.label)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
