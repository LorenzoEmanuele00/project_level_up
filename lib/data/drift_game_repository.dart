import 'package:drift/drift.dart';
import 'package:levelup/data/database/app_database.dart';
import 'package:levelup/data/game_repository.dart';
import 'package:levelup/data/instant.dart';
import 'package:levelup/data/mappers.dart';
import 'package:levelup/data/new_entities.dart';
import 'package:levelup/domain/calendar.dart';
import 'package:levelup/domain/enums.dart';
import 'package:levelup/domain/game_rules.dart';
import 'package:levelup/domain/models.dart';
import 'package:levelup/domain/results.dart';
import 'package:uuid/uuid.dart';

/// The id of the only row of the reminder settings.
const _reminderSettingsId = 1;

/// The id of the only row of the app settings.
const _appSettingsId = 1;

/// The [GameRepository] backed by the local SQLite database (drift).
///
/// Errors from the database propagate to the caller. Writes that touch more
/// than one table run in a single transaction.
class DriftGameRepository implements GameRepository {
  DriftGameRepository(this._db, {IdGenerator? newId})
    : _newId = newId ?? (() => const Uuid().v4());

  final AppDatabase _db;
  final IdGenerator _newId;

  @override
  Stream<GameHero?> watchHero() =>
      (_db.select(_db.heroes)
            ..orderBy([
              (h) => OrderingTerm.asc(h.createdAt),
              (h) => OrderingTerm.asc(h.id),
            ])
            ..limit(1))
          .watchSingleOrNull()
          .map((row) => row == null ? null : heroFromRow(row));

  @override
  Stream<List<Habit>> watchHabits({bool includeArchived = false}) {
    final query = _db.select(_db.habits)
      ..orderBy([
        (h) => OrderingTerm.asc(h.createdAt),
        (h) => OrderingTerm.asc(h.id),
      ]);
    if (!includeArchived) query.where((h) => h.archived.equals(false));
    return query.watch().map((rows) => rows.map(habitFromRow).toList());
  }

  @override
  Stream<List<Reward>> watchRewards() =>
      (_db.select(_db.rewards)
            ..where((r) => r.redeemedAt.isNull())
            ..orderBy([
              (r) => OrderingTerm.asc(r.createdAt),
              (r) => OrderingTerm.asc(r.id),
            ]))
          .watch()
          .map((rows) => rewardsByCost(rows.map(rewardFromRow).toList()));

  @override
  Stream<List<Redemption>> watchRedemptions() =>
      (_db.select(_db.redemptions)..orderBy([
            (r) => OrderingTerm.desc(r.at),
            (r) => OrderingTerm.asc(r.id),
          ]))
          .watch()
          .map((rows) => rows.map(redemptionFromRow).toList());

  @override
  Stream<ReminderSettings> watchReminderSettings() => _db
      .select(_db.reminderSettingsTable)
      .watchSingleOrNull()
      .map(
        (row) => row == null
            ? ReminderSettings.off
            : ReminderSettings(enabled: row.enabled),
      );

  @override
  Stream<AppLanguage?> watchLanguage() => _db
      .select(_db.appSettingsTable)
      .watchSingleOrNull()
      .map((row) => row?.language);

  @override
  Future<void> updateLanguage(AppLanguage? language, {required DateTime now}) =>
      _db
          .into(_db.appSettingsTable)
          .insertOnConflictUpdate(
            AppSettingsTableCompanion.insert(
              id: const Value(_appSettingsId),
              language: Value(language),
              updatedAt: normalizeInstant(now),
            ),
          );

  @override
  Future<void> updateReminderSettings({
    required bool enabled,
    required DateTime now,
  }) => _db
      .into(_db.reminderSettingsTable)
      .insertOnConflictUpdate(
        ReminderSettingsTableCompanion.insert(
          id: const Value(_reminderSettingsId),
          enabled: enabled,
          updatedAt: normalizeInstant(now),
        ),
      );

  SimpleSelectStatement<$CompletionsTable, CompletionRow> _completionsIn(
    DateTime from,
    DateTime to,
  ) => _db.select(_db.completions)
    ..where(
      (c) =>
          c.at.isBiggerOrEqualValue(from.millisecondsSinceEpoch) &
          c.at.isSmallerThanValue(to.millisecondsSinceEpoch),
    )
    ..orderBy([(c) => OrderingTerm.asc(c.at), (c) => OrderingTerm.asc(c.id)]);

