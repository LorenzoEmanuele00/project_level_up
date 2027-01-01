import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:levelup/data/database/tables.dart';
import 'package:levelup/data/database/utc_millis_converter.dart';
import 'package:levelup/domain/enums.dart';

export 'package:levelup/data/database/tables.dart';

part 'app_database.g.dart';

/// File name of the on-device SQLite database.
const _databaseName = 'levelup';

// A receipt was written with the name of its reward, at the instant the reward
// was marked as redeemed.
const _linkReceiptsToRewards =
    'UPDATE redemptions SET reward_id = (SELECT r.id FROM rewards r '
    'WHERE r.hero_id = redemptions.hero_id '
    'AND r.name = redemptions.reward_name '
    'AND r.redeemed_at = redemptions.at LIMIT 1)';

/// The local SQLite database (drift).
///
/// The generated `app_database.g.dart` is committed, like `lib/l10n`.
/// Regenerate it with `dart run build_runner build --delete-conflicting-outputs`
/// and, after any schema change, bump [schemaVersion] and export the schema
/// with `dart run drift_dev schema dump`.
@DriftDatabase(
  tables: [
    Heroes,
    Habits,
    Rewards,
    Redemptions,
    Completions,
    ReminderSettingsTable,
    AppSettingsTable,
    Deletions,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Opens the real on-device database, or [executor] when given (tests).
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: _databaseName));

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(reminderSettingsTable);
      if (from < 3) await m.createTable(appSettingsTable);
      // drift saves the new version only at the end: every step must be
      // safe to run again if the app was killed halfway.
      if (from < 4) {
        await m.createTable(deletions);
        if (!await _hasColumn('redemptions', 'reward_id')) {
          await m.addColumn(redemptions, redemptions.rewardId);
        }
        await customStatement(_linkReceiptsToRewards);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<bool> _hasColumn(String table, String column) async {
    final columns = await customSelect("PRAGMA table_info('$table')").get();
    return columns.any((c) => c.read<String>('name') == column);
  }
}
