import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/state/habit_providers.dart';
import 'package:levelup/ui/molecules/habit_tile.dart';
import 'package:levelup/ui/overlays/exp_overlay.dart';
import 'package:levelup/ui/screens/coming_soon_sheet.dart';
import 'package:levelup/ui/screens/habit_detail_sheet.dart';

import '../../helpers/app_fixture.dart';
import '../../helpers/widget_host.dart';

Future<AppFixture> _openFromHome(
  WidgetTester tester, {
  bool done = false,
}) async {
  final f = AppFixture(tester);
  await f.seedHero();
  final habit = await f.addHabit('Leggere', frequency: Frequency.x3);
  if (done) await f.complete(habit);
  await f.pump();
  await tester.tap(find.text('Leggere'));
  await tester.pumpAndSettle();
  return f;
}

Finder _inSheet(String text) => find.descendant(
  of: find.byType(HabitDetailSheet),
  matching: find.text(text),
);

class _OpenButton extends StatelessWidget {
  const _OpenButton({required this.habitId});

  final String habitId;

  @override
  Widget build(BuildContext context) => ElevatedButton(
    onPressed: () => unawaited(showHabitDetail(context, habitId)),
    child: const Text('Apri'),
  );
}

void main() {
  testWidgets('a habit that does not exist closes the sheet by itself', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          habitProvider('nope').overrideWithValue(const AsyncData(null)),
        ],
        child: widgetHost(const _OpenButton(habitId: 'nope')),
      ),
    );

    await tester.tap(find.text('Apri'));
    await tester.pumpAndSettle();

    expect(find.byType(HabitDetailSheet), findsNothing);
  });

  testWidgets('a failed load shows the error message in the sheet', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          habitProvider('bad')
              .overrideWithValue(AsyncError(StateError('x'), StackTrace.empty)),
        ],
        child: widgetHost(const _OpenButton(habitId: 'bad')),
      ),
    );

    await tester.tap(find.text('Apri'));
    await tester.pumpAndSettle();

    expect(find.text('Impossibile caricare le habit'), findsOneWidget);
  });

  testWidgets('a tap on the tile body opens the detail with its facts', (
    tester,
  ) async {
    await _openFromHome(tester);

    expect(find.byType(HabitDetailSheet), findsOneWidget);
    expect(find.text('3x/sett · Media'), findsOneWidget);
    expect(find.text('20'), findsOneWidget);
    expect(_inSheet('EXP PER VOLTA'), findsOneWidget);
    expect(_inSheet('STREAK'), findsOneWidget);
    expect(_inSheet('TOTALI'), findsOneWidget);
    expect(find.text('Completa ora'), findsOneWidget);
    expect(find.text('Modifica'), findsOneWidget);
    expect(find.text('Archivia'), findsOneWidget);
  });

  testWidgets('a double tap on the tile opens the detail only once', (
    tester,
  ) async {
    final f = AppFixture(tester);
    await f.seedHero();
    await f.addHabit('Leggere');
    await f.pump();

    await tester.tap(find.text('Leggere'));
    await tester.tap(find.text('Leggere'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byType(HabitDetailSheet), findsOneWidget);
    await tester.tapAt(const Offset(195, 40));
    await tester.pumpAndSettle();
    expect(find.byType(HabitDetailSheet), findsNothing);
  });

  testWidgets('"Completa ora" completes the habit and shows the EXP overlay', (
    tester,
  ) async {
    await _openFromHome(tester);

    await tester.tap(find.text('Completa ora'));
    await tester.pumpAndSettle();

    expect(find.byType(ExpOverlay), findsOneWidget);
  });

  testWidgets('once completed the call to action is disabled', (tester) async {
    final f = await _openFromHome(tester);

    await tester.tap(find.text('Completa ora'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continua'));
    await tester.pumpAndSettle();

    expect(find.text('Già completata oggi'), findsOneWidget);
    await tester.tap(find.text('Già completata oggi'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(ExpOverlay), findsNothing);
    expect(f.repo, isNotNull);
  });

  testWidgets('a habit already done today opens with the call disabled', (
    tester,
  ) async {
    await _openFromHome(tester, done: true);

    expect(find.text('Già completata oggi'), findsOneWidget);
    expect(find.text('Completa ora'), findsNothing);
  });

  testWidgets('"Archivia" closes the sheet and the habit leaves the Home', (
    tester,
  ) async {
    await _openFromHome(tester);

    await tester.tap(find.text('Archivia'));
    await tester.pumpAndSettle();

    expect(find.byType(HabitDetailSheet), findsNothing);
    expect(find.byType(HabitTile), findsNothing);
  });

  testWidgets('"Modifica" closes the sheet and opens the edit placeholder', (
    tester,
  ) async {
    await _openFromHome(tester);

    await tester.tap(find.text('Modifica'));
    await tester.pumpAndSettle();

    expect(find.byType(HabitDetailSheet), findsNothing);
    expect(find.byType(ComingSoonSheet), findsOneWidget);
    expect(find.text('Modifica habit'), findsOneWidget);
  });

  testWidgets('a tap on the scrim closes the sheet', (tester) async {
    await _openFromHome(tester);

    await tester.tapAt(const Offset(195, 40));
    await tester.pumpAndSettle();

    expect(find.byType(HabitDetailSheet), findsNothing);
  });
}
