import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/data/in_memory_game_repository.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/ui/atoms/icon_cell.dart';
import 'package:levelup/ui/screens/profile_edit_screen.dart';
import 'package:levelup/ui/screens/settings_sheet.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app_fixture.dart';

class _FailingRepository extends InMemoryGameRepository {
  @override
  Future<GameHero> updateHeroProfile({
    required String heroId,
    required AvatarMode avatarMode,
    required DateTime now,
    String? name,
    String? avatarIcon,
  }) => Future.error(StateError('disk full'));
}

Future<AppFixture> _openForm(
  WidgetTester tester, {
  InMemoryGameRepository? repository,
}) async {
  final f = AppFixture(tester, repository: repository);
  await f.seedHero();
  await f.pump();
  await tester.tap(find.bySemanticsLabel(RegExp('Apri il profilo')));
  await tester.pumpAndSettle();
  await tester.tap(find.bySemanticsLabel(RegExp('Apri le impostazioni')));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Nome e avatar'));
  await tester.pumpAndSettle();
  return f;
}

Future<GameHero> _saved(WidgetTester tester, AppFixture f) async =>
    (await tester.runAsync(() => f.repo.watchHero().first))!;

void main() {
  testWidgets('opens from Settings with the current name', (tester) async {
    await _openForm(tester);

    expect(find.byType(ProfileEditScreen), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'Lorenzo',
    );
  });

  testWidgets('saves a new name and icon and goes back', (tester) async {
    final f = await _openForm(tester);

    await tester.enterText(find.byType(TextField), '  Grace  ');
    await tester.tap(find.text('Icona'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(IconCell).at(1));
    await tester.tap(find.text('Salva'));
    await tester.pumpAndSettle();

    final hero = await _saved(tester, f);
    expect((hero.name, hero.avatarMode), ('Grace', AvatarMode.icon));
    expect(hero.avatarIcon, isNotNull);
    expect(find.byType(ProfileEditScreen), findsNothing);
    expect(find.byType(SettingsSheet), findsOneWidget);
  });

  testWidgets('Annulla changes nothing', (tester) async {
    final f = await _openForm(tester);

    await tester.enterText(find.byType(TextField), 'Grace');
    await tester.tap(find.text('Annulla'));
    await tester.pumpAndSettle();

    expect((await _saved(tester, f)).name, 'Lorenzo');
    expect(find.byType(ProfileEditScreen), findsNothing);
  });

  testWidgets('a failed save says so and stays on the form', (tester) async {
    final reports = <FlutterErrorDetails>[];
    final previous = FlutterError.onError;
    await _openForm(tester, repository: _FailingRepository());
    FlutterError.onError = reports.add;

    await tester.tap(find.text('Salva'));
    await tester.pumpAndSettle();
    FlutterError.onError = previous;

    expect(find.byType(ProfileEditScreen), findsOneWidget);
    expect(
      find.text('Non è stato possibile salvare. Riprova.'),
      findsOneWidget,
    );
    expect(reports, hasLength(1));
  });
}
