// ignore_for_file: discarded_futures
import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/features/sync/data/models/remote_models.dart';
import 'package:mekuru/features/sync/data/repositories/server_connection_repository.dart';

import 'server_client.dart';

/// Builds a client for a connection (async: credentials load from secure
/// storage); injectable so tests can fake servers.
typedef ServerClientFactory =
    Future<ServerClient> Function(ServerConnection connection);

typedef _Link = ({ServerClient client, Map<String, String> ids});

/// Bidirectional progress sync for server-linked books.
///
/// Rules (deliberately simple — progress can be delayed, never lost):
/// - A local progress write schedules a debounced fire-and-forget push.
/// - On book open: push local first when it is newer than the last sync,
///   then pull; the remote result is applied only when its timestamp is
///   strictly newer than the local one. Timestamps come from two different
///   clocks (server vs device) — accepted limitation, the same one every
///   sync client of these servers lives with.
/// - Failures are swallowed after logging: the next write or open retries.
class ProgressSyncService {
  final AppDatabase _db;
  final ServerConnectionRepository _connections;
  final ServerClientFactory _clientFactory;
  final Duration pushDebounce;

  final Map<int, Timer> _pushTimers = {};
  final Map<int, ServerClient> _clients = {};

  /// Books whose open-time reconcile is in flight. The reader's restore
  /// relocation writes progress meanwhile; pushing that would race the pull.
  final Set<int> _openSyncs = {};
  StreamSubscription<List<ServerConnection>>? _connectionsSub;
  bool _disposed = false;

  /// How long page-turn pushes to a connection pause after a request to it
  /// never reached the server (a home server while the phone is out, say).
  /// Opening a book and Sync Now still try. Any answer lifts the pause, and so
  /// does an edit of a connection.
  static const unreachablePause = Duration(minutes: 5);
  final DateTime Function() _now;
  final Map<int, DateTime> _unreachableUntil = {};

  /// Told about each book unlinked because its server no longer has it, so
  /// the user learns why the book stopped syncing.
  final void Function(Book book)? onLinkDropped;

  ProgressSyncService({
    required AppDatabase db,
    required ServerConnectionRepository connections,
    required ServerClientFactory clientFactory,
    this.pushDebounce = const Duration(seconds: 2),
    DateTime Function()? now,
    this.onLinkDropped,
  }) : _db = db,
       _connections = connections,
       _clientFactory = clientFactory,
       _now = now ?? DateTime.now {
    // Connection edits (URL/credentials) invalidate cached clients.
    _connectionsSub = _connections.watchConnections().listen((_) {
      for (final client in _clients.values) {
        client.dispose();
      }
      _clients.clear();
      _unreachableUntil.clear();
    });
  }

  void dispose() {
    _disposed = true;
    _connectionsSub?.cancel();
    for (final timer in _pushTimers.values) {
      timer.cancel();
    }
    _pushTimers.clear();
    for (final client in _clients.values) {
      client.dispose();
    }
    _clients.clear();
  }

  /// Debounced fire-and-forget push, hooked to BookRepository progress
  /// writes. No-ops while the book's open-time sync is still reconciling.
  void schedulePush(int bookId) {
    if (_disposed || _openSyncs.contains(bookId)) return;
    _pushTimers[bookId]?.cancel();
    _pushTimers[bookId] = Timer(pushDebounce, () async {
      _pushTimers.remove(bookId);
      try {
        await pushBook(bookId, skipIfUnreachable: true);
      } catch (e) {
        debugPrint('[Sync] push failed for book $bookId: $e');
      }
    });
  }

  /// Push the book's current progress to its server, if linked and enabled.
  /// False when nothing was sent, as for a book that has no place yet.
  Future<bool> pushBook(int bookId, {bool skipIfUnreachable = false}) async {
    final book = await _bookById(bookId);
    final connectionId = book?.serverConnectionId;
    if (book == null || connectionId == null) return false;
    if (skipIfUnreachable && _pausedAsUnreachable(connectionId)) return false;
    final link = await _linkFor(book);
    final progress = _localProgress(book);
    if (link == null || progress == null) return false;
    // Success and failure are counted here so every caller (debounced write,
    // open-time reconcile, Sync Now) feeds the same rate.
    try {
      await link.client.pushProgress(link.ids, progress);
      _noteReachability(connectionId, link.client);
      await _markSynced(bookId);
      countUsage('sync.progress_pushed', attrs: {'format': book.bookType});
      return true;
    } catch (e) {
      _noteReachability(connectionId, link.client, e);
      if (!await _unlinkIfGone(book, link, e)) {
        logFailure('sync.progress_pushed', e, attrs: _failureAttrs(book, e));
      }
      rethrow;
    }
  }

