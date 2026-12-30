import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/ui/molecules/redeemed_row.dart';

import '../../helpers/widget_host.dart';

final _redemption = Redemption(
  id: 'x',
  rewardName: 'Cuffie nuove',
  cost: 60,
  levelAt: 4,
  at: DateTime(2026, 6, 28, 18),
);

Widget _row({Locale locale = const Locale('it')}) => widgetHost(
  SizedBox(width: 340, child: RedeemedRow(redemption: _redemption)),
  locale: locale,
);

void main() {
  testWidgets('shows the name, the day and level, and the cost paid', (
    tester,
  ) async {
    await tester.pumpWidget(_row());

    expect(find.text('Cuffie nuove'), findsOneWidget);
    expect(find.text('28 giu · Liv. 4'), findsOneWidget);
    expect(find.text('−60'), findsOneWidget);
  });

  testWidgets('formats the date in English', (tester) async {
    await tester.pumpWidget(_row(locale: const Locale('en')));

    expect(find.text('Jun 28 · Lvl 4'), findsOneWidget);
  });

  forBothThemes('builds in both themes without overflow', (
    tester,
    brightness,
  ) async {
    await tester.pumpWidget(
      widgetHost(
        SizedBox(width: 200, child: RedeemedRow(redemption: _redemption)),
        brightness: brightness,
        textScale: 1.5,
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
