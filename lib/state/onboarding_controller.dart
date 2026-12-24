import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The "how it works" onboarding shown after the registration: the index of
/// the card on screen, or null while closed. In memory only, so it does not
/// come back after the app is closed.
class OnboardingController extends Notifier<int?> {
  static const cardCount = 4;

  @override
  int? build() => null;

  void start() => state = 0;

  /// The next card; after the last one it closes.
  void next() {
    final card = state;
    if (card == null) return;
    state = card + 1 < cardCount ? card + 1 : null;
  }

  /// The previous card; the first one stays.
  void back() {
    final card = state;
    if (card == null) return;
    state = math.max(0, card - 1);
  }

  void skip() => state = null;
}

final onboardingControllerProvider =
    NotifierProvider<OnboardingController, int?>(OnboardingController.new);
