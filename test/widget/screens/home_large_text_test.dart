import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/ui/atoms/points_pill.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app_fixture.dart';

void main() {
  testWidgets('the whole Home fits a narrow screen with large text', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final f = AppFixture(tester);
    await f.seedHero();
    await f.addHabit('Allenamento molto lungo');
    await f.addHabit('Lettura');
    await f.addHabit('Meditazione');
    await f.pump();
    tester.view.physicalSize = const Size(320, 700);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(find.byType(PointsPill)).right,
      lessThanOrEqualTo(320),
    );
  });
}
