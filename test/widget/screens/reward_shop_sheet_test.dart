import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/ui/molecules/empty_state.dart';
import 'package:levelup/ui/molecules/redeemed_row.dart';
import 'package:levelup/ui/molecules/reward_card.dart';
import 'package:levelup/ui/overlays/insufficient_toast.dart';
import 'package:levelup/ui/overlays/reward_unlocked_overlay.dart';
import 'package:levelup/ui/screens/home_screen.dart';
import 'package:levelup/ui/screens/reward_form_screen.dart';
import 'package:levelup/ui/screens/reward_shop_sheet.dart';

import '../../helpers/app_fixture.dart';

Future<AppFixture> _openShop(
  WidgetTester tester, {
  Future<void> Function(AppFixture f)? seed,
}) async {
  final f = AppFixture(tester);
  await f.seedHero();
  await seed?.call(f);
  await f.pump();
  await tester.tap(find.bySemanticsLabel(RegExp('Apri il Reward Shop')));
  await tester.pumpAndSettle();
  return f;
}

void main() {
  testWidgets('lists the available rewards by cost with the balance', (
    tester,
  ) async {
    await _openShop(
      tester,
      seed: (f) async {
        await f.earnTenPoints();
        await f.addReward('Weekend', RewardTier.large, note: 'Due giorni');
        await f.addReward('Gelato', RewardTier.small);
        await f.addReward('Cena', RewardTier.medium);
      },
    );

    expect(find.byType(RewardShopSheet), findsOneWidget);
    expect(find.text('Punti disponibili'), findsOneWidget);
    final names = ['Gelato', 'Cena', 'Weekend'];
    final tops = [
      for (final name in names) tester.getTopLeft(find.text(name)).dy,
    ];
    expect(tops, orderedEquals([...tops]..sort()));
    expect(find.text('Due giorni'), findsOneWidget);
    expect(find.text('Sblocca · 10 punti'), findsOneWidget);
    expect(find.text('Servono 15 punti'), findsOneWidget);
    expect(find.text('Servono 50 punti'), findsOneWidget);
  });

  testWidgets('redeeming celebrates, then shows the unlocked tab', (
    tester,
  ) async {
    await _openShop(
      tester,
      seed: (f) async {
        await f.earnTenPoints();
        await f.addReward('Gelato', RewardTier.small);
        await f.addReward('Cena', RewardTier.medium);
      },
    );

    await tester.tap(find.text('Sblocca · 10 punti'));
    // The gift wiggles for as long as the overlay is open: no settling.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(RewardUnlockedOverlay), findsOneWidget);
    expect(find.text('REWARD SBLOCCATA'), findsOneWidget);
    expect(find.text('Gelato'), findsWidgets);

    await tester.tap(find.text('Fantastico'));
    await tester.pumpAndSettle();

    expect(find.byType(RewardUnlockedOverlay), findsNothing);
    expect(find.byType(RedeemedRow), findsOneWidget);
    expect(find.text('Gelato'), findsOneWidget);
    expect(find.text('−10'), findsOneWidget);
    expect(find.textContaining('Liv.'), findsOneWidget);
    await tester.tap(find.text('Disponibili'));
    await tester.pumpAndSettle();
    expect(find.text('Gelato'), findsNothing);
    expect(find.text('Cena'), findsOneWidget);
    expect(find.text('Servono 25 punti'), findsOneWidget);
  });

  testWidgets('a reward that costs too much explains what is missing', (
    tester,
  ) async {
    await _openShop(
      tester,
      seed: (f) async {
        await f.earnTenPoints();
        await f.addReward('Cena', RewardTier.medium);
      },
    );

    await tester.tap(find.text('Servono 15 punti'));
    await tester.pumpAndSettle();

    expect(find.byType(InsufficientToast), findsOneWidget);
    expect(find.text('Punti insufficienti'), findsOneWidget);
    expect(
      find.text(
        'Ti mancano ancora 15 punti. Completa qualche habit e sali di livello.',
      ),
      findsOneWidget,
    );
    expect(find.byType(RewardUnlockedOverlay), findsNothing);

    await tester.tapAt(const Offset(195, 200));
    await tester.pumpAndSettle();

    expect(find.byType(InsufficientToast), findsNothing);
    expect(find.text('Cena'), findsOneWidget);
  });

  testWidgets('with no rewards it offers to create the first one', (
    tester,
  ) async {
    await _openShop(tester);

    expect(find.byType(EmptyState), findsOneWidget);
    expect(find.text('Nessuna reward ancora'), findsOneWidget);
    expect(
      find.text('Crea il primo premio che vuoi meritarti'),
      findsOneWidget,
    );

    await tester.tap(find.text('Crea reward'));
    await tester.pumpAndSettle();

    expect(find.byType(RewardFormScreen), findsOneWidget);
  });

  testWidgets('the unlocked tab is empty until something is unlocked', (
    tester,
  ) async {
    await _openShop(tester);

    await tester.tap(find.text('Sbloccate'));
    await tester.pumpAndSettle();

    expect(find.text('Nessuna reward sbloccata'), findsOneWidget);
    expect(find.byType(RedeemedRow), findsNothing);
  });

  testWidgets('the + of the header opens the reward form', (tester) async {
    await _openShop(tester);

    await tester.tap(find.bySemanticsLabel('Nuova reward'));
    await tester.pumpAndSettle();

    expect(find.byType(RewardFormScreen), findsOneWidget);
  });

  testWidgets('the close chevron goes back to the Home', (tester) async {
    await _openShop(tester);

    await tester.tap(find.bySemanticsLabel('Chiudi'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('a long reward name does not overflow the card', (tester) async {
    await _openShop(
      tester,
      seed: (f) async {
        await f.addReward(
          'Una reward con un nome davvero molto lungo',
          RewardTier.large,
        );
      },
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(RewardCard), findsOneWidget);
  });

  group('editing a reward', () {
    testWidgets('a long press opens the form with the reward', (tester) async {
      await _openShop(
        tester,
        seed: (f) async {
          await f.addReward('Cena', RewardTier.medium, note: 'Sabato');
        },
      );

      await tester.longPress(find.text('Cena'));
      await tester.pumpAndSettle();

      expect(find.byType(RewardFormScreen), findsOneWidget);
      expect(find.text('Modifica reward'), findsOneWidget);
      expect(find.text('Sabato'), findsOneWidget);
    });

    testWidgets('saving the form shows the new values in the shop', (
      tester,
    ) async {
      await _openShop(
        tester,
        seed: (f) async {
          await f.addReward('Cena', RewardTier.medium);
        },
      );
      await tester.longPress(find.text('Cena'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(EditableText).first, 'Pranzo');
      await tester.tap(find.text('Salva'));
      await tester.pumpAndSettle();

      expect(find.byType(RewardShopSheet), findsOneWidget);
      expect(find.text('Pranzo'), findsOneWidget);
      expect(find.text('Cena'), findsNothing);
    });

    testWidgets('deleting from the form removes the card', (tester) async {
      await _openShop(
        tester,
        seed: (f) async {
          await f.addReward('Cena', RewardTier.medium);
        },
      );
      await tester.longPress(find.text('Cena'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Elimina reward'));
      await tester.tap(find.text('Elimina reward'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Elimina'));
      await tester.pumpAndSettle();

      expect(find.byType(RewardShopSheet), findsOneWidget);
      expect(find.text('Cena'), findsNothing);
      expect(find.text('Nessuna reward ancora'), findsOneWidget);
    });
  });
}
