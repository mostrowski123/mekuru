// isStorageFull against what a full device actually throws. SQLite's fields
// come from a write on a filesystem with no free inodes (MEKURU-37), and
// iOS's from the backup-exclusion channel (MEKURU-38).

import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/core/utils/storage_full.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../../shared/storage_full_fakes.dart';

void main() {
  test('a write with no room for its journal is a full device', () {
    expect(isStorageFull(noRoomForJournal()), isTrue);
    expect(isStorageFull(noRoomForJournal(operation: 'executing')), isTrue);
  });

  test('a database that cannot be opened is not a full device', () {
    // No statement ran: a database path that went away is a bug.
    expect(
      isStorageFull(
        SqliteException(
          extendedResultCode: 14,
          message: 'unable to open database file',
          operation: 'opening the database',
        ),
      ),
      isFalse,
    );
  });

  test('a native channel reporting a full device is a full device', () {
    expect(isStorageFull(PlatformException(code: 'storage_full')), isTrue);
    expect(isStorageFull(PlatformException(code: 'exclude_failed')), isFalse);
  });
}
