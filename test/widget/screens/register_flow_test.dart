import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/theme/icons.dart';
import 'package:levelup/theme/palettes.dart';
import 'package:levelup/theme/theme.dart';
import 'package:levelup/ui/atoms/accent_swatch.dart';
import 'package:levelup/ui/atoms/avatar.dart';
import 'package:levelup/ui/atoms/icon_cell.dart';
import 'package:levelup/ui/atoms/step_segments.dart';
import 'package:levelup/ui/molecules/class_card.dart';
import 'package:levelup/ui/molecules/starter_habit_card.dart';
import 'package:levelup/ui/screens/home_screen.dart';
import 'package:levelup/ui/screens/register/register_flow.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app_fixture.dart';

Future<AppFixture> _start(WidgetTester tester, {Locale? locale}) async {
  final app = AppFixture(tester);
  await app.pump(locale: locale ?? const Locale('it'));
  return app;
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

Future<void> _goToLastStep(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await _tap(tester, 'Avanti');
  }
  await _tap(tester, 'Quasi fatto');
}

int _segmentsStep(WidgetTester tester) =>
    tester.widget<StepSegments>(find.byType(StepSegments)).step;

void main() {
  testWidgets('step 1 asks for the name, with no way back', (tester) async {
    await _start(tester);

    expect(find.text('PASSO 1 · IL TUO EROE'), findsOneWidget);
    expect(find.text('Come ti chiami, eroe?'), findsOneWidget);
    expect(
      find.text('Il nome con cui salirai di livello. Facoltativo.'),
      findsOneWidget,
    );
    expect(find.text('Il tuo nome eroe'), findsOneWidget);
    expect(find.bySemanticsLabel('Indietro'), findsNothing);
    expect(_segmentsStep(tester), 1);
  });

  testWidgets('the five steps follow one another', (tester) async {
    await _start(tester);

    for (final (title, cta) in [
      ('Come ti chiami, eroe?', 'Avanti'),
      ('Dai un volto al tuo eroe', 'Avanti'),
      ('Scegli la tua classe', 'Avanti'),
      ('Le tue prime habit', 'Quasi fatto'),
    ]) {
      expect(find.text(title), findsOneWidget);
      await _tap(tester, cta);
    }

    expect(find.text('Salva i tuoi progressi'), findsOneWidget);
    expect(
      find.text(
        'Per ora i progressi restano su questo telefono. Potrai creare un '
        'account più avanti.',
      ),
      findsOneWidget,
    );
    expect(find.text('Salta per ora'), findsOneWidget);
    expect(find.text('Avanti'), findsNothing);
    expect(_segmentsStep(tester), 5);
  });

  testWidgets('back and the Android back go to the previous step', (
    tester,
  ) async {
    await _start(tester);
    await tester.enterText(find.byType(TextField), 'Ada');
    await _tap(tester, 'Avanti');
    await _tap(tester, 'Avanti');

    await tester.tap(find.bySemanticsLabel('Indietro'));
    await tester.pumpAndSettle();
    expect(find.text('Dai un volto al tuo eroe'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Come ti chiami, eroe?'), findsOneWidget);
    expect(find.text('Ada'), findsOneWidget);
  });

  testWidgets('name then skip creates the hero and opens the Home', (
    tester,
  ) async {
    final app = await _start(tester);
    await tester.enterText(find.byType(TextField), '  Ada ');
    await _goToLastStep(tester);

    await _tap(tester, 'Salta per ora');

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(RegisterFlow), findsNothing);
    final hero = (await tester.runAsync(() => app.repo.watchHero().first))!;
    expect((hero.name, hero.level, hero.theme), ('Ada', 1, ThemeKey.light));
  });

  testWidgets('the CTA stays above the keyboard', (tester) async {
    await _start(tester);
    tester.view.physicalSize = const Size(320, 568);
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(tester.getRect(find.text('Avanti')).bottom, lessThan(568 - 260));
  });

  testWidgets('the steps are translated', (tester) async {
    await _start(tester, locale: const Locale('en'));

    expect(find.text('What is your name, hero?'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets('step 4 lists the catalogue and counts the selection', (
    tester,
  ) async {
    await _start(tester);
    for (var i = 0; i < 3; i++) {
      await _tap(tester, 'Avanti');
    }

    expect(find.byType(StarterHabitCard), findsNWidgets(8));
    expect(find.text('0 selezionate'), findsOneWidget);
    expect(find.text('+40 EXP · Difficile'), findsOneWidget);

    await _tap(tester, 'Corsa');
    expect(find.text('1 selezionata'), findsOneWidget);
    await _tap(tester, 'Bere acqua');
    expect(find.text('2 selezionate'), findsOneWidget);
    await _tap(tester, 'Corsa');
    expect(find.text('1 selezionata'), findsOneWidget);
  });

  testWidgets('the chosen habits are on the Home, named in the language', (
    tester,
  ) async {
    final app = await _start(tester, locale: const Locale('en'));
    for (var i = 0; i < 3; i++) {
      await _tap(tester, 'Next');
    }
    await _tap(tester, 'Sleep early');
    await _tap(tester, 'Drink water');
    await _tap(tester, 'Almost done');

    await _tap(tester, 'Skip for now');

    final habits = (await tester.runAsync(() => app.repo.watchHabits().first))!;
    expect(habits.map((h) => h.name), ['Drink water', 'Sleep early']);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('with no habit chosen the first three are created', (
    tester,
  ) async {
    final app = await _start(tester);
    await _goToLastStep(tester);

    await _tap(tester, 'Salta per ora');

    final habits = (await tester.runAsync(() => app.repo.watchHabits().first))!;
    expect(habits.map((h) => h.name), [
      'Allenamento',
      'Lettura 20 min',
      'Meditazione',
    ]);
  });

  testWidgets('step 2 previews the initial, or the chosen icon', (
    tester,
  ) async {
    final app = await _start(tester);
    await tester.enterText(find.byType(TextField), 'zoe');
    await _tap(tester, 'Avanti');

    Avatar preview() => tester.widget<Avatar>(find.byType(Avatar));
    expect((preview().name, preview().size), ('zoe', AvatarSize.large));
    expect(preview().mode, AvatarMode.initial);
    expect(find.byType(IconCell), findsNothing);

    await _tap(tester, 'Icona');

    expect(find.byType(IconCell), findsNWidgets(AppIcons.picker.length));
    expect((preview().mode, preview().icon), (AvatarMode.icon, 'target'));

    await tester.tap(
      find.bySemanticsLabel('Icona 1 di ${AppIcons.picker.length}'),
    );
    await tester.pumpAndSettle();
    expect(preview().icon, 'gym');

    for (var i = 0; i < 2; i++) {
      await _tap(tester, 'Avanti');
    }
    await _tap(tester, 'Quasi fatto');
    await _tap(tester, 'Salta per ora');

    final hero = (await tester.runAsync(() => app.repo.watchHero().first))!;
    expect((hero.avatarMode, hero.avatarIcon), (AvatarMode.icon, 'gym'));
  });

  testWidgets('the accent changes the theme at once and is kept', (
    tester,
  ) async {
    final app = await _start(tester);
    await _tap(tester, 'Avanti');
    expect(find.byType(AccentSwatch), findsNWidgets(5));

    await _tap(tester, 'Ardesia');

    expect(
      tester.element(find.byType(RegisterFlow)).colors.accent,
      Palettes.accent(AccentKey.slate),
    );
    for (var i = 0; i < 2; i++) {
      await _tap(tester, 'Avanti');
    }
    await _tap(tester, 'Quasi fatto');
    await _tap(tester, 'Salta per ora');

    final hero = (await tester.runAsync(() => app.repo.watchHero().first))!;
    expect(hero.accent, AccentKey.slate);
    expect(
      tester.element(find.byType(HomeScreen)).colors.accent,
      Palettes.accent(AccentKey.slate),
    );
  });

  testWidgets('a class sets the accent and preselects its habits', (
    tester,
  ) async {
    final app = await _start(tester);
    await _tap(tester, 'Avanti');
    await _tap(tester, 'Avanti');
    expect(find.byType(ClassCard), findsNWidgets(5));

    await _tap(tester, 'Studioso');
    expect(
      tester.element(find.byType(RegisterFlow)).colors.accent,
      Palettes.accent(AccentKey.slate),
    );

    await _tap(tester, 'Avanti');
    expect(find.text('2 selezionate'), findsOneWidget);
    await _tap(tester, 'Quasi fatto');
    await _tap(tester, 'Salta per ora');

    final hero = (await tester.runAsync(() => app.repo.watchHero().first))!;
    expect(hero.heroClass, HeroClass.scholar);
  });

  testWidgets('with no name the preview shows the localized initial', (
    tester,
  ) async {
    await _start(tester, locale: const Locale('en'));
    await tester.enterText(find.byType(TextField), ' \u200B ');
    await _tap(tester, 'Next');

    expect(tester.widget<Avatar>(find.byType(Avatar)).name, 'Hero');
    expect(
      find.descendant(of: find.byType(Avatar), matching: find.text('H')),
      findsOneWidget,
    );
  });

  testWidgets('the preview shows the initial that will be saved', (
    tester,
  ) async {
    await _start(tester);
    await tester.enterText(find.byType(TextField), '\u202Ezoe');
    await _tap(tester, 'Avanti');

    expect(tester.widget<Avatar>(find.byType(Avatar)).name, 'zoe');
  });
}
