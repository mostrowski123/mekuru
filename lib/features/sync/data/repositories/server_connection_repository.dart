import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/features/backup/data/services/book_match_service.dart';

/// CRUD for server connections plus the book-link columns.
///
/// FK enforcement is off app-wide, so [delete] performs the manual
/// "cascade": it unlinks the connection's books (link columns only —
/// book files, progress, and stats are never touched).
class ServerConnectionRepository {
  final AppDatabase _db;

  ServerConnectionRepository(this._db);

  Stream<List<ServerConnection>> watchConnections() => (_db.select(
    _db.serverConnections,
  )..orderBy([(t) => OrderingTerm.asc(t.id)])).watch();

  Future<ServerConnection?> getById(int id) => (_db.select(
    _db.serverConnections,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> create({
    required String serverType,
    required String name,
    required String baseUrl,
    bool allowSelfSignedCert = false,
  }) => _db
      .into(_db.serverConnections)
      .insert(
        ServerConnectionsCompanion.insert(
          serverType: serverType,
          name: name,
          baseUrl: baseUrl,
          allowSelfSignedCert: Value(allowSelfSignedCert),
        ),
      );

  Future<void> updateConnection(
    int id, {
    String? name,
    String? baseUrl,
    bool? enabled,
    bool? allowSelfSignedCert,
  }) =>
      (_db.update(_db.serverConnections)..where((t) => t.id.equals(id))).write(
        ServerConnectionsCompanion(
          name: name != null ? Value(name) : const Value.absent(),
          baseUrl: baseUrl != null ? Value(baseUrl) : const Value.absent(),
          enabled: enabled != null ? Value(enabled) : const Value.absent(),
          allowSelfSignedCert: allowSelfSignedCert != null
              ? Value(allowSelfSignedCert)
              : const Value.absent(),
        ),
      );

  /// Unlink all books and delete the connection row: in one transaction, or
  /// [linkBook] could link a book between the two.
  Future<void> delete(int id) => _db.transaction(() async {
    await (_db.update(
      _db.books,
    )..where((t) => t.serverConnectionId.equals(id))).write(_unlinked);
    await (_db.delete(
      _db.serverConnections,
    )..where((t) => t.id.equals(id))).go();
  });

  /// Unlink one book (e.g. the server no longer has it), which makes it
  /// eligible for relinking again. Link columns only, like [delete].
  Future<void> unlinkBook(int bookId) => (_db.update(
    _db.books,
  )..where((t) => t.id.equals(bookId))).write(_unlinked);

  static const _unlinked = BooksCompanion(
    serverConnectionId: Value(null),
    remoteIds: Value(null),
    lastSyncedAt: Value(null),
  );

  /// Link a local book to a server book. Metadata-only: never touches the
  /// book's files or reading data. Not to a connection that is gone, as when
  /// its server was removed while the book was still being imported: nothing
  /// would ever match or link such a book again.
  Future<void> linkBook(
    int bookId,
    int connectionId,
    Map<String, String> remoteIds,
  ) => _db.transaction(() async {
    if (await getById(connectionId) == null) return;
    await (_db.update(_db.books)..where((t) => t.id.equals(bookId))).write(
      BooksCompanion(
        serverConnectionId: Value(connectionId),
        remoteIds: Value(jsonEncode(remoteIds)),
      ),
    );
  });

  Future<List<Book>> booksLinkedTo(int connectionId) => (_db.select(
    _db.books,
  )..where((t) => t.serverConnectionId.equals(connectionId))).get();

  /// The local book already linked to the server book identified by [ids],
  /// or null. Identity is the primary remote id. Several can be linked to the
  /// same one; with [addedSince] only a book that was added from then on counts.
  Future<Book?> findLinkedBook(
    int connectionId,
    Map<String, String> ids, {
    DateTime? addedSince,
  }) async {
    final primary = primaryRemoteId(ids);
    if (primary == null) return null;
    final linked =
        await (_db.select(_db.books)..where(
              (t) =>
                  t.serverConnectionId.equals(connectionId) &
                  (addedSince == null
                      ? const Constant(true)
                      : t.dateAdded.isBiggerOrEqualValue(addedSince)),
            ))
            .get();
    for (final book in linked) {
      final stored = decodeRemoteIds(book.remoteIds);
      if (stored != null && primaryRemoteId(stored) == primary) return book;
    }
    return null;
  }

  /// An unlinked local book of [bookType] whose title matches [title] under
  /// [BookMatchService.normalizeTitle], or null.
  Future<Book?> findUnlinkedTitleMatch(String title, String bookType) async {
    final normalized = BookMatchService.normalizeTitle(title);
    if (normalized.isEmpty) return null;
    final candidates =
        await (_db.select(_db.books)..where(
              (t) =>
                  t.serverConnectionId.isNull() & t.bookType.equals(bookType),
            ))
            .get();
    for (final book in candidates) {
      if (BookMatchService.normalizeTitle(book.title) == normalized) {
        return book;
      }
    }
    return null;
  }

  /// The primary remote id of a `RemoteBook.ids` bundle (Komga `bookId`,
  /// Kavita `chapterId`).
  static String? primaryRemoteId(Map<String, String> ids) =>
      ids['bookId'] ?? ids['chapterId'];

  /// Decode a `Books.remoteIds` JSON string; null when absent or malformed.
  static Map<String, String>? decodeRemoteIds(String? json) {
    if (json == null || json.isEmpty) return null;
    try {
      return (jsonDecode(json) as Map<String, dynamic>).map(
        (key, value) => MapEntry(key, '$value'),
      );
    } catch (_) {
      return null;
    }
  }
}
