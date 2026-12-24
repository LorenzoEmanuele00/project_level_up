import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/theme/colors.dart';
import 'package:levelup/theme/palettes.dart';
import 'package:levelup/ui/atoms/accent_swatch.dart';
import 'package:levelup/ui/molecules/medal_progress_row.dart';
import 'package:levelup/ui/molecules/settings_row.dart';
import 'package:levelup/ui/molecules/stat_card.dart';
import 'package:levelup/ui/screens/home_screen.dart';
import 'package:levelup/ui/screens/profile_sheet.dart';
import 'package:material_ui/material_ui.dart' show Theme;

import '../../helpers/app_fixture.dart';

Future<AppFixture> _openProfile(
  WidgetTester tester, {
  Future<void> Function(AppFixture f)? seed,
}) async {
  final f = AppFixture(tester);
  await f.seedHero();
  await seed?.call(f);
  await f.pump();
  await tester.tap(find.bySemanticsLabel(RegExp('Apri il profilo')));
  await tester.pumpAndSettle();
  return f;
}

AppColors _colors(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(ProfileSheet))).extension<AppColors>()!;

void main() {
  testWidgets('opens from the avatar and shows the hero', (tester) async {
    await _openProfile(
      tester,
      seed: (f) async {
        final habit = await f.addHabit('Lettura');
        await f.complete(habit);
      },
    );

    expect(find.byType(ProfileSheet), findsOneWidget);
    expect(find.text('Profilo'), findsOneWidget);
    expect(find.text('Lorenzo'), findsOneWidget);
    expect(find.text('LIVELLO'), findsOneWidget);
    expect(find.text('20 / 100 EXP · 80 al livello 2'), findsOneWidget);
  });

  testWidgets('a blank name falls back to the localized one', (tester) async {
    final f = AppFixture(tester);
    await tester.runAsync(
      () => f.repo.createHero(
        avatarMode: AvatarMode.initial,
        accent: AccentKey.terracotta,
        theme: ThemeKey.light,
        now: fixtureNow,
        name: '   ',
      ),
    );
    await f.pump();
    await tester.tap(find.bySemanticsLabel(RegExp('Apri il profilo')));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(ProfileSheet),
        matching: find.text('Eroe'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('shows the four stats', (tester) async {
    await _openProfile(
      tester,
      seed: (f) async {
        final habit = await f.addHabit('Lettura');
        await f.addHabit('Corsa');
        await f.addHabit('Vecchia', archived: true);
        await f.complete(habit);
      },
    );

    expect(find.byType(StatCard), findsNWidgets(4));
    expect(find.bySemanticsLabel('1\nCompletamenti totali'), findsOneWidget);
    expect(find.bySemanticsLabel('1\nStreak più lunga'), findsOneWidget);
    expect(find.bySemanticsLabel('2\nHabit attive'), findsOneWidget);
    expect(find.bySemanticsLabel('0\nMedaglie'), findsOneWidget);
  });

  testWidgets('lists the medals of the four tracks', (tester) async {
    await _openProfile(tester);

    await tester.scrollUntilVisible(
      find.byType(MedalProgressRow).last,
      200,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.byType(MedalProgressRow), findsNWidgets(4));
  });

  testWidgets('choosing an accent recolours the app and is saved', (
    tester,
  ) async {
    final f = await _openProfile(tester);
    expect(find.byType(AccentSwatch), findsNWidgets(5));

    await tester.tap(find.text('Salvia'));
    await tester.pumpAndSettle();

    expect(_colors(tester).accent, Palettes.accent(AccentKey.sage));
    final saved = await tester.runAsync(() => f.repo.watchHero().first);
    expect(saved?.accent, AccentKey.sage);
  });

  testWidgets('the selected accent is announced as checked', (tester) async {
    final handle = tester.ensureSemantics();
    await _openProfile(tester);

    expect(
      tester.getSemantics(find.bySemanticsLabel('Terra')),
      matchesSemantics(
        label: 'Terra',
        isButton: true,
        hasCheckedState: true,
        isChecked: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('the dark theme toggle switches and saves the theme', (
    tester,
  ) async {
    final f = await _openProfile(tester);
    expect(_colors(tester).isDark, isFalse);

    await tester.tap(find.widgetWithText(SettingsRow, 'Tema scuro'));
    await tester.pumpAndSettle();

    expect(_colors(tester).isDark, isTrue);
    final saved = await tester.runAsync(() => f.repo.watchHero().first);
    expect(saved?.theme, ThemeKey.dark);
  });

  testWidgets('the saved theme is there when the app starts again', (
    tester,
  ) async {
    final f = AppFixture(tester);
    await f.seedHero();
    await tester.runAsync(
      () => f.repo.updateHeroAppearance(
        heroId: f.hero.id,
        accent: AccentKey.slate,
        theme: ThemeKey.dark,
        now: fixtureNow,
      ),
    );

    await f.pump();

    final colors = Theme.of(tester.element(find.byType(HomeScreen)))
        .extension<AppColors>()!;
    expect(colors.isDark, isTrue);
    expect(colors.accent, Palettes.accent(AccentKey.slate));
  });

  testWidgets('the chevron closes the sheet back to the Home', (tester) async {
    await _openProfile(tester);

    await tester.tap(find.bySemanticsLabel('Chiudi'));
    await tester.pumpAndSettle();

    expect(find.byType(ProfileSheet), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('the sheet follows the language of the device', (tester) async {
    final f = AppFixture(tester);
    await f.seedHero();
    await f.pump(locale: const Locale('en'));
    await tester.tap(find.bySemanticsLabel(RegExp('Open profile')));
    await tester.pumpAndSettle();

    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('LEVEL'), findsOneWidget);
    expect(find.text('Sage'), findsOneWidget);
  });
}
