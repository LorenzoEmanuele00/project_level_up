import 'dart:ui' show ImageFilter;

import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/theme/onboarding_style.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:levelup/ui/atoms/page_dots.dart';
import 'package:levelup/ui/overlays/onboarding_overlay.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/widget_host.dart';

Widget _overlay(
  int card, {
  VoidCallback? onNext,
  VoidCallback? onSkip,
  Brightness brightness = Brightness.light,
  Locale locale = const Locale('it'),
  bool disableAnimations = false,
}) => widgetHost(
  OnboardingOverlay(
    card: card,
    onNext: onNext ?? () {},
    onSkip: onSkip ?? () {},
  ),
  brightness: brightness,
  locale: locale,
  disableAnimations: disableAnimations,
);

const _cards = [
  (
    'check',
    'Completa le tue habit',
    'Ogni habit che spunti vale un’EXP fissa in base alla difficoltà.',
  ),
  (
    'flash',
    'Accumula EXP e sali di livello',
    'L’EXP riempie la tua barra. Più habit completi, più veloce cresci.',
  ),
  (
    'gem',
    'Ogni livello ti dà reward points',
    'A ogni level up ricevi punti. È l’unica valuta del gioco.',
  ),
  (
    'gift',
    'Sblocca i premi che vuoi tu',
    'Spendi i punti sulle ricompense reali che crei tu. Poi il ciclo '
        'ricomincia.',
  ),
];

void main() {
  for (final (index, (icon, title, body)) in _cards.indexed) {
    testWidgets('card ${index + 1} explains its step', (tester) async {
      await tester.pumpWidget(_overlay(index));
      await tester.pumpAndSettle();
      final last = index == 3;

      expect(find.text('COME FUNZIONA'), findsOneWidget);
      expect(find.text('${index + 1} / 4'), findsOneWidget);
      expect(find.text(title), findsOneWidget);
      expect(find.text(body), findsOneWidget);
      expect(tester.widget<AppIcon>(find.byType(AppIcon)).name, icon);
      expect(tester.widget<PageDots>(find.byType(PageDots)).active, index);
      expect(find.text(last ? 'Inizia ora' : 'Avanti'), findsOneWidget);
      expect(
        find.text('Salta').hitTestable(),
        last ? findsNothing : findsOneWidget,
      );
    });
  }

  testWidgets('the CTA and Salta call back, a tap elsewhere does not', (
    tester,
  ) async {
    var next = 0;
    var skip = 0;
    await tester.pumpWidget(
      _overlay(0, onNext: () => next++, onSkip: () => skip++),
    );
    await tester.pumpAndSettle();

    await tester.tapAt(const Offset(5, 300));
    expect((next, skip), (0, 0));

    await tester.tap(find.text('Avanti'));
    await tester.tap(find.text('Salta'));
    expect((next, skip), (1, 1));
  });

  forBothThemes('is themed, blurring what is behind by 22', (
    tester,
    brightness,
  ) async {
    await tester.pumpWidget(_overlay(0, brightness: brightness));
    await tester.pumpAndSettle();
    final colors = tester.element(find.byType(OnboardingOverlay)).colors;

    expect(
      tester.widget<BackdropFilter>(find.byType(BackdropFilter)).filter,
      ImageFilter.blur(sigmaX: 22, sigmaY: 22),
    );
    expect(OnboardingStyle.scrim(colors).a, lessThan(1));
    expect(
      tester.widget<Text>(find.text(_cards.first.$2)).style!.color,
      colors.text,
    );
  });

  testWidgets('is a named route for screen readers', (tester) async {
    await tester.pumpWidget(_overlay(0));
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Semantics &&
            w.properties.scopesRoute == true &&
            w.properties.label == 'Come funziona',
      ),
      findsOneWidget,
    );
  });

  testWidgets('with reduced motion it only fades', (tester) async {
    await tester.pumpWidget(_overlay(0, disableAnimations: true));
    await tester.pump(const Duration(milliseconds: 160));

    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('is translated', (tester) async {
    await tester.pumpWidget(_overlay(3, locale: const Locale('en')));
    await tester.pumpAndSettle();

    expect(find.text('HOW IT WORKS'), findsOneWidget);
    expect(find.text('Start now'), findsOneWidget);
  });
}
