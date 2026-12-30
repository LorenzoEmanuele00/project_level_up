import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/medals.dart';

void main() {
  group('MedalTrack thresholds', () {
    test('streak, total, level and reward use the design table', () {
      expect(MedalTrack.streak.thresholds, [10, 50, 100]);
      expect(MedalTrack.total.thresholds, [25, 100, 250]);
      expect(MedalTrack.level.thresholds, [5, 15, 30]);
      expect(MedalTrack.reward.thresholds, [1, 5, 12]);
    });

    test('every track has one threshold per tier, strictly increasing', () {
      for (final track in MedalTrack.values) {
        expect(track.thresholds, hasLength(MedalTier.values.length));
        expect(track.thresholds[0] < track.thresholds[1], isTrue);
        expect(track.thresholds[1] < track.thresholds[2], isTrue);
      }
    });
  });

  group('medalProgress earned tier', () {
    test('is null just below the first threshold', () {
      expect(medalProgress(MedalTrack.streak, 9).earned, isNull);
    });

    test('is bronze exactly at the first threshold', () {
      expect(medalProgress(MedalTrack.streak, 10).earned, MedalTier.bronze);
    });

    test('is still bronze just below the second threshold', () {
      expect(medalProgress(MedalTrack.streak, 49).earned, MedalTier.bronze);
    });

    test('is silver exactly at the second threshold', () {
      expect(medalProgress(MedalTrack.streak, 50).earned, MedalTier.silver);
    });

    test('is silver just below the third threshold', () {
      expect(medalProgress(MedalTrack.streak, 99).earned, MedalTier.silver);
    });

    test('is gold exactly at the third threshold', () {
      expect(medalProgress(MedalTrack.streak, 100).earned, MedalTier.gold);
    });

    test('returns the highest tier when several are passed at once', () {
      expect(medalProgress(MedalTrack.level, 30).earned, MedalTier.gold);
      expect(medalProgress(MedalTrack.level, 400).earned, MedalTier.gold);
    });

    test('works for the reward track from the first redemption', () {
      expect(medalProgress(MedalTrack.reward, 0).earned, isNull);
      expect(medalProgress(MedalTrack.reward, 1).earned, MedalTier.bronze);
    });

    test('treats a negative value as zero', () {
      final progress = medalProgress(MedalTrack.total, -3);
      expect(progress.value, 0);
      expect(progress.earned, isNull);
    });
  });

  group('medalProgress next milestone', () {
    test('targets bronze when nothing is earned', () {
      final progress = medalProgress(MedalTrack.streak, 0);
      expect(progress.next, MedalTier.bronze);
      expect(progress.target, 10);
      expect(progress.remaining, 10);
      expect(progress.fraction, 0);
    });

    test('targets silver after bronze, counting from the bronze threshold', () {
      final progress = medalProgress(MedalTrack.streak, 12);
      expect(progress.next, MedalTier.silver);
      expect(progress.target, 50);
      expect(progress.remaining, 38);
      // (12 - 10) / (50 - 10)
      expect(progress.fraction, closeTo(0.05, 1e-9));
    });

    test('fraction counts from zero while bronze is the target', () {
      expect(medalProgress(MedalTrack.streak, 5).fraction, closeTo(0.5, 1e-9));
    });

    test('fraction is zero right at a threshold', () {
      expect(medalProgress(MedalTrack.streak, 50).fraction, 0);
    });

    test('targets gold after silver', () {
      final progress = medalProgress(MedalTrack.total, 150);
      expect(progress.next, MedalTier.gold);
      expect(progress.target, 250);
      expect(progress.remaining, 100);
    });

    test('fraction stays strictly below one before a threshold', () {
      expect(medalProgress(MedalTrack.streak, 49).fraction, lessThan(1));
    });
  });

  group('medalProgress maximum reached', () {
    test('has no next milestone at gold', () {
      final progress = medalProgress(MedalTrack.level, 31);
      expect(progress.isMaxed, isTrue);
      expect(progress.next, isNull);
      expect(progress.target, isNull);
      expect(progress.remaining, 0);
      expect(progress.fraction, 1);
    });

    test('is not maxed below gold', () {
      expect(medalProgress(MedalTrack.level, 29).isMaxed, isFalse);
    });
  });

  test('medalProgressFor covers every track in declaration order', () {
    const metrics = MedalMetrics(
      bestStreak: 12,
      totalCompletions: 0,
      level: 31,
      redemptions: 5,
    );

    expect(medalProgressFor(metrics).map((p) => p.track), MedalTrack.values);
    expect(medalProgressFor(metrics).map((p) => p.earned), [
      MedalTier.bronze,
      null,
      MedalTier.gold,
      MedalTier.silver,
    ]);
  });

  test('MedalMetrics.valueOf maps each track to its metric', () {
    const metrics = MedalMetrics(
      bestStreak: 1,
      totalCompletions: 2,
      level: 3,
      redemptions: 4,
    );

    expect(metrics.valueOf(MedalTrack.streak), 1);
    expect(metrics.valueOf(MedalTrack.total), 2);
    expect(metrics.valueOf(MedalTrack.level), 3);
    expect(metrics.valueOf(MedalTrack.reward), 4);
  });

  group('medalsEarned', () {
    test('counts every tier reached on every track', () {
      final progress = medalProgressFor(
        const MedalMetrics(
          bestStreak: 100,
          totalCompletions: 25,
          level: 4,
          redemptions: 5,
        ),
      );

      // Gold streak, bronze total, nothing on level, silver reward.
      expect(medalsEarned(progress), 3 + 1 + 0 + 2);
    });

    test('is zero without progress', () {
      expect(medalsEarned(const []), 0);
    });
  });
}
