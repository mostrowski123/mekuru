import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/features/library/data/repositories/book_repository.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

/// What SQLite throws for a write on a device with no room for a new file:
/// it cannot create the rollback journal the write starts with. The fields
/// are those sqlite3 3.3.1 gave on a filesystem with no free inodes; a
/// write with no arguments says `operation: 'executing'` instead.
SqliteException noRoomForJournal({String operation = 'executing statement'}) =>
    SqliteException(
      extendedResultCode: 14,
      message: 'unable to open database file',
      explanation: 'unable to open database file (code 14)',
      operation: operation,
      causingStatement: 'UPDATE "books" SET "last_read_cfi" = ?',
    );

/// Every progress save fails with [error].
class FailingProgress extends BookRepository {
  FailingProgress(super.db, this.error);

  final Object error;
  var saves = 0;

  @override
  Future<Book?> getBookById(int id) async => null;

  @override
  Future<void> updateProgress(
    int bookId,
    String cfi, {
    double? progress,
    String? href,
    double? hrefProgression,
  }) async {
    saves++;
    throw error;
  }
}
