import 'package:flutter/painting.dart';
import 'package:levelup/theme/colors.dart';

/// Look of the onboarding overlay. Unlike the feedback overlays it follows
/// the theme: it lies over the Home and introduces it.
abstract final class OnboardingStyle {
  /// Radius of the blur over the Home.
  static const blur = 22.0;

  static const _scrimAlpha = .84;

  /// Translucent background over the blurred Home.
  static Color scrim(AppColors colors) =>
      colors.bg.withValues(alpha: _scrimAlpha);

  /// Accent glow behind the content.
  static Gradient glow(AppColors colors) => RadialGradient(
    center: const Alignment(0, -.35),
    radius: .9,
    colors: [colors.obGlow, colors.obGlow.withValues(alpha: 0)],
  );

  /// Fill of the round badge holding the icon of a card.
  static Gradient badge(AppColors colors) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [colors.accent, colors.accentDeep],
  );
}
