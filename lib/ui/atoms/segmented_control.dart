import 'package:material_ui/material_ui.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/motion/pressable.dart';

const _trackRadius = 13.0;
const _segmentRadius = 10.0;
const _trackPadding = 4.0;
const _segmentGap = 8.0;

/// One choice of a [SegmentedControl].
typedef Segment<T> = ({T value, String label});

/// Segmented control of the shop tabs: an elevated track with one segment per
/// choice. The selected one is lifted onto the surface with the tab shadow.
class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({
    required this.segments,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final List<Segment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // Side by side, a large label would shrink back to fit its segment.
    final stacked =
        MediaQuery.textScalerOf(context).scale(1) > AppSizes.largeTextScale;
    final tabs = [
      for (final segment in segments)
        _SegmentTab(
          label: segment.label,
          selected: segment.value == selected,
          onTap: () => onChanged(segment.value),
        ),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.elev,
        borderRadius: BorderRadius.circular(_trackRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(_trackPadding),
        child: stacked
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _segmentGap,
                children: tabs,
              )
            : Row(
                spacing: _segmentGap,
                children: [for (final tab in tabs) Expanded(child: tab)],
              ),
      ),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  const _SegmentTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Pressable(
      onTap: onTap,
      checked: selected,
      semanticLabel: label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: selected ? colors.surface : null,
            borderRadius: BorderRadius.circular(_segmentRadius),
            boxShadow: selected ? Shadows.tabActive : null,
          ),
          child: Center(
            heightFactor: 1,
            child: ExcludeSemantics(
              // A label too long for its segment shrinks instead of being cut.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: AppText.label.copyWith(
                    color: selected ? colors.text : colors.text2,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