  /// Sync at book-open time: pull, adopt a strictly newer remote state,
  /// otherwise push local state that changed since the last sync.
  ///
  /// Returns the remote progress when it was strictly newer and has been
  /// persisted locally — the caller may additionally move the open reader
  /// to it. Returns null (silently, logging only) on any failure.
  Future<RemoteProgress?> syncOnOpen(Book book) async {
    _openSyncs.add(book.id);
    _Link? link;
    try {
      link = await _linkFor(book);
      if (link == null) return null;

      final localAt = book.lastReadAt;
      final syncedAt = book.lastSyncedAt;
      final remote = await link.client.pullProgress(link.ids);
      _noteReachability(book.serverConnectionId!, link.client);

      // Remote wins only when strictly newer than both the last local read
      // and the last sync: a record this device pushed is stamped after
      // lastReadAt, so lastReadAt alone would re-apply it on every open.
      // The book's times are stored in whole seconds: cut the server's to
      // match, or this device's own push can read as newer than its sync.
      final remoteAt = remote?.lastModified?.copyWith(
        millisecond: 0,
        microsecond: 0,
      );
      final remoteNewer =
          remote != null &&
          (localAt == null ||
              (remoteAt != null &&
                  remoteAt.isAfter(localAt) &&
                  (syncedAt == null || remoteAt.isAfter(syncedAt))));
      if (!remoteNewer) {
        // Local wins; push it if it has changed since the last sync.
        final progress = _hasUnsyncedReading(book)
            ? _localProgress(book)
            : null;
        if (progress != null) {
          await link.client.pushProgress(link.ids, progress);
          await _markSynced(book.id);
        }
        return null;
      }

      if (!await _applyRemote(book, remote)) return null;
      logUsage('sync.progress_pulled', attrs: {'format': book.bookType});
      // An EPUB apply completes when the reader jumps there and saves the
      // CFI (that write's push marks the sync). Marking here would let a
      // jump that never happens — reader closed before epub.js locations
      // exist — pass for reconciled.
      if (book.bookType == 'manga') await _markSynced(book.id);
      return remote;
    } catch (e) {
      // Fire-and-forget: transport errors, a proxy's HTML login page, or a
      // secure-storage failure all just log; the next open retries.
      debugPrint('[Sync] syncOnOpen failed: $e');
      final connectionId = book.serverConnectionId;
      if (connectionId != null) {
        _noteReachability(connectionId, link?.client, e);
      }
      if (link == null || !await _unlinkIfGone(book, link, e)) {
        logFailure('sync.open_sync', e, attrs: _failureAttrs(book, e));
      }
      return null;
    } finally {
      _openSyncs.remove(book.id);
    }
  }

  /// [syncOnOpen] by book id — for callers that only hold an id (e.g. the
  /// bulk link flow's one-time sync of freshly linked books).
  Future<RemoteProgress?> syncBookById(int bookId) async {
    final book = await _bookById(bookId);
    if (book == null) return null;
    return syncOnOpen(book);
  }

  /// Push every linked book of every enabled connection whose local state
  /// is newer than its last sync. Returns how many were sent, and how many
  /// could not be. A server that doesn't answer is asked no more: that can take
  /// fifteen seconds for each book.
  Future<({int pushed, int failed})> syncAll() async {
    var pushed = 0;
    var failed = 0;
    final connections = await _connections.watchConnections().first;
    for (final connection in connections.where((c) => c.enabled)) {
      final books = await _connections.booksLinkedTo(connection.id);
      var isAway = false;
      for (final book in books) {
        if (!_hasUnsyncedReading(book)) continue;
        if (isAway) {
          if (_localProgress(book) != null) failed++;
          continue;
        }
        try {
          if (await pushBook(book.id)) pushed++;
        } catch (e) {
          debugPrint('[Sync] syncAll push failed: $e');
          failed++;
          isAway = _pausedAsUnreachable(connection.id);
        }
      }
    }
    return (pushed: pushed, failed: failed);
  }

  // ──────────────── internals ────────────────

