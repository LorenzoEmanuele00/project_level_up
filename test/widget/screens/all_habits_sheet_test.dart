import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/ui/atoms/icon_tile.dart';
import 'package:levelup/ui/molecules/empty_state.dart';
import 'package:levelup/ui/molecules/habit_tile.dart';
import 'package:levelup/ui/screens/all_habits_sheet.dart';
import 'package:levelup/ui/screens/habit_form_screen.dart';
import 'package:levelup/ui/screens/habit_detail_sheet.dart';
import 'package:levelup/ui/screens/home_screen.dart';

import '../../helpers/app_fixture.dart';

Future<AppFixture> _openList(
  WidgetTester tester, {
  Future<void> Function(AppFixture f)? seed,
}) async {
  final f = AppFixture(tester);
  await f.seedHero();
  await seed?.call(f);
  await f.pump();
  await tester.tap(find.text('Vedi tutte'));
  await tester.pumpAndSettle();
  return f;
}

void main() {
  testWidgets('lists the active habits, even those not due today', (
    tester,
  ) async {
    await _openList(
      tester,
      seed: (f) async {
        await f.addHabit('Leggere');
        final run = await f.addHabit('Correre', frequency: Frequency.x2);
        await f.complete(run);
        await f.addHabit('Vecchia', archived: true);
      },
    );

    expect(find.byType(AllHabitsSheet), findsOneWidget);
    expect(find.text('Tutte le habit'), findsOneWidget);
    expect(find.text('Leggere'), findsOneWidget);
    expect(find.text('Correre'), findsOneWidget);
    expect(find.text('Vecchia'), findsNothing);
    expect(find.text('Ogni giorno · Media'), findsOneWidget);
  });

  testWidgets('the toggle shows the archived habits with a restore action', (
    tester,
  ) async {
    await _openList(
      tester,
      seed: (f) async {
        await f.addHabit('Leggere');
        await f.addHabit('Vecchia', archived: true);
      },
    );

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(find.text('Vecchia'), findsOneWidget);
    expect(find.text('Archiviata'), findsOneWidget);
    expect(find.text('Ripristina'), findsOneWidget);
  });

  testWidgets('restoring a habit brings it back to the Home', (tester) async {
    await _openList(
      tester,
      seed: (f) async => f.addHabit('Vecchia', archived: true),
    );
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ripristina'));
    await tester.pumpAndSettle();

    expect(find.text('Ripristina'), findsNothing);
    expect(find.text('Archiviata'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Chiudi'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(HabitTile), findsOneWidget);
  });

  testWidgets('a row opens the habit detail', (tester) async {
    await _openList(tester, seed: (f) async => f.addHabit('Leggere'));

    await tester.tap(find.text('Leggere'));
    await tester.pumpAndSettle();

    expect(find.byType(HabitDetailSheet), findsOneWidget);
  });

  testWidgets('archiving from the detail removes the row from the list', (
    tester,
  ) async {
    await _openList(tester, seed: (f) async => f.addHabit('Leggere'));
    await tester.tap(find.text('Leggere'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Archivia'));
    await tester.pumpAndSettle();

    expect(find.byType(HabitDetailSheet), findsNothing);
    expect(find.text('Leggere'), findsNothing);
    expect(find.byType(EmptyState), findsOneWidget);
  });

  testWidgets('a double tap on Archivia closes only the detail', (
    tester,
  ) async {
    await _openList(tester, seed: (f) async => f.addHabit('Leggere'));
    await tester.tap(find.text('Leggere'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Archivia'));
    await tester.tap(find.text('Archivia'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byType(HabitDetailSheet), findsNothing);
    expect(find.byType(AllHabitsSheet), findsOneWidget);
  });

  testWidgets('the detail of an archived habit offers restore, not archive', (
    tester,
  ) async {
    await _openList(
      tester,
      seed: (f) async => f.addHabit('Vecchia', archived: true),
    );
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Vecchia'));
    await tester.pumpAndSettle();

    expect(find.byType(HabitDetailSheet), findsOneWidget);
    expect(find.text('Archivia'), findsNothing);
    expect(find.text('Ripristina'), findsNWidgets(2));
    await tester.tap(find.text('Completa ora'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Già completata oggi'), findsNothing);
  });

  testWidgets('with no habits it shows the empty state', (tester) async {
    await _openList(tester);

    expect(find.byType(EmptyState), findsOneWidget);
    expect(find.text('Nessuna habit'), findsOneWidget);
  });

  testWidgets('"+" opens the new habit form', (tester) async {
    await _openList(tester);

    await tester.tap(find.bySemanticsLabel('Nuova habit'));
    await tester.pumpAndSettle();

    expect(find.byType(HabitFormScreen), findsOneWidget);
    expect(find.text('Nuova habit'), findsWidgets);
  });

  testWidgets('the chevron goes back to the Home', (tester) async {
    await _openList(tester);

    await tester.tap(find.bySemanticsLabel('Chiudi'));
    await tester.pumpAndSettle();

    expect(find.byType(AllHabitsSheet), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('is localized in English', (tester) async {
    final f = AppFixture(tester);
    await f.seedHero();
    await f.addHabit('Read');
    await f.pump(locale: const Locale('en'));
    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();

    expect(find.text('All habits'), findsOneWidget);
    expect(find.text('Show archived'), findsOneWidget);
  });

  testWidgets('an archived row dims its icon, not its text', (tester) async {
    await _openList(
      tester,
      seed: (f) async => f.addHabit('Vecchia', archived: true),
    );
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    Finder dimmed(Finder child) => find.ancestor(
      of: child,
      matching: find.byWidgetPredicate((w) => w is Opacity && w.opacity < 1),
    );
    expect(dimmed(find.text('Vecchia')), findsNothing);
    expect(dimmed(find.text('Archiviata')), findsNothing);
    expect(dimmed(find.byType(IconTile)), findsOneWidget);
  });
}
