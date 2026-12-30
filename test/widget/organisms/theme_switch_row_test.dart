import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/data/in_memory_game_repository.dart';
import 'package:levelup/state/game_providers.dart';
import 'package:levelup/state/theme_settings.dart';
import 'package:levelup/ui/organisms/theme_switch_row.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/widget_host.dart';

void main() {
  testWidgets('reflects the theme and switches it', (tester) async {
    final container = ProviderContainer(
      overrides: [
        gameRepositoryProvider.overrideWithValue(InMemoryGameRepository()),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: widgetHost(const ThemeSwitchRow()),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    expect(container.read(themeSettingsProvider).brightness, Brightness.dark);
  });
}
