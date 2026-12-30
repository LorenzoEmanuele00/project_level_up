import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/data/in_memory_game_repository.dart';
import 'package:levelup/domain/results.dart';
import 'package:levelup/l10n/app_localizations_en.dart';
import 'package:levelup/l10n/app_localizations_it.dart';
import 'package:levelup/state/completion_controller.dart';
import 'package:levelup/state/error_notice.dart';
import 'package:levelup/state/game_providers.dart';
import 'package:levelup/state/reward_providers.dart';
import 'package:levelup/ui/l10n/error_notice_labels.dart';

class _FailingRepository extends InMemoryGameRepository {
  @override
  Future<CompletionResult> completeHabit(String habitId, DateTime now) =>
      Future.error(StateError('disk full'));

  @override
  Future<RedeemResult> redeemReward(String rewardId, DateTime now) =>
      Future.error(StateError('disk full'));
}

ProviderContainer _container() {
  final previous = FlutterError.onError;
  FlutterError.onError = (_) {};
  addTearDown(() => FlutterError.onError = previous);
  final container = ProviderContainer(
    overrides: [gameRepositoryProvider.overrideWithValue(_FailingRepository())],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('a completion that fails leaves a notice for the user', () async {
    final container = _container();

    await container.read(completionControllerProvider.notifier).complete('h');

    expect(container.read(errorNoticeProvider)?.notice, ErrorNotice.completion);
  });

  test('a redeem that fails leaves a notice for the user', () async {
    final container = _container();

    await container.read(rewardRedeemControllerProvider.notifier).redeem('r');

    expect(container.read(errorNoticeProvider)?.notice, ErrorNotice.redeem);
  });

  test('a new failure replaces the notice and dismiss removes it', () {
    final container = _container();
    final notices = container.read(errorNoticeProvider.notifier);

    notices.show(ErrorNotice.completion);
    final first = container.read(errorNoticeProvider);
    notices.show(ErrorNotice.completion);
    expect(container.read(errorNoticeProvider), isNot(same(first)));

    notices.dismiss();
    expect(container.read(errorNoticeProvider), isNull);
  });

  test('every notice has its words in both languages', () {
    for (final l10n in [AppLocalizationsIt(), AppLocalizationsEn()]) {
      final messages = [for (final n in ErrorNotice.values) n.message(l10n)];

      expect(messages, everyElement(isNotEmpty));
      expect(messages.toSet(), hasLength(ErrorNotice.values.length));
    }
  });
}
