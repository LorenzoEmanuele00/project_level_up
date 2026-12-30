import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/theme/tokens.dart';
import 'package:levelup/ui/atoms/app_icon.dart';
import 'package:levelup/ui/atoms/swatch_tile.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/widget_host.dart';

Widget _tile({required bool selected, VoidCallback? onTap}) => Center(
  child: SizedBox(
    width: 56,
    child: SwatchTile(
      color: const Color(0xFF336699),
      label: 'Sage',
      selected: selected,
      onTap: onTap ?? () {},
    ),
  ),
);

void main() {
  testWidgets('is at least as large as the smallest touch target', (
    tester,
  ) async {
    await tester.pumpWidget(widgetHost(_tile(selected: false)));

    final size = tester.getSize(find.byType(SwatchTile));

    expect(size.width, greaterThanOrEqualTo(AppSizes.minTapTarget));
    expect(size.height, greaterThanOrEqualTo(AppSizes.minTapTarget));
  });

  testWidgets('shows a check only when selected', (tester) async {
    await tester.pumpWidget(widgetHost(_tile(selected: false)));
    expect(find.byType(AppIcon), findsNothing);

    await tester.pumpWidget(widgetHost(_tile(selected: true)));
    expect(find.byType(AppIcon), findsOneWidget);
  });

  testWidgets('a tap chooses it', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      widgetHost(_tile(selected: false, onTap: () => taps++)),
    );

    await tester.tap(find.text('Sage'));

    expect(taps, 1);
  });
}
