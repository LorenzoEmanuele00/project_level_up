import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/domain/results.dart';
import 'package:levelup/state/game_providers.dart';

/// Completes habits and holds the celebration to show for the last one.
///
/// The state is the [Completed] result still on screen, or null when no
/// overlay is showing: there is room for exactly one, so a result that
/// arrives while another is open is saved but not celebrated, except that a
/// level up replaces an EXP overlay (it must never be lost). One
/// controller serves every place that completes a habit (the Home tile now,
/// the detail sheet later).
class CompletionController extends Notifier<Completed?> {
  final _inFlight = <String>{};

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
      if (result is Completed && _shouldShow(result)) state = result;
    } on Object catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'levelup',
          context: ErrorDescription('while completing habit $habitId'),
        ),
      );
    } finally {
      _inFlight.remove(habitId);
    }
  }

  /// Whether [incoming] takes the screen: always when nothing is showing, and
  /// a level up also replaces an EXP overlay, so it is never lost. Anything
  /// else waits its turn (it is saved all the same).
  bool _shouldShow(Completed incoming) {
    final current = state;
    if (current == null) return true;
    return incoming.feedback is LevelledUp && current.feedback is! LevelledUp;
  }

  /// Closes the overlay.
  void dismiss() => state = null;
}

final completionControllerProvider =
    NotifierProvider<CompletionController, Completed?>(
      CompletionController.new,
    );
