import 'package:flutter/widgets.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/motion/pressable.dart';

/// Largest share of the row the action may take before it shrinks.
const _actionMaxShare = .5;

/// Title size: [lg] for screen sections, [md] for sheets and sub sections.
enum SectionSize {
  lg(AppText.section),
  md(AppText.sheetTitle);

  const SectionSize(this.style);

  final TextStyle style;
}

/// Heading of a section with an optional action on the right ("see all").
/// [actionLabel] is a button only with [onAction]; without it, it is plain
/// text. A long title takes one line and is cut with an ellipsis, unless
/// [wrapTitle] lets it take more lines; a long
/// action shrinks to fit at most half of the row (keeping its 44 px tap area).
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    required this.title,
    this.size = SectionSize.lg,
    this.actionLabel,
    this.onAction,
    this.wrapTitle = false,
    super.key,
  });

  final String title;
  final SectionSize size;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool wrapTitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final actionLabel = this.actionLabel;
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: wrapTitle ? null : 1,
                overflow: wrapTitle ? null : TextOverflow.ellipsis,
                style: size.style.copyWith(color: colors.onCanvas),
              ),
            ),
          ),
          if (actionLabel != null)
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: constraints.maxWidth * _actionMaxShare,
              ),
              child: _Action(label: actionLabel, onTap: onAction),
            ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: AppSizes.minTapTarget,
        minHeight: AppSizes.minTapTarget,
      ),
      child: Center(
        widthFactor: 1,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: AppText.caption.copyWith(
              fontWeight: FontWeight.w700,
              color: context.colors.onCanvas2,
            ),
          ),
        ),
      ),
    );
    return onTap == null ? content : Pressable(onTap: onTap, child: content);
  }
}
