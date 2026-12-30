import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:levelup/app/router.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/habit_name.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/state/habit_form.dart';
import 'package:levelup/state/habit_providers.dart';
import 'package:levelup/ui/screens/habit_form_screen.dart';
import 'package:levelup/ui/screens/home_screen.dart';

import '../../helpers/app_fixture.dart';
import '../../helpers/widget_host.dart';
import '../../unit/domain/support/fixtures.dart';

/// Opens [path] over the Home, the way the app does with a push.
Future<void> _push(WidgetTester tester, String path) async {
  final context = tester.element(find.byType(HomeScreen));
  unawaited(GoRouter.of(context).push(path));
  await tester.pumpAndSettle();
}

class _Loaded extends Notifier<AsyncValue<Habit?>> {
  _Loaded(this.first);

  final AsyncValue<Habit?> first;

  @override
  AsyncValue<Habit?> build() => first;

  void reload() => state = const AsyncLoading();
}

Future<AppFixture> _openNew(WidgetTester tester) async {
  final f = AppFixture(tester);
  await f.seedHero();
  await f.pump();
  await _push(tester, AppRoutes.habitNew);
  return f;
}

Future<(AppFixture, Habit)> _openEdit(WidgetTester tester) async {
  final f = AppFixture(tester);
  await f.seedHero();
  final habit = await f.addHabit('Leggere');
  await f.pump();
  await _push(tester, AppRoutes.habitEdit(habit.id));
  return (f, habit);
}

HabitFormState _formState(WidgetTester tester, String? habitId) =>
    ProviderScope.containerOf(tester.element(find.byType(HabitFormScreen)))
        .read(habitFormControllerProvider(habitId));

Future<List<Habit>> _saved(WidgetTester tester, AppFixture f) async =>
    (await tester.runAsync(
      () => f.repo.watchHabits(includeArchived: true).first,
    ))!;

