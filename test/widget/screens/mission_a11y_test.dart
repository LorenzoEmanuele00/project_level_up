import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/app/router.dart';
import 'package:levelup/ui/molecules/metric_card.dart';
import 'package:levelup/ui/screens/home_screen.dart';

import '../../helpers/app_fixture.dart';

Future<void> _openMission(WidgetTester tester, {double textScale = 1}) async {
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final f = AppFixture(tester);
  await f.seedHero();
  await f.complete(await f.addHabit('Lettura'));
  await f.pump();
  final container = ProviderScope.containerOf(
    tester.element(find.byType(HomeScreen)),
  );
  unawaited(container.read(routerProvider).push(AppRoutes.mission));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('each day of a chart is read with what it counts', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _openMission(tester);

    final values = [
      for (final node in find.semantics.byLabel('giovedì').evaluate())
        node.value,
    ];

    expect(values, ['1 completamento', '20 EXP']);
    handle.dispose();
  });

  testWidgets('two metrics share a row at the usual text size', (tester) async {
    await _openMission(tester);

    final cards = find.byType(MetricCard);
    expect(
      tester.getTopLeft(cards.at(0)).dy,
      tester.getTopLeft(cards.at(1)).dy,
    );
  });

  testWidgets('with large text each metric has the whole width', (
    tester,
  ) async {
    await _openMission(tester, textScale: 2);

    final cards = find.byType(MetricCard);
    expect(
      tester.getTopLeft(cards.at(0)).dx,
      tester.getTopLeft(cards.at(1)).dx,
    );
    expect(
      tester.getTopLeft(cards.at(1)).dy,
      greaterThan(tester.getBottomLeft(cards.at(0)).dy),
    );
    expect(tester.takeException(), isNull);
  });
}
