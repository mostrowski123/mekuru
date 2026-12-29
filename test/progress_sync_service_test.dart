import 'dart:async';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/features/library/data/repositories/book_repository.dart';
import 'package:mekuru/features/sync/data/models/remote_models.dart';
import 'package:mekuru/features/sync/data/repositories/server_connection_repository.dart';
import 'package:mekuru/features/sync/data/services/progress_sync_service.dart';
import 'package:mekuru/features/sync/data/services/server_client.dart';

import 'shared/fake_server_client.dart';
import 'shared/test_database.dart';

class FakeServerClient extends StubServerClient {
  RemoteProgress? pullResult;

  /// Thrown by every progress call; [pushFailure] by pushes alone.
  SyncException? failure;
  SyncException? pushFailure;
  SyncException? connectionFailure;
  final List<(Map<String, String>, RemoteProgress)> pushes = [];
  int pushCalls = 0;
  int pullCalls = 0;

  @override
  Future<void> testConnection() async {
    if (connectionFailure != null) throw connectionFailure!;
  }

  @override
  Future<RemoteProgress?> pullProgress(Map<String, String> ids) async {
    if (failure != null) throw failure!;
    pullCalls++;
    return pullResult;
  }

  @override
  Future<void> pushProgress(
    Map<String, String> ids,
    RemoteProgress progress,
  ) async {
    pushCalls++;
    final error = failure ?? pushFailure;
    if (error != null) throw error;
    pushes.add((ids, progress));
  }
}

/// A server that takes a push and says nothing, until its client is closed.
class SilentServerClient extends FakeServerClient {
  final _asked = Completer<void>();
  final _closed = Completer<void>();

  Future<void> get asked => _asked.future;

  @override
  Future<void> pushProgress(
    Map<String, String> ids,
    RemoteProgress progress,
  ) async {
    pushCalls++;
    if (!_asked.isCompleted) _asked.complete();
    await _closed.future;
    throw const SyncException(0, 'Connection closed');
  }

  @override
  void dispose() {
    if (!_closed.isCompleted) _closed.complete();
  }
}