  Future<Book?> _bookById(int id) =>
      (_db.select(_db.books)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Local reading newer than the last sync — the push condition.
  static bool _hasUnsyncedReading(Book book) {
    final readAt = book.lastReadAt;
    final syncedAt = book.lastSyncedAt;
    return readAt != null && (syncedAt == null || readAt.isAfter(syncedAt));
  }

  bool _pausedAsUnreachable(int connectionId) {
    final until = _unreachableUntil[connectionId];
    return until != null && _now().isBefore(until);
  }

  /// A request of [client] that never reached the server starts the
  /// [unreachablePause]; any other outcome lifts it. When an edit closed the
  /// client meanwhile, that says nothing of the server.
  void _noteReachability(
    int connectionId,
    ServerClient? client, [
    Object? error,
  ]) {
    if (_clients[connectionId] != client) return;
    if (error is SyncException && error.isUnreachable) {
      _unreachableUntil[connectionId] = _now().add(unreachablePause);
    } else {
      _unreachableUntil.remove(connectionId);
    }
  }

  /// Whether [error] meant the server no longer has [book] (a rescan or
  /// rebuild gave it a new id, or the connection now points at another
  /// server). If so the book is unlinked, which lets the browse screen and
  /// bulk link offer it again; its files and reading data stay. A 404 alone
  /// is no proof: an older Komga 404s EPUB progression, and a wrong URL 404s
  /// everything. So the book lookup itself must 404 while the server still
  /// passes its connection test.
  Future<bool> _unlinkIfGone(Book book, _Link link, Object error) async {
    if (error is! SyncException || error.statusCode != 404) return false;
    try {
      await link.client.pullProgress(link.ids);
      return false;
    } catch (e) {
      if (e is! SyncException || e.statusCode != 404) return false;
    }
    try {
      await link.client.testConnection();
    } catch (_) {
      return false;
    }
    await _connections.unlinkBook(book.id);
    logUsage('sync.link_dropped', attrs: {'format': book.bookType});
    onLinkDropped?.call(book);
    return true;
  }

  Map<String, Object> _failureAttrs(Book book, Object error) => {
    'format': book.bookType,
    if (error case SyncException(:final reason?)) 'reason': reason,
  };

  Future<_Link?> _linkFor(Book book) async {
    final connectionId = book.serverConnectionId;
    final ids = ServerConnectionRepository.decodeRemoteIds(book.remoteIds);
    if (connectionId == null || ids == null) return null;
    var client = _clients[connectionId];
    if (client == null) {
      final connection = await _connections.getById(connectionId);
      if (connection == null || !connection.enabled) return null;
      client = await _clientFactory(connection);
      _clients[connectionId] = client;
    }
    return (client: client, ids: ids);
  }

  /// The book's local progress as a [RemoteProgress], or null when there is
  /// nothing meaningful to push yet.
  RemoteProgress? _localProgress(Book book) {
    final completed = book.readProgress >= 0.995;
    if (book.bookType == 'manga') {
      final cfi = book.lastReadCfi ?? '';
      // Scroll mode stores 'scroll:<px>' — approximate via readProgress.
      final page = cfi.startsWith('scroll:')
          ? (book.totalPages > 1
                ? (book.readProgress * (book.totalPages - 1)).round()
                : null)
          : int.tryParse(cfi);
      if (page == null || (page <= 0 && !completed)) return null;
      return RemoteProgress(
        page: page,
        completed: completed,
        totalProgression: book.readProgress.clamp(0.0, 1.0),
      );
    }
    if (book.lastReadHref == null && book.readProgress <= 0) return null;
    return RemoteProgress(
      href: book.lastReadHref,
      progression: book.lastReadProgression,
      totalProgression: book.readProgress.clamp(0.0, 1.0),
      completed: completed,
    );
  }

  /// Persist a newer remote state; false (nothing written) when the record
  /// carries nothing this book type can apply. Writes progress fields only —
  /// never lastReadAt (so this apply can't masquerade as local reading) and,
  /// for EPUBs, never the CFI (the on-open jump uses totalProgression; a
  /// stale CFI is still the best offline fallback).
  Future<bool> _applyRemote(Book book, RemoteProgress remote) async {
    if (book.bookType == 'manga') {
      final remotePage = remote.page;
      if (remotePage == null) return false;
      final page = remotePage.clamp(
        0,
        book.totalPages > 0 ? book.totalPages - 1 : remotePage,
      );
      final progress = book.totalPages > 1
          ? page / (book.totalPages - 1)
          : (remote.completed ? 1.0 : 0.0);
      await (_db.update(_db.books)..where((t) => t.id.equals(book.id))).write(
        BooksCompanion(
          lastReadCfi: Value('$page'),
          readProgress: Value(progress.clamp(0.0, 1.0)),
        ),
      );
      return true;
    }
    final total = remote.totalProgression;
    if (book.bookType != 'epub' || total == null) return false;
    await (_db.update(_db.books)..where((t) => t.id.equals(book.id))).write(
      BooksCompanion(
        readProgress: Value(total.clamp(0.0, 1.0)),
        lastReadHref: remote.href != null
            ? Value(remote.href)
            : const Value.absent(),
        lastReadProgression: remote.progression != null
            ? Value(remote.progression)
            : const Value.absent(),
      ),
    );
    return true;
  }

  Future<DateTime> _markSynced(int bookId) async {
    final now = DateTime.now();
    await (_db.update(_db.books)..where((t) => t.id.equals(bookId))).write(
      BooksCompanion(lastSyncedAt: Value(now)),
    );
    return now;
  }
}
