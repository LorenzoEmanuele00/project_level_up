import 'package:drift/drift.dart';
import 'package:drift/native.dart' show SqliteException;
import 'package:drift/isolate.dart' show DriftRemoteException;
import 'package:flutter/services.dart' show PlatformException;

/// What may be logged of an error: its type and, for the database or a plugin,
/// the error code. Never its text, which can quote the values being saved.
class SanitizedError implements Exception {
  const SanitizedError(this.type, {this.resultCode, this.platformCode});

  final Type type;

  /// The extended SQLite result code, for a database error.
  final int? resultCode;

  /// The `code` of a [PlatformException], a fixed identifier set by a plugin.
  final String? platformCode;

  @override
  String toString() {
    final result = resultCode == null ? '' : ' (sqlite result $resultCode)';
    final platform = platformCode == null ? '' : ' (code $platformCode)';
    return 'SanitizedError: $type$result$platform';
  }
}

/// [error] without any of its data, safe to report.
SanitizedError sanitizedError(Object error) {
  final cause = _rootCause(error);
  if (cause is SanitizedError) return cause;
  return SanitizedError(
    cause.runtimeType,
    resultCode: cause is SqliteException ? cause.extendedResultCode : null,
    platformCode: cause is PlatformException ? cause.code : null,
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
