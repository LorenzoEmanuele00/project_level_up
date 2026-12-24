import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/icon_tile.dart';
import 'package:levelup/ui/atoms/progress_bar.dart';
import 'package:levelup/ui/l10n/l10n.dart';

const _tileSize = 30.0;
const _gap = Spacing.sm;
const _todoAlpha = .5;

/// The weekly consistency of a habit: icon, name, percentage and bar. The bar
/// is solid accent when the habit is [done] today, faded otherwise.
class ConsistencyRow extends StatelessWidget {
  const ConsistencyRow({
    required this.habit,
    required this.ratio,
    required this.done,
    super.key,
  });

  final Habit habit;

  /// From 0 to 1.
  final double ratio;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final locale = Localizations.localeOf(context).toString();
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ExcludeSemantics(
                child: IconTile(habit.icon, size: _tileSize, hue: habit.hue),
              ),
              const SizedBox(width: _gap),
              Expanded(
                child: Text(
                  habit.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.label.copyWith(color: colors.onCanvas),
                ),
              ),
              const SizedBox(width: _gap),
              Text(
                NumberFormat.percentPattern(locale).format(ratio),
                style: AppText.tag.copyWith(color: colors.hue(habit.hue).ink),
              ),
            ],
          ),
          const SizedBox(height: _gap),
          // The bar colour alone says "done today": say it too.
          Semantics(
            label: done ? context.l10n.missionConsistencyDoneToday : null,
            child: ProgressBar.tinted(
              value: ratio,
              fillColors: [
                done
                    ? colors.accent
                    : colors.accent.withValues(alpha: _todoAlpha),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
