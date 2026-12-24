import 'package:flutter/widgets.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_icon.dart';

const _iconSize = 20.0;
const _valueGap = Spacing.sm;
const _labelGap = Spacing.xs;

/// A bordered surface card with an icon, a big [value] and a small [label].
/// A long value shrinks to fit on one line.
class MetricCard extends StatelessWidget {
  const MetricCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
    super.key,
  });

  /// Icon key, see `AppIcons`.
  final String icon;
  final Color iconColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border.all(color: colors.line),
          borderRadius: BorderRadius.circular(AppRadius.cta),
        ),
        child: Padding(
          padding: const EdgeInsets.all(Spacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: AppIcon(icon, size: _iconSize, color: iconColor),
              ),
              const SizedBox(height: _valueGap),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  maxLines: 1,
                  style: AppText.title.copyWith(color: colors.text),
                ),
              ),
              const SizedBox(height: _labelGap),
              Text(label, style: AppText.small.copyWith(color: colors.text2)),
            ],
          ),
        ),
      ),
    );
  }
}
