import 'package:flutter/painting.dart';

/// Colours of the feedback overlays (EXP, level up, reward).
///
/// Overlays are dark in both themes (design system: "Stat pastel, tier
/// medaglie e overlay non cambiano con il tema"), so these are plain
/// constants. Only the accent comes from the theme (`context.colors`).
abstract final class OverlayColors {
  /// Scrim of the EXP overlay (alpha .78).
  static const scrim = Color.fromRGBO(6, 4, 5, .78);

  /// Scrim at the edge of the level up overlay (alpha .92).
  static const levelScrim = Color.fromRGBO(6, 4, 5, .92);

  /// Solid base under the level up scrim.
  static const levelBase = Color(0xFF0C0A09);

  /// Primary text.
  static const text = Color(0xFFEDEDEC);

  /// Overline and secondary text.
  static const muted = Color(0xFF9B9A96);

  /// Quiet action ("Continua più tardi").
  static const subtle = Color(0xFF6D6C66);

  /// Track of the EXP bar.
  static const track = Color.fromRGBO(255, 255, 255, .12);

  /// Core of the level medallion.
  static const medalCore = Color(0xFF160E0C);

  /// Gold of the level up overline and reward badge.
  static const gold = Color(0xFFD3A24A);
  static const goldSoft = Color.fromRGBO(211, 162, 74, .16);
  static const goldLine = Color.fromRGBO(211, 162, 74, .3);

  /// Confetti colours besides the accent and its darker shade.
  static const confettiTeal = Color(0xFF54C2B4);
  static const confettiGreen = Color(0xFF6FBF87);
  static const confettiBlue = Color(0xFF6F9ED6);

  /// Scrim of the "reward unlocked" overlay (alpha .8).
  static const rewardScrim = Color.fromRGBO(6, 4, 5, .8);

  /// Gift tile of the "reward unlocked" overlay.
  static const goldTile = Color.fromRGBO(211, 162, 74, .18);

  /// Text over the solid gold button.
  static const onGold = Color(0xFF241A08);

  /// Scrim behind the toast (alpha .72) and its blur radius.
  static const toastScrim = Color.fromRGBO(6, 4, 5, .72);
  static const toastBlur = 5.0;

  /// Radius of the blur behind every overlay.
  static const blur = 6.0;
}
