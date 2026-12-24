import 'package:drift/drift.dart';
import 'package:drift/native.dart' show SqliteException;
import 'package:drift/isolate.dart' show DriftRemoteException;

/// What may be logged of an error: its type and, for the database, the SQLite
/// result code. Never its text, which can quote the values being saved.
class SanitizedError implements Exception {
  const SanitizedError(this.type, [this.resultCode]);

  final Type type;

  /// The extended SQLite result code, for a database error.
  final int? resultCode;

  @override
  String toString() {
    final code = resultCode == null ? '' : ' (sqlite result $resultCode)';
    return 'SanitizedError: $type$code';
  }
}

/// [error] without any of its data, safe to report.
SanitizedError sanitizedError(Object error) {
  final cause = _rootCause(error);
  return SanitizedError(
    cause.runtimeType,
    cause is SqliteException ? cause.extendedResultCode : null,
  );
}

/// The error inside the wrappers of drift (production runs the database in a
/// background isolate, which wraps every error).
Object _rootCause(Object error) => switch (error) {
  DriftRemoteException(:final remoteCause) => _rootCause(remoteCause),
  CouldNotRollBackException(:final cause) => _rootCause(cause),
  DriftWrappedException(:final Object cause) => _rootCause(cause),
  _ => error,
};
