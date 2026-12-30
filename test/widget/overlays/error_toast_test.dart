import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/state/error_notice.dart';
import 'package:levelup/ui/molecules/app_toast.dart';
import 'package:levelup/ui/screens/home_screen.dart';

import '../../helpers/app_fixture.dart';

Future<ProviderContainer> _home(WidgetTester tester) async {
  final app = AppFixture(tester);
  await app.seedHero();
  await app.pump();
  return ProviderScope.containerOf(tester.element(find.byType(HomeScreen)));
}

void main() {
  testWidgets('a failure shows a toast that leaves on its own', (tester) async {
    final container = await _home(tester);
    expect(find.byType(AppToast), findsNothing);

    container.read(errorNoticeProvider.notifier).show(ErrorNotice.completion);
    await tester.pumpAndSettle();
    expect(find.text('Non è andata'), findsOneWidget);
    expect(find.text('Habit non completata. Riprova.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.byType(AppToast), findsNothing);
  });

  testWidgets('the toast is a small card, not a cover of the screen', (
    tester,
  ) async {
    final container = await _home(tester);
    container.read(errorNoticeProvider.notifier).show(ErrorNotice.completion);
    await tester.pumpAndSettle();

    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    expect(
      tester.getSize(find.byType(AppToast)).height,
      lessThan(screen.height / 4),
    );
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('a tap closes the toast', (tester) async {
    final container = await _home(tester);
    container.read(errorNoticeProvider.notifier).show(ErrorNotice.redeem);
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AppToast));
    await tester.pumpAndSettle();

    expect(find.byType(AppToast), findsNothing);
    expect(container.read(errorNoticeProvider), isNull);
  });

  testWidgets('a second failure starts the time again', (tester) async {
    final container = await _home(tester);
    final notices = container.read(errorNoticeProvider.notifier);
    notices.show(ErrorNotice.completion);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));

    notices.show(ErrorNotice.redeem);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));

    expect(find.byType(AppToast), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  });
}
