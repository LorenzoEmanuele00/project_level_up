import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/state/onboarding_controller.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
  });

  int? card() => container.read(onboardingControllerProvider);
  OnboardingController controller() =>
      container.read(onboardingControllerProvider.notifier);

  test('is closed until started, then shows the first card', () {
    expect(card(), isNull);

    controller().start();

    expect(card(), 0);
  });

  test('next walks the four cards, then closes', () {
    controller().start();

    final seen = <int?>[];
    for (var i = 0; i < OnboardingController.cardCount; i++) {
      controller().next();
      seen.add(card());
    }

    expect(seen, [1, 2, 3, null]);
  });

  test('back goes to the previous card and stops at the first', () {
    controller()
      ..start()
      ..next()
      ..back();
    expect(card(), 0);

    controller().back();
    expect(card(), 0);
  });

  test('skip closes it', () {
    controller()
      ..start()
      ..next()
      ..skip();

    expect(card(), isNull);
  });

  test('next and back do nothing while closed', () {
    controller()
      ..next()
      ..back();

    expect(card(), isNull);
  });
}
