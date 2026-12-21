import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:levelup/app/router.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/domain/results.dart';
import 'package:levelup/state/game_providers.dart';
import 'package:levelup/state/reward_providers.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_button.dart';
import 'package:levelup/ui/atoms/points_pill.dart';
import 'package:levelup/ui/atoms/segmented_control.dart';
import 'package:levelup/ui/l10n/l10n.dart';
import 'package:levelup/ui/molecules/empty_state.dart';
import 'package:levelup/ui/molecules/redeemed_row.dart';
import 'package:levelup/ui/molecules/reward_card.dart';
import 'package:levelup/ui/organisms/sheet_header.dart';
import 'package:levelup/ui/overlays/insufficient_toast.dart';

enum _ShopTab { available, unlocked }

/// Full-height Reward Shop: the rewards to unlock and the ones already
/// unlocked, with the hero's reward points on top.
///
/// A tap on a card redeems it; a long press opens its form to edit or delete
/// it. When it is affordable the "reward unlocked"
/// overlay (drawn above the router) celebrates it and, once closed, the
/// shop moves to the unlocked tab. Otherwise a toast says how many points are
/// missing.
class RewardShopSheet extends ConsumerStatefulWidget {
  const RewardShopSheet({required this.onClose, super.key});

  final VoidCallback onClose;

  @override
  ConsumerState<RewardShopSheet> createState() => _RewardShopSheetState();
}

class _RewardShopSheetState extends ConsumerState<RewardShopSheet> {
  _ShopTab _tab = _ShopTab.available;

  /// Points still missing for the reward the user tapped; null: no toast.
  int? _missing;

  void _openForm() => unawaited(GoRouter.of(context).push(AppRoutes.rewardNew));

  void _edit(Reward reward) {
    unawaited(HapticFeedback.selectionClick());
    unawaited(GoRouter.of(context).push(AppRoutes.rewardEdit(reward.id)));
  }

  Future<void> _redeem(Reward reward) async {
    final result = await ref
        .read(rewardRedeemControllerProvider.notifier)
        .redeem(reward.id);
    if (!mounted) return;
    if (result is InsufficientPoints) {
      setState(() => _missing = result.missing);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // The overlay closing means "Fantastico": show the unlocked rewards.
    ref.listen(rewardRedeemControllerProvider, (previous, next) {
      if (previous != null && next == null) {
        setState(() => _tab = _ShopTab.unlocked);
      }
    });
    final missing = _missing;
    return Scaffold(
      backgroundColor: context.colors.canvas,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SheetHeader(
                  title: l10n.rewardShopTitle,
                  closeLabel: l10n.sheetClose,
                  onClose: widget.onClose,
                  actionLabel: l10n.rewardShopAdd,
                  onAction: _openForm,
                ),
                const _BalanceRow(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
                  child: SegmentedControl<_ShopTab>(
                    segments: [
                      (
                        value: _ShopTab.available,
                        label: l10n.rewardShopTabAvailable,
                      ),
                      (
                        value: _ShopTab.unlocked,
                        label: l10n.rewardShopTabUnlocked,
                      ),
                    ],
                    selected: _tab,
                    onChanged: (tab) => setState(() => _tab = tab),
                  ),
                ),
                Expanded(
                  child: switch (_tab) {
                    _ShopTab.available => _AvailableList(
                      onRedeem: _redeem,
                      onEdit: _edit,
                      onCreate: _openForm,
                    ),
                    _ShopTab.unlocked => const _UnlockedList(),
                  },
                ),
              ],
            ),
            if (missing != null)
              Positioned.fill(
                child: InsufficientToast(
                  missing: missing,
                  onClose: () => setState(() => _missing = null),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BalanceRow extends ConsumerWidget {
  const _BalanceRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final points = ref.watch(heroProvider).value?.rewardPoints ?? 0;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.lg,
        vertical: Spacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.l10n.rewardShopBalance,
              style: AppText.body.copyWith(color: colors.onCanvas2),
            ),
          ),
          PointsPill(value: points),
        ],
      ),
    );
  }
}

class _AvailableList extends ConsumerWidget {
  const _AvailableList({
    required this.onRedeem,
    required this.onEdit,
    required this.onCreate,
  });

  final ValueChanged<Reward> onRedeem;
  final ValueChanged<Reward> onEdit;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final points = ref.watch(heroProvider).value?.rewardPoints ?? 0;
    return ref
        .watch(availableRewardsProvider)
        .when(
          data: (rewards) {
            if (rewards.isEmpty) {
              return _EmptyShop(
                title: l10n.rewardShopEmptyTitle,
                body: l10n.rewardShopEmptyBody,
                cta: AppButton(label: l10n.rewardShopEmptyCta, onTap: onCreate),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(Spacing.lg),
              itemCount: rewards.length,
              separatorBuilder: (_, _) => const SizedBox(height: Spacing.md),
              itemBuilder: (context, index) => RewardCard(
                reward: rewards[index],
                rewardPoints: points,
                onTap: () => onRedeem(rewards[index]),
                onEdit: () => onEdit(rewards[index]),
              ),
            );
          },
          error: (_, _) => Center(child: Text(l10n.rewardShopLoadError)),
          loading: () => const SizedBox.shrink(),
        );
  }
}

class _UnlockedList extends ConsumerWidget {
  const _UnlockedList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ref
        .watch(redemptionsProvider)
        .when(
          data: (redemptions) {
            if (redemptions.isEmpty) {
              return _EmptyShop(
                title: l10n.rewardShopUnlockedEmptyTitle,
                body: l10n.rewardShopUnlockedEmptyBody,
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(Spacing.lg),
              itemCount: redemptions.length,
              separatorBuilder: (_, _) => const SizedBox(height: Spacing.md),
              itemBuilder: (context, index) =>
                  RedeemedRow(redemption: redemptions[index]),
            );
          },
          error: (_, _) => Center(child: Text(l10n.rewardShopLoadError)),
          loading: () => const SizedBox.shrink(),
        );
  }
}

class _EmptyShop extends StatelessWidget {
  const _EmptyShop({required this.title, required this.body, this.cta});

  final String title;
  final String body;
  final Widget? cta;

  @override
  Widget build(BuildContext context) {
    final cta = this.cta;
    return Padding(
      padding: const EdgeInsets.all(Spacing.lg),
      child: Align(
        alignment: Alignment.topCenter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EmptyState(title: title, subtitle: body),
            if (cta != null) ...[const SizedBox(height: Spacing.lg), cta],
          ],
        ),
      ),
    );
  }
}
