import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/data/in_memory_game_repository.dart';
import 'package:levelup/state/game_providers.dart';
import 'package:levelup/state/register_controller.dart';
import 'package:levelup/ui/overlays/onboarding_overlay.dart';
import 'package:levelup/ui/screens/register/register_flow.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/widget_host.dart';

/// The app font: with the square test font the widths would not be those of
/// a device.
Future<void> _loadAppFont() async {
  final loader = FontLoader('SpaceMono');
  for (final weight in ['Regular', 'Bold']) {
    final bytes = File('assets/fonts/SpaceMono-$weight.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

/// No text is cut, and no word is too long for its line.
void _expectWholeTexts(WidgetTester tester) {
  expect(tester.takeException(), isNull);
  for (final element in find.byType(RichText).evaluate()) {
    final paragraph = element.renderObject! as RenderParagraph;
    final text = paragraph.text.toPlainText();
    expect(paragraph.didExceedMaxLines, isFalse, reason: 'cut: $text');
    expect(
      paragraph.getMinIntrinsicWidth(double.infinity),
      lessThanOrEqualTo(paragraph.constraints.maxWidth + .01),
      reason: 'broken word: $text',
    );
  }
}

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(320, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  setUpAll(_loadAppFont);

  for (final scale in [1.0, 1.3, 2.0]) {
    for (final language in ['it', 'en']) {
      testWidgets('registration fits 320pt, scale $scale, $language', (
        tester,
      ) async {
        _phone(tester);
        final repo = InMemoryGameRepository();
        addTearDown(repo.dispose);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [gameRepositoryProvider.overrideWithValue(repo)],
            child: widgetHost(
              const RegisterFlow(),
              locale: Locale(language),
              textScale: scale,
            ),
          ),
        );
        final controller = ProviderScope.containerOf(
          tester.element(find.byType(RegisterFlow)),
        ).read(registerControllerProvider.notifier);

        for (var step = 1; step <= RegisterState.stepCount; step++) {
          await tester.pumpAndSettle();
          _expectWholeTexts(tester);
          controller.next();
        }
      });

      testWidgets('onboarding fits 320pt, scale $scale, $language', (
        tester,
      ) async {
        _phone(tester);
        for (var card = 0; card < 4; card++) {
          await tester.pumpWidget(
            widgetHost(
              OnboardingOverlay(card: card, onNext: () {}, onSkip: () {}),
              locale: Locale(language),
              textScale: scale,
            ),
          );
          await tester.pumpAndSettle();
          _expectWholeTexts(tester);
        }
      });
    }
  }
}