void main() {
  group('a new habit', () {
    testWidgets('shows the title, the fields and the EXP note', (tester) async {
      await _openNew(tester);

      expect(find.byType(HabitFormScreen), findsOneWidget);
      expect(find.text('Nuova habit'), findsOneWidget);
      expect(find.text('Annulla'), findsOneWidget);
      expect(find.text('Salva'), findsOneWidget);
      expect(find.text('NOME HABIT'), findsOneWidget);
      expect(find.text('COLORE'), findsOneWidget);
      expect(find.text('ICONA'), findsOneWidget);
      expect(find.text('DIFFICOLTÀ'), findsOneWidget);
      expect(find.text('FREQUENZA'), findsOneWidget);
      expect(
        find.textContaining("L'EXP è fissa per difficoltà"),
        findsOneWidget,
      );
    });

    testWidgets('starts with the default choices', (tester) async {
      await _openNew(tester);

      final draft = _formState(tester, null).draft;
      expect(draft, HabitDraft.initial);
    });

    testWidgets('does not show the frequency note', (tester) async {
      await _openNew(tester);

      await tester.tap(find.text('3x/sett'));
      await tester.pump();

      expect(find.textContaining('settimana in corso'), findsNothing);
    });

    testWidgets('each control changes its choice', (tester) async {
      await _openNew(tester);

      await tester.tap(find.bySemanticsLabel('Corsa'));
      await tester.tap(find.text('Oro'));
      await tester.tap(find.text('Difficile'));
      await tester.tap(find.text('3x/sett'));
      await tester.pump();

      final draft = _formState(tester, null).draft;
      expect(draft.icon, 'run');
      expect(draft.hue, HabitHue.gold);
      expect(draft.difficulty, Difficulty.hard);
      expect(draft.frequency, Frequency.x3);
    });

    testWidgets('the name field takes at most the maximum length', (
      tester,
    ) async {
      await _openNew(tester);

      await tester.enterText(find.byType(EditableText), 'a' * 60);
      await tester.pump();

      expect(_formState(tester, null).draft.name, 'a' * maxHabitNameLength);
    });

    testWidgets('save creates the habit and closes the form', (tester) async {
      final f = await _openNew(tester);
      await tester.enterText(find.byType(EditableText), 'Corsa');
      await tester.tap(find.bySemanticsLabel('Corsa'));
      await tester.tap(find.text('Difficile'));
      await tester.pump();

      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();

      expect(find.byType(HabitFormScreen), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);
      final habit = (await _saved(tester, f)).single;
      expect(habit.name, 'Corsa');
      expect(habit.icon, 'run');
      expect(habit.difficulty, Difficulty.hard);
      expect(habit.frequency, Frequency.daily);
      expect(habit.hue, HabitHue.teal);
    });

    testWidgets('an empty name is saved as "Nuova habit"', (tester) async {
      final f = await _openNew(tester);

      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();

      expect((await _saved(tester, f)).single.name, 'Nuova habit');
    });

    testWidgets('does not overflow with large text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await _openNew(tester);

      expect(tester.takeException(), isNull);
    });
  });

  group('on a phone-sized screen', () {
    testWidgets('the frequency is reachable by scrolling', (tester) async {
      await _openNew(tester);
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('3x/sett'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('3x/sett'));
      await tester.pump();

      expect(_formState(tester, null).draft.frequency, Frequency.x3);
    });
  });

  group('leaving the form', () {
    testWidgets('cancel without changes closes at once', (tester) async {
      final f = await _openNew(tester);

      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();

      expect(find.byType(HabitFormScreen), findsNothing);
      expect(await _saved(tester, f), isEmpty);
    });

    testWidgets('cancel with changes asks before discarding', (tester) async {
      await _openNew(tester);
      await tester.enterText(find.byType(EditableText), 'Corsa');

      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();

      expect(find.text('Scartare le modifiche?'), findsOneWidget);
      expect(find.byType(HabitFormScreen), findsOneWidget);
    });

    testWidgets('the discard dialog scrolls on a short screen with big text', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _openNew(tester);
      tester.view.physicalSize = const Size(390, 420);
      await tester.enterText(find.byType(EditableText), 'Corsa');
      await tester.pump();

      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();

      expect(find.text('Scartare le modifiche?'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('"Continua a modificare" keeps the form and the changes', (
      tester,
    ) async {
      await _openNew(tester);
      await tester.enterText(find.byType(EditableText), 'Corsa');
      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Continua a modificare'));
      await tester.pumpAndSettle();

      expect(find.text('Scartare le modifiche?'), findsNothing);
      expect(find.byType(HabitFormScreen), findsOneWidget);
      expect(_formState(tester, null).draft.name, 'Corsa');
    });

    testWidgets('"Scarta" closes the form without saving', (tester) async {
      final f = await _openNew(tester);
      await tester.enterText(find.byType(EditableText), 'Corsa');
      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Scarta'));
      await tester.pumpAndSettle();

      expect(find.byType(HabitFormScreen), findsNothing);
      expect(await _saved(tester, f), isEmpty);
    });

    testWidgets('the system back asks too when there are changes', (
      tester,
    ) async {
      await _openNew(tester);
      await tester.enterText(find.byType(EditableText), 'Corsa');
      await tester.pump();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Scartare le modifiche?'), findsOneWidget);
      expect(find.byType(HabitFormScreen), findsOneWidget);
    });

    testWidgets('the system back closes at once without changes', (
      tester,
    ) async {
      await _openNew(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(HabitFormScreen), findsNothing);
    });
  });

  group('an existing habit', () {
    testWidgets('opens with its values', (tester) async {
      final (_, habit) = await _openEdit(tester);

      expect(find.text('Modifica habit'), findsOneWidget);
      expect(find.text('Leggere'), findsOneWidget);
      final draft = _formState(tester, habit.id).draft;
      expect(draft.name, 'Leggere');
      expect(draft.icon, 'book');
      expect(draft.difficulty, Difficulty.medium);
      expect(draft.frequency, Frequency.daily);
      expect(draft.hue, HabitHue.teal);
    });

    testWidgets('keeps what was typed while the habit reloads', (tester) async {
      final habit = habitFixture();
      final loaded = NotifierProvider<_Loaded, AsyncValue<Habit?>>(
        () => _Loaded(AsyncData(habit)),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            habitProvider.overrideWith((ref, id) => ref.watch(loaded)),
          ],
          child: widgetHost(HabitFormScreen(habitId: habit.id, onClose: () {})),
        ),
      );
      await tester.enterText(find.byType(EditableText), 'Scrivere');

      ProviderScope.containerOf(tester.element(find.byType(HabitFormScreen)))
          .read(loaded.notifier)
          .reload();
      await tester.pump();

      expect(find.text('Scrivere'), findsOneWidget);
    });

    testWidgets('shows the frequency note only while it is changed', (
      tester,
    ) async {
      await _openEdit(tester);
      expect(find.textContaining('settimana in corso'), findsNothing);

      await tester.tap(find.text('3x/sett'));
      await tester.pump();
      expect(find.textContaining('settimana in corso'), findsOneWidget);

      await tester.tap(find.text('Ogni giorno'));
      await tester.pump();
      expect(find.textContaining('settimana in corso'), findsNothing);
    });

    testWidgets('save changes the habit and keeps its id', (tester) async {
      final (f, habit) = await _openEdit(tester);
      await tester.enterText(find.byType(EditableText), 'Studiare');
      await tester.tap(find.text('Difficile'));
      await tester.tap(find.text('3x/sett'));
      await tester.pump();

      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();

      expect(find.byType(HabitFormScreen), findsNothing);
      final stored = (await _saved(tester, f)).single;
      expect(stored.id, habit.id);
      expect(stored.name, 'Studiare');
      expect(stored.difficulty, Difficulty.hard);
      expect(stored.frequency, Frequency.x3);
    });
  });

  group('a habit that does not exist', () {
    testWidgets('says so and closes with the button', (tester) async {
      final f = AppFixture(tester);
      await f.seedHero();
      await f.pump();
      await _push(tester, AppRoutes.habitEdit('nope'));

      expect(find.text('Questa habit non esiste più.'), findsOneWidget);
      expect(find.text('Salva'), findsNothing);

      await tester.tap(find.text('Chiudi'));
      await tester.pumpAndSettle();

      expect(find.byType(HabitFormScreen), findsNothing);
    });
  });
}
