import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:levelup/app/router.dart';
import 'package:levelup/data/game_repository.dart';
import 'package:levelup/data/sanitized_error.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/domain/reward_text.dart';
import 'package:levelup/state/reward_form.dart';
import 'package:levelup/ui/screens/home_screen.dart';
import 'package:levelup/ui/screens/reward_form_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app_fixture.dart';

/// Opens [path] over the Home, the way the app does with a push.
Future<void> _push(WidgetTester tester, String path) async {
  final context = tester.element(find.byType(HomeScreen));
  unawaited(GoRouter.of(context).push(path));
  await tester.pumpAndSettle();
}

Future<AppFixture> _openNew(WidgetTester tester) async {
  final f = AppFixture(tester);
  await f.seedHero();
  await f.pump();
  await _push(tester, AppRoutes.rewardNew);
  return f;
}

Future<(AppFixture, Reward)> _openEdit(WidgetTester tester) async {
  final f = AppFixture(tester);
  await f.seedHero();
  final reward = await f.addReward('Cinema', RewardTier.large, note: 'Venerdì');
  await f.pump();
  await _push(tester, AppRoutes.rewardEdit(reward.id));
  return (f, reward);
}

RewardFormState _formState(WidgetTester tester, String? rewardId) =>
    ProviderScope.containerOf(tester.element(find.byType(RewardFormScreen)))
        .read(rewardFormControllerProvider(rewardId));

Future<List<Reward>> _saved(WidgetTester tester, AppFixture f) async =>
    (await tester.runAsync(() => f.repo.watchRewards().first))!;

Finder get _nameField => find.byType(EditableText).first;
Finder get _noteField => find.byType(EditableText).last;