  @override
  Stream<List<Completion>> watchCompletionsBetween(
    DateTime from,
    DateTime to,
  ) => _completionsIn(
    from,
    to,
  ).watch().map((rows) => rows.map(completionFromRow).toList());

  @override
  Stream<int> watchCompletionCount() {
    final count = _db.completions.id.count();
    return (_db.selectOnly(
      _db.completions,
    )..addColumns([count])).map((row) => row.read(count) ?? 0).watchSingle();
  }

  @override
  Stream<List<Completion>> watchCompletionsOn(DateTime day) {
    final start = localDay(day);
    return watchCompletionsBetween(start, addLocalDays(start, 1));
  }

  @override
  Future<List<Completion>> completionsBetween(
    String habitId,
    DateTime from,
    DateTime to,
  ) async {
    final rows = await (_completionsIn(
      from,
      to,
    )..where((c) => c.habitId.equals(habitId))).get();
    return rows.map(completionFromRow).toList();
  }

  @override
  Future<GameHero> createHero({
    required AvatarMode avatarMode,
    required AccentKey accent,
    required ThemeKey theme,
    required DateTime now,
    String? userId,
    String? name,
    String? avatarIcon,
    HeroClass? heroClass,
  }) async {
    final hero = newHero(
      id: _newId(),
      userId: userId,
      name: name,
      avatarMode: avatarMode,
      avatarIcon: avatarIcon,
      accent: accent,
      heroClass: heroClass,
      theme: theme,
    );
    await _db
        .into(_db.heroes)
        .insert(heroToCompanion(hero, createdAt: now, updatedAt: now));
    return hero;
  }

  @override
  Future<GameHero> createHeroWithHabits({
    required AvatarMode avatarMode,
    required AccentKey accent,
    required ThemeKey theme,
    required DateTime now,
    required List<NewHabit> habits,
    String? name,
    String? avatarIcon,
    HeroClass? heroClass,
  }) => _db.transaction(() async {
    final existing = await (_db.select(_db.heroes)..limit(1)).get();
    if (existing.isNotEmpty) throw const HeroAlreadyExistsException();
    final hero = await createHero(
      avatarMode: avatarMode,
      accent: accent,
      theme: theme,
      now: now,
      name: name,
      avatarIcon: avatarIcon,
      heroClass: heroClass,
    );
    for (final (index, draft) in habits.indexed) {
      await createHabit(
        heroId: hero.id,
        name: draft.name,
        icon: draft.icon,
        difficulty: draft.difficulty,
        frequency: draft.frequency,
        hue: draft.hue,
        now: batchInstant(now, index, habits.length),
      );
    }
    return hero;
  });

  @override
  Future<Habit> createHabit({
    required String heroId,
    required String name,
    required String icon,
    required Difficulty difficulty,
    required Frequency frequency,
    required HabitHue hue,
    required DateTime now,
  }) => _db.transaction(() async {
    await _heroRow(heroId);
    final habit = newHabit(
      id: _newId(),
      name: name,
      icon: icon,
      difficulty: difficulty,
      frequency: frequency,
      hue: hue,
      now: now,
    );
    await _db
        .into(_db.habits)
        .insert(habitToCompanion(habit, heroId: heroId, updatedAt: now));
    return habit;
  });

  @override
  Future<Reward> createReward({
    required String heroId,
    required String name,
    required RewardTier tier,
    required DateTime now,
    String? note,
  }) => _db.transaction(() async {
    await _heroRow(heroId);
    final reward = Reward(id: _newId(), name: name, note: note, tier: tier);
    await _db
        .into(_db.rewards)
        .insert(
          rewardToCompanion(
            reward,
            heroId: heroId,
            createdAt: now,
            updatedAt: now,
          ),
        );
    return reward;
  });

  @override
  Future<Reward> updateReward({
    required String rewardId,
    required String name,
    required RewardTier tier,
    required DateTime now,
    String? note,
  }) => _db.transaction(() async {
    await _availableRewardRow(rewardId);
    await (_db.update(_db.rewards)..where((r) => r.id.equals(rewardId))).write(
      RewardsCompanion(
        name: Value(name),
        note: Value(note),
        tier: Value(tier),
        updatedAt: Value(normalizeInstant(now)),
      ),
    );
    return rewardFromRow(await _availableRewardRow(rewardId));
  });