void main() {
  late AppDatabase db;
  late ServerConnectionRepository connections;
  late FakeServerClient client;
  late ProgressSyncService service;
  late int connectionId;
  late DateTime now;
  late List<int> dropped;

  final readAt = DateTime.utc(2026, 9, 1, 10);
  final before = DateTime.utc(2026, 9, 1, 9);
  final after = DateTime.utc(2026, 9, 1, 11);

  setUp(() async {
    db = createTestDatabase();
    connections = ServerConnectionRepository(db);
    client = FakeServerClient();
    now = DateTime.utc(2026, 9, 24, 12);
    dropped = [];
    service = ProgressSyncService(
      db: db,
      connections: connections,
      clientFactory: (_) async => client,
      pushDebounce: const Duration(milliseconds: 5),
      now: () => now,
      onLinkDropped: (book) => dropped.add(book.id),
    );
    connectionId = await connections.create(
      serverType: 'komga',
      name: 'Home',
      baseUrl: 'http://nas',
    );
  });

  tearDown(() async {
    BookRepository.onProgressWritten = null;
    service.dispose();
    await db.close();
  });

  Future<Book> insertLinkedManga({
    String? cfi = '5',
    double progress = 0.25,
    DateTime? lastReadAt,
    DateTime? lastSyncedAt,
    int totalPages = 21,
  }) async {
    final id = await db
        .into(db.books)
        .insert(
          BooksCompanion.insert(
            title: '漫画',
            filePath: '/m',
            bookType: const Value('manga'),
            totalPages: Value(totalPages),
            lastReadCfi: Value(cfi),
            readProgress: Value(progress),
            lastReadAt: Value(lastReadAt),
            lastSyncedAt: Value(lastSyncedAt),
            serverConnectionId: Value(connectionId),
            remoteIds: const Value('{"bookId":"b1","seriesId":"s1"}'),
          ),
        );
    return (await (db.select(
      db.books,
    )..where((t) => t.id.equals(id))).getSingle());
  }

  Future<Book> reload(int id) =>
      (db.select(db.books)..where((t) => t.id.equals(id))).getSingle();

  test('progress writes push via the debounced repository hook', () async {
    final repo = BookRepository(db);
    BookRepository.onProgressWritten = service.schedulePush;
    final book = await insertLinkedManga(lastReadAt: readAt);

    await repo.updateProgress(book.id, '7', progress: 0.35);
    expect(client.pushes, isEmpty, reason: 'push is debounced');
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(client.pushes, hasLength(1));
    final (ids, pushed) = client.pushes.single;
    expect(ids['bookId'], 'b1');
    expect(pushed.page, 7);
    expect(pushed.completed, isFalse);
    expect((await reload(book.id)).lastSyncedAt, isNotNull);
  });

  test('rapid writes collapse into one push', () async {
    final repo = BookRepository(db);
    BookRepository.onProgressWritten = service.schedulePush;
    final book = await insertLinkedManga(lastReadAt: readAt);

    for (var page = 6; page <= 10; page++) {
      await repo.updateProgress(book.id, '$page', progress: page / 20);
    }
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(client.pushes, hasLength(1));
    expect(client.pushes.single.$2.page, 10);
  });

  test('syncOnOpen pushes first when local is newer than last sync', () async {
    final book = await insertLinkedManga(
      lastReadAt: readAt,
      lastSyncedAt: before,
    );
    client.pullResult = null;

    final remote = await service.syncOnOpen(book);

    expect(remote, isNull);
    expect(client.pushes, hasLength(1));
    expect(client.pushes.single.$2.page, 5);
  });

  test('syncOnOpen applies a strictly newer remote state', () async {
    final book = await insertLinkedManga(lastReadAt: readAt);
    client.pullResult = RemoteProgress(
      page: 12,
      completed: false,
      lastModified: after,
    );

    final remote = await service.syncOnOpen(book);

    expect(remote, isNotNull);
    expect(remote!.page, 12);
    final updated = await reload(book.id);
    expect(updated.lastReadCfi, '12');
    expect(updated.readProgress, closeTo(12 / 20, 0.001));
    // Applying remote state must not masquerade as local reading.
    expect(updated.lastReadAt, book.lastReadAt);
    expect(updated.lastSyncedAt, isNotNull);
  });

  test('syncOnOpen never lowers local progress when local is newer', () async {
    final book = await insertLinkedManga(
      cfi: '15',
      progress: 0.75,
      lastReadAt: readAt,
      lastSyncedAt: readAt,
    );
    client.pullResult = RemoteProgress(
      page: 3,
      completed: false,
      lastModified: before,
    );

    final remote = await service.syncOnOpen(book);

    expect(remote, isNull);
    final unchanged = await reload(book.id);
    expect(unchanged.lastReadCfi, '15');
    expect(unchanged.readProgress, 0.75);
  });

  test('a remote state without a timestamp loses to local reading', () async {
    final book = await insertLinkedManga(lastReadAt: readAt);
    client.pullResult = const RemoteProgress(page: 12);

    expect(await service.syncOnOpen(book), isNull);
    expect((await reload(book.id)).lastReadCfi, '5');
  });

  test('a remote state applies to a never-read local book', () async {
    final book = await insertLinkedManga(
      cfi: null,
      progress: 0.0,
      lastReadAt: null,
    );
    client.pullResult = const RemoteProgress(page: 8);

    final remote = await service.syncOnOpen(book);

    expect(remote, isNotNull);
    expect((await reload(book.id)).lastReadCfi, '8');
  });

  test('epub apply writes progress fields but never the CFI', () async {
    final id = await db
        .into(db.books)
        .insert(
          BooksCompanion.insert(
            title: '小説',
            filePath: '/e',
            bookType: const Value('epub'),
            lastReadCfi: const Value('epubcfi(/6/4!/4/2/1:0)'),
            readProgress: const Value(0.2),
            lastReadAt: Value(readAt),
            serverConnectionId: Value(connectionId),
            remoteIds: const Value('{"bookId":"b2","epub":"true"}'),
          ),
        );
    final book = await reload(id);
    client.pullResult = RemoteProgress(
      href: 'OEBPS/ch5.xhtml',
      progression: 0.5,
      totalProgression: 0.6,
      lastModified: after,
    );

    final remote = await service.syncOnOpen(book);

    expect(remote, isNotNull);
    final updated = await reload(id);
    expect(updated.readProgress, closeTo(0.6, 0.001));
    expect(updated.lastReadHref, 'OEBPS/ch5.xhtml');
    expect(updated.lastReadProgression, closeTo(0.5, 0.001));
    expect(updated.lastReadCfi, 'epubcfi(/6/4!/4/2/1:0)');
    expect(updated.lastReadAt, book.lastReadAt);
  });

  test('an unreachable server fails silently and changes nothing', () async {
    final book = await insertLinkedManga(
      lastReadAt: readAt,
      lastSyncedAt: before,
    );
    client.failure = const SyncException(0, 'refused');

    expect(await service.syncOnOpen(book), isNull);
    final unchanged = await reload(book.id);
    expect(unchanged.lastReadCfi, '5');
    expect(unchanged.lastSyncedAt!.toUtc(), before);
  });

  Future<void> correctAddress() =>
      connections.updateConnection(connectionId, baseUrl: 'http://nas2');

  group('after a request never reaches the server', () {
    late Book book;

    setUp(() async {
      book = await insertLinkedManga(lastReadAt: readAt);
      client.failure = const SyncException(0, 'No route to host');
      await expectLater(
        service.pushBook(book.id),
        throwsA(isA<SyncException>()),
      );
      client.failure = null;
    });

    Future<int> pushesAfterPageTurn() async {
      service.schedulePush(book.id);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      return client.pushes.length;
    }

    test('page-turn pushes pause until the pause runs out', () async {
      expect(await pushesAfterPageTurn(), 0);

      now = now.add(ProgressSyncService.unreachablePause);
      expect(await pushesAfterPageTurn(), 1);
    });

    test('an edit of the server lifts the pause', () async {
      await correctAddress();
      expect(await pushesAfterPageTurn(), 1);
    });

    test('opening the book still tries and lifts the pause', () async {
      await service.syncOnOpen(book);
      expect(client.pullCalls, 1);

      final pushed = client.pushes.length;
      expect(await pushesAfterPageTurn(), pushed + 1);
    });
  });

  group('a request that an edit of the server cut off', () {
    late SilentServerClient silent;

    setUp(() {
      silent = SilentServerClient();
      service.dispose();
      service = ProgressSyncService(
        db: db,
        connections: connections,
        clientFactory: (connection) async =>
            connection.baseUrl == 'http://nas' ? silent : client,
        pushDebounce: const Duration(milliseconds: 5),
      );
    });

    test('has Sync Now go on at the new address', () async {
      for (var i = 0; i < 4; i++) {
        await insertLinkedManga(lastReadAt: readAt);
      }
      final syncing = service.syncAll();
      await silent.asked;
      await correctAddress();
      final result = await syncing;
      expect((result.pushed, result.failed), (3, 1));
      expect((silent.pushCalls, client.pushCalls), (1, 3));
    });

    test('keeps no page turned after it from being pushed', () async {
      final book = await insertLinkedManga(lastReadAt: readAt);
      service.schedulePush(book.id);
      await silent.asked;
      await correctAddress();
      await pumpEventQueue();
      service.schedulePush(book.id);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect((silent.pushCalls, client.pushCalls), (1, 1));
    });
  });

  group('when the server no longer has a linked book', () {
    late Book book;

    setUp(() async {
      book = await insertLinkedManga(lastReadAt: readAt);
      client.failure = const SyncException(404, 'GET /api/v1/books/b1');
    });

    Future<void> expectUnlinked() async {
      final unlinked = await reload(book.id);
      expect(unlinked.serverConnectionId, isNull);
      expect(unlinked.remoteIds, isNull);
      expect(unlinked.lastReadCfi, '5', reason: 'reading data stays');
      expect(dropped, [book.id]);
    }

    test('opening it unlinks it and reports the drop', () async {
      expect(await service.syncOnOpen(book), isNull);
      await expectUnlinked();
    });

    test('a page turn or Sync Now unlinks it too', () async {
      await expectLater(
        service.pushBook(book.id),
        throwsA(isA<SyncException>()),
      );
      await expectUnlinked();
    });

    test('a 404 from the progress write alone keeps the link', () async {
      // An older Komga 404s the EPUB progression endpoint of a live book.
      client.failure = null;
      client.pushFailure = const SyncException(404, 'PUT …/progression');
      await expectLater(
        service.pushBook(book.id),
        throwsA(isA<SyncException>()),
      );
      expect((await reload(book.id)).serverConnectionId, connectionId);
      expect(dropped, isEmpty);
    });

    test('a server failing its connection test keeps the link', () async {
      // A wrong URL 404s everything; that must not unlink the library.
      client.connectionFailure = const SyncException(404, 'GET /libraries');
      await service.syncOnOpen(book);
      expect((await reload(book.id)).serverConnectionId, connectionId);
      expect(dropped, isEmpty);
    });
  });

  test("a refused push logs the server's reason code", () async {
    final reasons = <Object?>[];
    usageLogSinkOverride = (message, attributes, {required isWarning}) =>
        reasons.add(attributes['reason']?.value);
    addTearDown(() => usageLogSinkOverride = null);
    final book = await insertLinkedManga(lastReadAt: readAt);
    client.pushFailure = const SyncException(
      400,
      'PUT …/progression',
      reason: 'invalid_progression',
    );

    await expectLater(service.pushBook(book.id), throwsA(isA<SyncException>()));

    expect(reasons, ['invalid_progression']);
  });

  test('unlinked books and disabled connections are ignored', () async {
    final unlinkedId = await db
        .into(db.books)
        .insert(BooksCompanion.insert(title: 'local', filePath: '/l'));
    final unlinked = await reload(unlinkedId);
    expect(await service.syncOnOpen(unlinked), isNull);

    final linked = await insertLinkedManga(lastReadAt: readAt);
    await connections.updateConnection(connectionId, enabled: false);
    // Let the cache-invalidation stream event land before the next call.
    await Future<void>.delayed(Duration.zero);
    expect(await service.syncOnOpen(linked), isNull);
    expect(client.pullCalls, 0);
    expect(client.pushes, isEmpty);
  });

  test('syncAll pushes only books with unsynced local reading', () async {
    await insertLinkedManga(lastReadAt: readAt, lastSyncedAt: before);
    await insertLinkedManga(lastReadAt: readAt, lastSyncedAt: after);
    await insertLinkedManga(lastReadAt: null);

    final result = await service.syncAll();

    expect(result.pushed, 1);
    expect(result.failed, 0);
    expect(client.pushes, hasLength(1));
  });

  test('Sync Now asks a server that is away once, and goes on with the '
      'others', () async {
    client.pushFailure = const SyncException(0, 'PATCH …/read-progress');
    for (var i = 0; i < 3; i++) {
      await insertLinkedManga(lastReadAt: readAt);
    }
    // Has no place yet, so it isn't one that could not be sent.
    await insertLinkedManga(cfi: '0', progress: 0, lastReadAt: readAt);
    connectionId = await connections.create(
      serverType: 'komga',
      name: 'Office',
      baseUrl: 'http://office',
    );
    await insertLinkedManga(lastReadAt: readAt);
    final office = FakeServerClient();
    service.dispose();
    service = ProgressSyncService(
      db: db,
      connections: connections,
      clientFactory: (connection) async =>
          connection.id == connectionId ? office : client,
    );

    var result = await service.syncAll();
    expect((result.pushed, result.failed), (1, 3));
    expect(client.pushCalls, 1);

    // What it answers is about one book, and says nothing of the next.
    client.pushFailure = const SyncException(500, 'PATCH …/read-progress');
    result = await service.syncAll();
    expect((result.pushed, result.failed), (0, 3));
    expect(client.pushCalls, 1 + 3);
  });

  test('a push after a page turn that fails is only logged', () async {
    final logged = <String>[];
    usageLogSinkOverride = (event, _, {required isWarning}) =>
        logged.add(event);
    addTearDown(() => usageLogSinkOverride = null);
    final book = await insertLinkedManga(lastReadAt: readAt);
    client.pushFailure = const SyncException(500, 'PATCH …/read-progress');

    // Nobody waits for it: what it throws would fail the test.
    service.schedulePush(book.id);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(logged, ['sync.progress_pushed']);
  });

  // Pushed (lastSyncedAt) after the last local read; the server echoes that
  // push back stamped between the two, or part-way into the second of the
  // sync, which the book's whole-second times cannot tell from its start.
  for (final (stamped, echoedAt) in [
    ('before its sync', readAt.add(const Duration(minutes: 30))),
    ('in the second of its sync', after.add(const Duration(milliseconds: 400))),
  ]) {
    test('syncOnOpen ignores the record this device pushed $stamped', () async {
      final book = await insertLinkedManga(
        lastReadAt: readAt,
        lastSyncedAt: after,
      );
      client.pullResult = RemoteProgress(page: 12, lastModified: echoedAt);

      expect(await service.syncOnOpen(book), isNull);
      expect((await reload(book.id)).lastReadCfi, '5');
    });
  }

  test(
    'an epub remote with no whole-book fraction is not marked synced',
    () async {
      final id = await db
          .into(db.books)
          .insert(
            BooksCompanion.insert(
              title: '小説',
              filePath: '/e',
              bookType: const Value('epub'),
              lastReadAt: Value(readAt),
              serverConnectionId: Value(connectionId),
              remoteIds: const Value('{"bookId":"b2","epub":"true"}'),
            ),
          );
      client.pullResult = RemoteProgress(page: 40, lastModified: after);

      expect(await service.syncOnOpen(await reload(id)), isNull);
      expect((await reload(id)).lastSyncedAt, isNull);
    },
  );
}