void main() {
  group('a new reward', () {
    testWidgets('shows the title, the fields and the three rarities', (
      tester,
    ) async {
      await _openNew(tester);

      expect(find.byType(RewardFormScreen), findsOneWidget);
      expect(find.text('Nuova reward'), findsOneWidget);
      expect(find.text('Annulla'), findsOneWidget);
      expect(find.text('Salva'), findsOneWidget);
      expect(find.text('NOME REWARD'), findsOneWidget);
      expect(find.text('NOTA (FACOLTATIVA)'), findsOneWidget);
      expect(find.text('RARITÀ'), findsOneWidget);
      for (final (label, cost) in [
        ('Piccola', '10 punti'),
        ('Media', '25 punti'),
        ('Grande', '60 punti'),
      ]) {
        expect(find.text(label), findsOneWidget);
        expect(find.text(cost), findsOneWidget);
      }
    });

    testWidgets('does not offer to delete a reward that does not exist', (
      tester,
    ) async {
      await _openNew(tester);

      expect(find.text('Elimina reward'), findsNothing);
    });

    testWidgets('starts with the default choices', (tester) async {
      await _openNew(tester);

      expect(_formState(tester, null).draft, RewardDraft.initial);
    });

    testWidgets('the note tells the level ups of the chosen rarity', (
      tester,
    ) async {
      await _openNew(tester);
      const note =
          '≈ {n} level up per sbloccarla. Guadagni 5 punti a ogni '
          'livello.';

      expect(find.text(note.replaceFirst('{n}', '5')), findsOneWidget);

      await tester.tap(find.text('Piccola'));
      await tester.pump();
      expect(find.text(note.replaceFirst('{n}', '2')), findsOneWidget);

      await tester.tap(find.text('Grande'));
      await tester.pump();
      expect(find.text(note.replaceFirst('{n}', '12')), findsOneWidget);
    });

    testWidgets('the name and the note take at most their maximum length', (
      tester,
    ) async {
      await _openNew(tester);

      await tester.enterText(_nameField, 'a' * 80);
      await tester.enterText(_noteField, 'b' * 200);
      await tester.pump();

      final draft = _formState(tester, null).draft;
      expect(draft.name, 'a' * maxRewardNameLength);
      expect(draft.note, 'b' * maxRewardNoteLength);
    });

    testWidgets('save creates the reward and closes the form', (tester) async {
      final f = await _openNew(tester);
      await tester.enterText(_nameField, 'Cena fuori');
      await tester.enterText(_noteField, 'Il ristorante nuovo');
      await tester.tap(find.text('Piccola'));
      await tester.pump();

      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();

      expect(find.byType(RewardFormScreen), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);
      final reward = (await _saved(tester, f)).single;
      expect(reward.name, 'Cena fuori');
      expect(reward.note, 'Il ristorante nuovo');
      expect(reward.tier, RewardTier.small);
    });

    testWidgets('an empty name is saved as "Nuova reward"', (tester) async {
      final f = await _openNew(tester);

      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();

      final reward = (await _saved(tester, f)).single;
      expect(reward.name, 'Nuova reward');
      expect(reward.note, isNull);
      expect(reward.tier, RewardTier.medium);
    });

    testWidgets('does not overflow with large text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await _openNew(tester);

      expect(tester.takeException(), isNull);
    });
  });

  group('leaving the form', () {
    testWidgets('cancel without changes closes at once', (tester) async {
      final f = await _openNew(tester);

      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();

      expect(find.byType(RewardFormScreen), findsNothing);
      expect(await _saved(tester, f), isEmpty);
    });

    testWidgets('cancel with changes asks before discarding', (tester) async {
      await _openNew(tester);
      await tester.enterText(_nameField, 'Cena');

      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();

      expect(find.text('Scartare le modifiche?'), findsOneWidget);
      expect(find.byType(RewardFormScreen), findsOneWidget);
    });

    testWidgets('"Continua a modificare" keeps the form and the changes', (
      tester,
    ) async {
      await _openNew(tester);
      await tester.enterText(_nameField, 'Cena');
      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Continua a modificare'));
      await tester.pumpAndSettle();

      expect(find.byType(RewardFormScreen), findsOneWidget);
      expect(_formState(tester, null).draft.name, 'Cena');
    });

    testWidgets('"Scarta" closes the form without saving', (tester) async {
      final f = await _openNew(tester);
      await tester.enterText(_nameField, 'Cena');
      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Scarta'));
      await tester.pumpAndSettle();

      expect(find.byType(RewardFormScreen), findsNothing);
      expect(await _saved(tester, f), isEmpty);
    });

    testWidgets('the system back asks too when there are changes', (
      tester,
    ) async {
      await _openNew(tester);
      await tester.tap(find.text('Grande'));
      await tester.pump();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Scartare le modifiche?'), findsOneWidget);
    });

    testWidgets('the system back closes at once without changes', (
      tester,
    ) async {
      await _openNew(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(RewardFormScreen), findsNothing);
    });
  });

  group('an existing reward', () {
    testWidgets('opens with its values', (tester) async {
      final (_, reward) = await _openEdit(tester);

      expect(find.text('Modifica reward'), findsOneWidget);
      expect(find.text('Cinema'), findsOneWidget);
      expect(find.text('Venerdì'), findsOneWidget);
      final draft = _formState(tester, reward.id).draft;
      expect(
        (draft.name, draft.note, draft.tier),
        ('Cinema', 'Venerdì', RewardTier.large),
      );
    });

    testWidgets('save changes the reward and keeps its id', (tester) async {
      final (f, reward) = await _openEdit(tester);
      await tester.enterText(_nameField, 'Teatro');
      await tester.enterText(_noteField, '');
      await tester.tap(find.text('Piccola'));
      await tester.pump();

      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();

      expect(find.byType(RewardFormScreen), findsNothing);
      final stored = (await _saved(tester, f)).single;
      expect(stored.id, reward.id);
      expect(
        (stored.name, stored.note, stored.tier),
        ('Teatro', null, RewardTier.small),
      );
    });

    testWidgets('offers to delete it, asking first', (tester) async {
      final (f, _) = await _openEdit(tester);

      await tester.ensureVisible(find.text('Elimina reward'));
      await tester.tap(find.text('Elimina reward'));
      await tester.pumpAndSettle();

      expect(find.text('Eliminare questa reward?'), findsOneWidget);
      expect(await _saved(tester, f), hasLength(1));
    });

    testWidgets('"Tienila" keeps the reward and the form', (tester) async {
      final (f, _) = await _openEdit(tester);
      await tester.ensureVisible(find.text('Elimina reward'));
      await tester.tap(find.text('Elimina reward'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tienila'));
      await tester.pumpAndSettle();

      expect(find.byType(RewardFormScreen), findsOneWidget);
      expect(await _saved(tester, f), hasLength(1));
    });

    testWidgets('"Elimina" deletes the reward and closes the form', (
      tester,
    ) async {
      final (f, _) = await _openEdit(tester);
      await tester.ensureVisible(find.text('Elimina reward'));
      await tester.tap(find.text('Elimina reward'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Elimina'));
      await tester.pumpAndSettle();

      expect(find.byType(RewardFormScreen), findsNothing);
      expect(await _saved(tester, f), isEmpty);
    });
  });

  group('a reward that cannot be edited', () {
    testWidgets('an unknown id says so and closes with the button', (
      tester,
    ) async {
      final f = AppFixture(tester);
      await f.seedHero();
      await f.pump();
      await _push(tester, AppRoutes.rewardEdit('nope'));

      expect(find.text('Questa reward non esiste più.'), findsOneWidget);
      expect(find.text('Salva'), findsNothing);

      await tester.tap(find.text('Chiudi'));
      await tester.pumpAndSettle();

      expect(find.byType(RewardFormScreen), findsNothing);
    });

    testWidgets('an already unlocked reward is not editable', (tester) async {
      final f = AppFixture(tester);
      await f.seedHero();
      final reward = await f.addReward('Pizza', RewardTier.small);
      await f.earnTenPoints();
      await tester.runAsync(() => f.repo.redeemReward(reward.id, fixtureNow));
      await f.pump();
      await _push(tester, AppRoutes.rewardEdit(reward.id));

      expect(find.text('Questa reward non esiste più.'), findsOneWidget);
    });
  });

  group('when the reward disappears under the open form', () {
    testWidgets('saving says so and keeps what the user typed', (tester) async {
      final (f, reward) = await _openEdit(tester);
      await tester.runAsync(
        () => f.repo.deleteReward(reward.id, DateTime(2026, 3, 2)),
      );
      await tester.pump();
      await tester.enterText(_nameField, 'Teatro');
      await tester.pump();

      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();

      // The failure is also reported, as every failed save is.
      expect(
        tester.takeException(),
        isA<SanitizedError>().having(
          (e) => e.type,
          'type',
          EntityNotFoundException,
        ),
      );
      expect(find.text('Questa reward non esiste più.'), findsOneWidget);
      expect(find.byType(RewardFormScreen), findsOneWidget);
      expect(_formState(tester, reward.id).draft.name, 'Teatro');
    });

    testWidgets('deleting says so and keeps the form open', (tester) async {
      final (f, reward) = await _openEdit(tester);
      await tester.runAsync(
        () => f.repo.deleteReward(reward.id, DateTime(2026, 3, 2)),
      );
      await tester.pump();

      await tester.ensureVisible(find.text('Elimina reward'));
      await tester.tap(find.text('Elimina reward'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Elimina'));
      await tester.pumpAndSettle();

      expect(
        tester.takeException(),
        isA<SanitizedError>().having(
          (e) => e.type,
          'type',
          EntityNotFoundException,
        ),
      );
      expect(find.text('Questa reward non esiste più.'), findsOneWidget);
      expect(find.byType(RewardFormScreen), findsOneWidget);
    });

    testWidgets('the message goes away with the next edit', (tester) async {
      final (f, reward) = await _openEdit(tester);
      await tester.runAsync(
        () => f.repo.deleteReward(reward.id, DateTime(2026, 3, 2)),
      );
      await tester.pump();
      await tester.enterText(_nameField, 'Teatro');
      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();
      expect(
        tester.takeException(),
        isA<SanitizedError>().having(
          (e) => e.type,
          'type',
          EntityNotFoundException,
        ),
      );

      await tester.tap(find.text('Piccola'));
      await tester.pump();

      expect(find.text('Questa reward non esiste più.'), findsNothing);
    });
  });
}
