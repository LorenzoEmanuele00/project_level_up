import 'dart:ui' show ImageFilter;

import 'package:levelup/l10n/app_localizations.dart';
import 'package:levelup/state/onboarding_controller.dart';
import 'package:levelup/theme/onboarding_style.dart';
import 'package:levelup/theme/text.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_button.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:levelup/ui/atoms/page_dots.dart';
import 'package:levelup/ui/l10n/l10n.dart';
import 'package:levelup/ui/motion/overlay_motion.dart';
import 'package:levelup/ui/motion/pressable.dart';
import 'package:material_ui/material_ui.dart';

const _badgeSide = 112.0;
const _badgeIconSide = 52.0;

typedef _Card = ({String icon, String title, String body});

_Card _cardAt(int index, AppLocalizations l10n) => switch (index) {
  0 => (
    icon: 'check',
    title: l10n.onboardingCompleteTitle,
    body: l10n.onboardingCompleteBody,
  ),
  1 => (
    icon: 'flash',
    title: l10n.onboardingExpTitle,
    body: l10n.onboardingExpBody,
  ),
  2 => (
    icon: 'gem',
    title: l10n.onboardingPointsTitle,
    body: l10n.onboardingPointsBody,
  ),
  _ => (
    icon: 'gift',
    title: l10n.onboardingRewardsTitle,
    body: l10n.onboardingRewardsBody,
  ),
};

/// The "how it works" pager: card [card] of the four steps of the game loop,
/// over the blurred page below. [onNext] advances (and closes after the last
/// card), [onSkip] closes. A tap elsewhere does nothing.
class OnboardingOverlay extends StatelessWidget {
  const OnboardingOverlay({
    required this.card,
    required this.onNext,
    required this.onSkip,
    super.key,
  });

  final int card;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: l10n.onboardingHeader,
      child: Material(
        type: MaterialType.transparency,
        child: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: OnboardingStyle.blur,
              sigmaY: OnboardingStyle.blur,
            ),
            // The decorations take the taps, so nothing below gets them.
            child: DecoratedBox(
              decoration: BoxDecoration(color: OnboardingStyle.scrim(colors)),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: OnboardingStyle.glow(colors),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(Spacing.x2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Header(card: card),
                        Expanded(child: _Content(card: card)),
                        _Footer(card: card, onNext: onNext, onSkip: onSkip),
                      ],
                    ),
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

class _Header extends StatelessWidget {
  const _Header({required this.card});

  final int card;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: Spacing.md,
      children: [
        Text(
          AppText.upper(l10n.onboardingHeader),
          style: AppText.overline.copyWith(color: colors.accent),
        ),
        Text(
          l10n.onboardingPosition(card + 1, OnboardingController.cardCount),
          style: AppText.caption.copyWith(color: colors.text2),
        ),
      ],
    );
  }
}

/// Icon, title and explanation of the card, scrolling when they do not fit.
class _Content extends StatelessWidget {
  const _Content({required this.card});

  final int card;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final content = _cardAt(card, context.l10n);
    return Center(
      child: SingleChildScrollView(
        child: Column(
          // A new card replays the entrance.
          key: ValueKey(card),
          mainAxisSize: MainAxisSize.min,
          children: [
            PopIn(
              kind: PopKind.popIn,
              child: _Badge(icon: content.icon),
            ),
            const SizedBox(height: Spacing.x3),
            FloatUp(
              child: Semantics(
                liveRegion: true,
                child: Column(
                  children: [
                    MediaQuery.withClampedTextScaling(
                      // Bigger than this, long words break in two.
                      maxScaleFactor: 1.6,
                      child: Text(
                        content.title,
                        textAlign: TextAlign.center,
                        style: AppText.title.copyWith(color: colors.text),
                      ),
                    ),
                    const SizedBox(height: Spacing.md),
                    Text(
                      content.body,
                      textAlign: TextAlign.center,
                      style: AppText.body.copyWith(color: colors.text2),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon});

  final String icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: _badgeSide,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: OnboardingStyle.badge(colors),
          ),
          child: Center(
            child: AppIcon(icon, size: _badgeIconSide, color: colors.onAccent),
          ),
        ),
      ),
    );
  }
}

/// Dots, the main button and, before the last card, "skip".
class _Footer extends StatelessWidget {
  const _Footer({
    required this.card,
    required this.onNext,
    required this.onSkip,
  });

  final int card;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final last = card == OnboardingController.cardCount - 1;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: Spacing.lg),
        PageDots(count: OnboardingController.cardCount, active: card),
        const SizedBox(height: Spacing.xl),
        AppButton(
          label: last ? l10n.onboardingStart : l10n.registerNext,
          onTap: onNext,
        ),
        // Keeps its room on the last card, so the button does not move.
        Visibility(
          visible: !last,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: Pressable(
            onTap: onSkip,
            scale: PressScale.small,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: AppSizes.minTapTarget,
                minHeight: AppSizes.minTapTarget,
              ),
              child: Center(
                heightFactor: 1,
                widthFactor: 1,
                child: Text(
                  l10n.onboardingSkip,
                  style: AppText.label.copyWith(color: colors.text2),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