  @override
  Future<GameHero> updateHeroProfile({
    required String heroId,
    required AvatarMode avatarMode,
    required DateTime now,
    String? name,
    String? avatarIcon,
  }) => _db.transaction(() async {
    await _heroRow(heroId);
    await (_db.update(_db.heroes)..where((h) => h.id.equals(heroId))).write(
      HeroesCompanion(
        name: Value(name),
        avatarMode: Value(avatarMode),
        avatarIcon: Value(avatarIcon),
        updatedAt: Value(normalizeInstant(now)),
      ),
    );
    return heroFromRow(await _heroRow(heroId));
  });

  @override
  Future<GameHero> updateHeroAppearance({
    required String heroId,
    required AccentKey accent,
    required ThemeKey theme,
    required DateTime now,
  }) => _db.transaction(() async {
    await _heroRow(heroId);
    await (_db.update(_db.heroes)..where((h) => h.id.equals(heroId))).write(
      HeroesCompanion(
        accent: Value(accent),
        theme: Value(theme),
        updatedAt: Value(normalizeInstant(now)),
      ),
    );
    return heroFromRow(await _heroRow(heroId));
  });

  @override
  Future<void> deleteReward(String rewardId, DateTime now) => _db.transaction(
    () async {
      await _availableRewardRow(rewardId);
      await (_db.delete(_db.rewards)..where((r) => r.id.equals(rewardId))).go();
      await _db
          .into(_db.deletions)
          .insert(
            DeletionsCompanion.insert(
              entity: DeletedEntity.reward,
              entityId: rewardId,
              deletedAt: normalizeInstant(now),
            ),
          );
    },
  );

  @override
  Future<List<Deletion>> deletions() async {
    final rows =
        await (_db.select(_db.deletions)..orderBy([
              (d) => OrderingTerm.asc(d.deletedAt),
              (d) => OrderingTerm.asc(d.entityId),
            ]))
            .get();
    return [
      for (final row in rows)
        Deletion(
          entity: row.entity,
          entityId: row.entityId,
          deletedAt: row.deletedAt,
        ),
    ];
  }

  @override
  Future<Habit> updateHabit({
    required String habitId,
    required String name,
    required String icon,
    required Difficulty difficulty,
    required Frequency frequency,
    required HabitHue hue,
    required DateTime now,
  }) => _db.transaction(() async {
    await _habitRow(habitId);
    await (_db.update(_db.habits)..where((h) => h.id.equals(habitId))).write(
      HabitsCompanion(
        name: Value(name),
        icon: Value(icon),
        difficulty: Value(difficulty),
        frequency: Value(frequency),
        hue: Value(hue),
        updatedAt: Value(normalizeInstant(now)),
      ),
    );
    return habitFromRow(await _habitRow(habitId));
  });

  @override
  Future<void> archiveHabit(String habitId, DateTime now) async {
    final updated =
        await (_db.update(
          _db.habits,
        )..where((h) => h.id.equals(habitId))).write(
          HabitsCompanion(
            archived: const Value(true),
            updatedAt: Value(normalizeInstant(now)),
          ),
        );
    if (updated == 0) throw EntityNotFoundException('habit', habitId);
  }

  @override
  Future<void> unarchiveHabit(String habitId, DateTime now) async {
    final updated =
        await (_db.update(
          _db.habits,
        )..where((h) => h.id.equals(habitId) & h.archived.equals(true))).write(
          HabitsCompanion(
            archived: const Value(false),
            updatedAt: Value(normalizeInstant(now)),
          ),
        );
    if (updated > 0) {
      // Archived habits are skipped by `refreshStreaks`: a streak that expired
      // while it was archived is reset now.
      await refreshStreaks(now);
      return;
    }
    final exists = await (_db.select(
      _db.habits,
    )..where((h) => h.id.equals(habitId))).getSingleOrNull();
    if (exists == null) throw EntityNotFoundException('habit', habitId);
  }

