import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/data/sanitized_error.dart';
import 'package:levelup/domain/results.dart';
import 'package:levelup/state/error_notice.dart';
import 'package:levelup/state/game_providers.dart';

/// Completes habits and holds the celebration to show for the last one.
///
/// The state is the [Completed] result on screen, or null when no overlay is
/// showing. There is room for one overlay at a time, so a result that arrives
/// while another is open waits in a queue and is shown, in order, as each
/// overlay is dismissed: no celebration (EXP or level up) is ever lost. One
/// controller serves every place that completes a habit (the Home tile now,
/// the detail sheet later).
class CompletionController extends Notifier<Completed?> {
  final _inFlight = <String>{};
  List<Completed> _waiting = const [];

  @override
  Completed? build() => null;

  /// Completes [habitId] now.
  ///
  /// A second call for the same habit while the first is still saving is
  /// ignored, so a double tap cannot pay the EXP twice before the stream
  /// shows the habit as done. Failures are reported to [FlutterError] and
  /// leave the state alone, so the habit can be tried again.
  Future<void> complete(String habitId) async {
    if (!_inFlight.add(habitId)) return;
    try {
      final result = await ref
          .read(gameRepositoryProvider)
          .completeHabit(habitId, ref.read(clockProvider)());
      if (result is Completed) _enqueue(result);
    } on Object catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: sanitizedError(error),
          stack: stackTrace,
          library: 'levelup',
          context: ErrorDescription('while completing a habit'),
        ),
      );
      ref.read(errorNoticeProvider.notifier).show(ErrorNotice.completion);
    } finally {
      _inFlight.remove(habitId);
    }
  }

  /// Shows [incoming] now if the screen is free, otherwise queues it behind
  /// the overlay on screen (it is saved either way).
  void _enqueue(Completed incoming) {
    if (state == null) {
      state = incoming;
      return;
    }
    _waiting = [..._waiting, incoming];
  }

  /// Closes the overlay on screen and shows the next queued one, if any.
  void dismiss() {
    if (_waiting.isEmpty) {
      state = null;
      return;
    }
    final [next, ...rest] = _waiting;
    _waiting = rest;
    state = next;
  }
}

final completionControllerProvider =
    NotifierProvider<CompletionController, Completed?>(
      CompletionController.new,
    );
