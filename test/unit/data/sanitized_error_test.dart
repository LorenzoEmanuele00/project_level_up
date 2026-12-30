import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/isolate.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/data/database/app_database.dart';
import 'package:levelup/data/sanitized_error.dart';

const _secret = 'Ada Segreta';

/// Inserts the same primary key twice; the statement binds [_secret].
Future<Object> _duplicateKeyError(QueryExecutor executor) async {
  final db = AppDatabase(executor);
  addTearDown(db.close);
  const insert =
      'INSERT INTO heroes (id, name, avatar_mode, accent, level, exp, '
      "reward_points, theme, created_at, updated_at) VALUES ('x', ?, "
      "'initial', 'sage', 1, 0, 0, 'light', 0, 0)";
  await db.customStatement(insert, [_secret]);
  try {
    await db.customStatement(insert, [_secret]);
  } on Exception catch (error) {
    return error;
  }
  fail('the second insert must fail');
}

void main() {
  test('keeps only the type and the result code of a database error', () async {
    final error = await _duplicateKeyError(NativeDatabase.memory());
    expect('$error', contains(_secret), reason: 'the raw error leaks it');

    final safe = sanitizedError(error);

    expect('$safe', contains('SqliteException'));
    expect('$safe', contains('1555'));
    expect('$safe', isNot(contains(_secret)));
  });

  test('unwraps an error from the background isolate', () async {
    final folder = Directory.systemTemp.createTempSync('levelup_test');
    addTearDown(() => folder.deleteSync(recursive: true));
    final error = await _duplicateKeyError(
      NativeDatabase.createInBackground(File('${folder.path}/db.sqlite')),
    );
    expect(error, isA<DriftRemoteException>());

    final safe = sanitizedError(error);

    expect('$safe', contains('SqliteException'));
    expect('$safe', contains('1555'));
    expect('$safe', isNot(contains(_secret)));
  });

  test('unwraps the other drift wrappers', () {
    const cause = FormatException(_secret);
    for (final wrapper in [
      CouldNotRollBackException(cause, StackTrace.empty, _secret),
      DriftWrappedException(message: _secret, cause: cause),
    ]) {
      final safe = '${sanitizedError(wrapper)}';

      expect(safe, contains('FormatException'));
      expect(safe, isNot(contains(_secret)));
    }
  });

  test('keeps only the type of any other error', () {
    final safe = sanitizedError(const FormatException(_secret, _secret));

    expect('$safe', contains('FormatException'));
    expect('$safe', isNot(contains(_secret)));
  });

  test('keeps the code of a platform error, not its message or details', () {
    final safe =
        '${sanitizedError(PlatformException(code: 'permission_denied', message: _secret, details: _secret))}';

    expect(safe, contains('PlatformException'));
    expect(safe, contains('permission_denied'));
    expect(safe, isNot(contains(_secret)));
  });

  test('an already sanitized error keeps its type', () {
    final safe = sanitizedError(const FormatException(_secret));

    expect(sanitizedError(safe), same(safe));
  });
}