  @override
  Future<void> refreshStreaks(DateTime now) => _db.transaction(() async {
    final at = normalizeInstant(now);
    final rows =
        await (_db.select(_db.habits)..where(
              (h) => h.archived.equals(false) & h.streak.isBiggerThanValue(0),
            ))
            .get();
    if (rows.isEmpty) return;

    final window = [
      for (final row in await _completionsIn(
        completionWindowStart(at),
        completionWindowEnd(at),
      ).get())
        completionFromRow(row),
    ];
    for (final row in rows) {
      final fresh = refreshStreak(
        habitFromRow(row),
        today: at,
        completions: window,
      );
      if (fresh.streak == row.streak) continue;
      await (_db.update(_db.habits)..where((h) => h.id.equals(row.id))).write(
        HabitsCompanion(streak: Value(fresh.streak), updatedAt: Value(at)),
      );
    }
  });

  @override
  Future<CompletionResult> completeHabit(String habitId, DateTime now) =>
      _db.transaction(() async {
        final at = normalizeInstant(now);
        final habitRow = await _habitRow(habitId);
        final heroRow = await _heroRow(habitRow.heroId);
        final window = await completionsBetween(
          habitId,
          completionWindowStart(at),
          completionWindowEnd(at),
        );

        final result = complete(
          hero: heroFromRow(heroRow),
          habit: habitFromRow(habitRow),
          now: at,
          completionId: _newId(),
          weekCompletions: window,
        );
        if (result is Completed) await _saveCompleted(result, heroRow.id, at);
        return result;
      });

  Future<void> _saveCompleted(
    Completed done,
    String heroId,
    DateTime at,
  ) async {
    await _updateHero(done.hero, at);
    await _updateHabit(done.habit, heroId, at);
    await _db
        .into(_db.completions)
        .insert(completionToCompanion(done.completion, updatedAt: at));
  }

  Future<HabitRow> _habitRow(String habitId) async {
    final row = await (_db.select(
      _db.habits,
    )..where((h) => h.id.equals(habitId))).getSingleOrNull();
    return row ?? (throw EntityNotFoundException('habit', habitId));
  }

  /// The row of the reward [rewardId], which must exist and not be redeemed.
  Future<RewardRow> _availableRewardRow(String rewardId) async {
    final row =
        await (_db.select(
          _db.rewards,
        )..where((r) => r.id.equals(rewardId))).getSingleOrNull() ??
        (throw EntityNotFoundException('reward', rewardId));
    if (row.redeemedAt != null) throw RewardAlreadyRedeemedException(rewardId);
    return row;
  }

  Future<HeroRow> _heroRow(String heroId) async {
    final row = await (_db.select(
      _db.heroes,
    )..where((h) => h.id.equals(heroId))).getSingleOrNull();
    return row ?? (throw EntityNotFoundException('hero', heroId));
  }

  Future<void> _updateHero(GameHero hero, DateTime at) =>
      (_db.update(_db.heroes)..where((h) => h.id.equals(hero.id))).write(
        heroProgressCompanion(hero, updatedAt: at),
      );

  Future<void> _updateHabit(Habit habit, String heroId, DateTime at) =>
      (_db.update(_db.habits)..where((h) => h.id.equals(habit.id))).write(
        habitToCompanion(habit, heroId: heroId, updatedAt: at),
      );

  @override
  Future<RedeemResult> redeemReward(String rewardId, DateTime now) =>
      _db.transaction(() async {
        final at = normalizeInstant(now);
        final rewardRow = await _availableRewardRow(rewardId);
        final heroRow = await _heroRow(rewardRow.heroId);

        final result = redeem(
          hero: heroFromRow(heroRow),
          reward: rewardFromRow(rewardRow),
          redemptionId: _newId(),
          at: at,
        );
        if (result is Redeemed) {
          await _saveRedeemed(result, heroRow.id, rewardId, at);
        }
        return result;
      });

  Future<void> _saveRedeemed(
    Redeemed done,
    String heroId,
    String rewardId,
    DateTime at,
  ) async {
    await _updateHero(done.hero, at);
    await _db
        .into(_db.redemptions)
        .insert(
          redemptionToCompanion(
            done.redemption,
            heroId: heroId,
            createdAt: at,
            updatedAt: at,
          ),
        );
    await (_db.update(_db.rewards)..where((r) => r.id.equals(rewardId))).write(
      RewardsCompanion(redeemedAt: Value(at), updatedAt: Value(at)),
    );
  }
}
