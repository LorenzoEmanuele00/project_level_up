import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/models.dart';

/// The four long-term achievement tracks. Each has one threshold per
/// [MedalTier], in the same order as the enum (bronze, silver, gold).
enum MedalTrack {
  streak([10, 50, 100]),
  total([25, 100, 250]),
  level([5, 15, 30]),
  reward([1, 5, 12]);

  const MedalTrack(this.thresholds);

  /// Value of the track's metric needed for bronze, silver and gold.
  final List<int> thresholds;

  /// The value needed to earn [tier].
  int thresholdFor(MedalTier tier) => thresholds[tier.index];
}

/// The numbers the medal tracks are measured with.
///
/// [bestStreak] is the highest record streak among all habits, archived ones
/// included, so archiving a habit never loses it.
class MedalMetrics {
  const MedalMetrics({
    required this.bestStreak,
    required this.totalCompletions,
    required this.level,
    required this.redemptions,
  });

  final int bestStreak;
  final int totalCompletions;
  final int level;
  final int redemptions;

  /// The current value of [track].
  int valueOf(MedalTrack track) => switch (track) {
    MedalTrack.streak => bestStreak,
    MedalTrack.total => totalCompletions,
    MedalTrack.level => level,
    MedalTrack.reward => redemptions,
  };

  @override
  bool operator ==(Object other) =>
      other is MedalMetrics &&
      other.bestStreak == bestStreak &&
      other.totalCompletions == totalCompletions &&
      other.level == level &&
      other.redemptions == redemptions;

  @override
  int get hashCode =>
      Object.hash(bestStreak, totalCompletions, level, redemptions);
}

/// Where a track stands: the tier earned, the next milestone and how far the
/// value is from it.
class MedalProgress {
  const MedalProgress._({
    required this.track,
    required this.value,
    required this.earned,
    required this.next,
    required this.fraction,
  });

  final MedalTrack track;

  /// The metric value, never negative.
  final int value;

  /// The highest tier reached, or null when not even bronze is.
  final MedalTier? earned;

  /// The tier being worked towards, or null once gold is reached.
  final MedalTier? next;

  /// Progress from the previous threshold (zero before bronze) to the next
  /// one, from 0 to 1. Always 1 when the maximum is reached.
  final double fraction;

  bool get isMaxed => next == null;

  /// The value needed for [next], or null at the maximum.
  int? get target => next == null ? null : track.thresholdFor(next!);

  /// Units still missing for [next]; zero at the maximum.
  int get remaining => target == null ? 0 : target! - value;
}

/// Computes the progress of [track] for a metric [value].
///
/// The earned tier is the highest threshold passed, so a big jump (say, a
/// level going from 4 to 30) yields gold, not bronze.
MedalProgress medalProgress(MedalTrack track, int value) {
  final clamped = value < 0 ? 0 : value;
  final passed = MedalTier.values
      .where((tier) => clamped >= track.thresholdFor(tier))
      .toList();
  final earned = passed.isEmpty ? null : passed.last;
  final nextIndex = passed.length;
  if (nextIndex == MedalTier.values.length) {
    return MedalProgress._(
      track: track,
      value: clamped,
      earned: earned,
      next: null,
      fraction: 1,
    );
  }
  final next = MedalTier.values[nextIndex];
  final floor = earned == null ? 0 : track.thresholdFor(earned);
  final span = track.thresholdFor(next) - floor;
  return MedalProgress._(
    track: track,
    value: clamped,
    earned: earned,
    next: next,
    fraction: (clamped - floor) / span,
  );
}

/// The progress of every track, in [MedalTrack] declaration order.
List<MedalProgress> medalProgressFor(MedalMetrics metrics) => [
  for (final track in MedalTrack.values)
    medalProgress(track, metrics.valueOf(track)),
];

/// The all-time record streak over [habits]; 0 without habits. Callers pass
/// archived habits too: the record must survive archiving.
int bestStreakOf(Iterable<Habit> habits) => habits.fold(
  0,
  (best, habit) => habit.bestStreak > best ? habit.bestStreak : best,
);

/// The medals earned over [progress]: each tier reached counts, so a gold
/// track is worth three.
int medalsEarned(Iterable<MedalProgress> progress) => progress.fold(
  0,
  (sum, track) =>
      sum +
      switch (track.earned) {
        null => 0,
        final tier => tier.index + 1,
      },
);
