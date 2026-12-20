import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:levelup/ui/l10n/l10n.dart';

const _tileSize = 40.0;
const _tileRadius = 11.0;
const _tileInset = 9.0;
const _medalIcon = 'medal';
const _gap = 13.0;
const _padding = 14.0;

/// A reward already unlocked: its name, the day and level of the redemption
/// ("28 giu · Lvl 4") and what it cost ("−60").
class RedeemedRow extends StatelessWidget {
  const RedeemedRow({required this.redemption, super.key});

  final Redemption redemption;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final date = DateFormat.MMMd(locale).format(redemption.at.toLocal());
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: colors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(_padding),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.goldSoft,
                borderRadius: BorderRadius.circular(_tileRadius),
              ),
              child: Padding(
                padding: const EdgeInsets.all(_tileInset),
                child: AppIcon(
                  _medalIcon,
                  size: _tileSize - 2 * _tileInset,
                  color: colors.gold,
                ),
              ),
            ),
            const SizedBox(width: _gap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    redemption.rewardName,
                    style: AppText.label.copyWith(color: colors.text),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.redeemedRowMeta(date, redemption.levelAt),
                    style: AppText.small.copyWith(color: colors.text3),
                  ),
                ],
              ),
            ),
            Text(
              l10n.redeemedRowCost(redemption.cost),
              style: AppText.tag.copyWith(color: colors.text3),
            ),
          ],
        ),
      ),
    );
  }
}
