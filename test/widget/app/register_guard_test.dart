import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/app/router.dart';
import 'package:levelup/data/in_memory_game_repository.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/ui/screens/home_screen.dart';
import 'package:levelup/ui/screens/register/register_flow.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app_fixture.dart';

class _SilentRepository extends InMemoryGameRepository {
  @override
  Stream<GameHero?> watchHero() => StreamController<GameHero?>().stream;
}

class _BrokenRepository extends InMemoryGameRepository {
  @override
  Stream<GameHero?> watchHero() => Stream.error(StateError('disk'));
}

String _location(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(Navigator).first))
        .read(routerProvider)
        .routerDelegate
        .currentConfiguration
        .uri
        .path;

void _go(WidgetTester tester, String path) =>
    ProviderScope.containerOf(tester.element(find.byType(Navigator).first))
        .read(routerProvider)
        .go(path);

void main() {
  testWidgets('without a hero the app opens the registration', (tester) async {
    await AppFixture(tester).pump();

    expect(find.byType(RegisterFlow), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
  });

  testWidgets('without a hero no other route opens', (tester) async {
    await AppFixture(tester).pump();

    _go(tester, AppRoutes.rewards);
    await tester.pumpAndSettle();

    expect(_location(tester), AppRoutes.register);
  });

  testWidgets('with a hero the app opens the Home', (tester) async {
    final app = AppFixture(tester);
    await app.seedHero();

    await app.pump();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(RegisterFlow), findsNothing);
  });

  testWidgets('a hero cannot enter the registration again', (tester) async {
    final app = AppFixture(tester);
    await app.seedHero();
    await app.pump();

    _go(tester, AppRoutes.register);
    await tester.pumpAndSettle();

    expect(_location(tester), AppRoutes.home);
    expect(find.byType(RegisterFlow), findsNothing);
  });

  for (final (name, repo) in [
    ('loading', _SilentRepository.new),
    ('failed', _BrokenRepository.new),
  ]) {
    testWidgets('a $name hero does not redirect', (tester) async {
      await AppFixture(tester, repository: repo()).pump(settle: false);
      await tester.pump(const Duration(seconds: 1));

      expect(_location(tester), AppRoutes.home);
      expect(find.byType(RegisterFlow), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
