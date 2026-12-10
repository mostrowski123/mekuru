import 'dart:io';

import 'package:drift/drift.dart' show CouldNotRollBackException;
import 'package:drift/isolate.dart' show DriftRemoteException;
import 'package:flutter/services.dart' show PlatformException;
import 'package:sqlite3/sqlite3.dart' show SqliteException;

/// Whether [error] is the device running out of room: ENOSPC from a file
/// write, SQLITE_FULL from the database, or a native channel's
/// `storage_full`.
bool isStorageFull(Object? error) => switch (error) {
  FileSystemException(osError: OSError(errorCode: 28)) => true,
  SqliteException(resultCode: 13) => true,
  // A write creates its rollback journal first, and SQLite reports no room
  // for that file as SQLITE_CANTOPEN. Opening the database runs no
  // statement, so a database path that went away stays a bug.
  SqliteException(resultCode: 14, causingStatement: String()) => true,
  PlatformException(code: 'storage_full') => true,
  // The database runs on drift's background isolate, which wraps what it
  // throws. SQLite rolls a transaction back itself on SQLITE_FULL, so drift's
  // own ROLLBACK fails and wraps it again.
  DriftRemoteException(remoteCause: final cause) ||
  CouldNotRollBackException(:final cause) => isStorageFull(cause),
  _ => false,
};
