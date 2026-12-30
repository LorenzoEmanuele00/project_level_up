import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/app/bootstrap.dart';
import 'package:levelup/data/in_memory_game_repository.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/state/game_providers.dart';
import 'package:levelup/state/language_providers.dart';
import 'package:levelup/ui/screens/settings_sheet.dart';

import '../../helpers/app_fixture.dart';

Future<AppFixture> _openSettings(WidgetTester tester) async {
  final f = AppFixture(tester);
  await f.seedHero();
  await f.pump();
  await tester.tap(find.bySemanticsLabel(RegExp('Apri il profilo')));
  await tester.pumpAndSettle();
  await tester.tap(find.bySemanticsLabel(RegExp('Apri le impostazioni')));
  await tester.pumpAndSettle();
  return f;
}

void main() {
  testWidgets('choosing a language changes the app and is saved', (
    tester,
  ) async {
    final f = await _openSettings(tester);
    expect(find.text('Impostazioni'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsSheet), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(
      await tester.runAsync(() => f.repo.watchLanguage().first),
      AppLanguage.en,
    );

    await tester.tap(find.text('Device'));
    await tester.pumpAndSettle();

    expect(find.text('Impostazioni'), findsOneWidget);
  });

  test('the saved language is ready before the first frame', () async {
    final repo = InMemoryGameRepository();
    await repo.updateLanguage(AppLanguage.en, now: DateTime(2026, 3, 2));

    final container = await createAppContainer(
      overrides: [gameRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);

    expect(container.read(languageProvider).value, AppLanguage.en);
  });
}
