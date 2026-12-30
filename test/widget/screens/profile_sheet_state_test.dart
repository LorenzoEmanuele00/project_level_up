import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/data/in_memory_game_repository.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/state/game_providers.dart';
import 'package:levelup/ui/screens/profile_sheet.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/widget_host.dart';

class _HeroRepository extends InMemoryGameRepository {
  _HeroRepository(this.heroes);

  final Stream<GameHero?> heroes;

  @override
  Stream<GameHero?> watchHero() => heroes;
}

Future<void> _pump(WidgetTester tester, Stream<GameHero?> heroes) async {
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        gameRepositoryProvider.overrideWithValue(_HeroRepository(heroes)),
      ],
      child: widgetHost(ProfileSheet(onClose: () {})),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('shows that it is loading while the hero is not there', (
    tester,
  ) async {
    await _pump(tester, const Stream.empty());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('says so when the hero cannot be read', (tester) async {
    await _pump(tester, Stream.error(StateError('broken')));

    expect(find.text('Profilo non disponibile.'), findsOneWidget);
  });

  testWidgets('says so when there is no hero', (tester) async {
    await _pump(tester, Stream.value(null));

    expect(find.text('Profilo non disponibile.'), findsOneWidget);
  });
}
