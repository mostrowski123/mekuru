import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/features/backup/data/models/backup_manifest.dart';
import 'package:mekuru/features/backup/data/repositories/pending_book_data_repository.dart';
import 'package:mekuru/features/backup/data/services/backup_serializer.dart';
import 'package:mekuru/features/backup/data/services/book_match_service.dart';
import 'package:mekuru/features/backup/data/services/restore_service.dart';
import 'package:mekuru/features/reader/data/services/reader_settings_storage.dart';
import 'package:mekuru/features/settings/data/services/app_settings_storage.dart';
import 'package:mekuru/features/sync/data/repositories/server_connection_repository.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import 'shared/test_database.dart';

void main() {
  late AppDatabase db;
  late RestoreService restoreService;
  late PendingBookDataRepository pendingRepo;
  late Directory tempDir;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PreloadedAppSettings.initialThemeMode = ThemeMode.dark;
    PreloadedAppSettings.initialColorThemeName = null;
    db = createTestDatabase();
    pendingRepo = PendingBookDataRepository(db);
    restoreService = RestoreService(db, BookMatchService(), pendingRepo);
    tempDir = await Directory.systemTemp.createTemp('restore_service_test_');
  });

  tearDown(() async {
    await db.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  BackupManifest buildManifest({
    Map<String, dynamic>? appSettings,
    Map<String, dynamic>? readerSettings,
    List<BackupSavedWordEntry>? savedWords,
    List<BackupBookEntry>? books,
  }) {
    return BackupManifest(
      version: 1,
      createdAt: DateTime.utc(2026, 3, 5),
      settings: BackupSettings(
        app: appSettings ?? {},
        reader: readerSettings ?? {},
      ),
      savedWords: savedWords ?? [],
      books: books ?? [],
    );
  }

  // ── Settings ──

  group('restoreSettings', () {
    test('writes settings to SharedPreferences', () async {
      final manifest = buildManifest(
        appSettings: {'app.theme_mode': 'light', 'app.color_theme': 'blue'},
        readerSettings: {
          'reader.font_size': 24.0,
          'reader.keep_screen_on': true,
        },
      );

      final ok = await restoreService.restoreSettings(manifest);
      expect(ok, isTrue);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('app.theme_mode'), 'light');
      expect(prefs.getString('app.color_theme'), 'blue');
      expect(prefs.getDouble('reader.font_size'), 24.0);
      expect(prefs.getBool('reader.keep_screen_on'), true);
      expect(PreloadedAppSettings.initialThemeMode, ThemeMode.light);
      expect(PreloadedAppSettings.initialColorThemeName, 'blue');
    });

    test('a reader setting this version does not know is ignored', () async {
      // Test builds had a page turn choice; their backups still hold it.
      final manifest = buildManifest(
        readerSettings: {
          'reader.page_turn_style': 'none',
          'reader.manga_page_turn_animation': false,
        },
      );

      expect(await restoreService.restoreSettings(manifest), isTrue);
      final loaded = await SharedPreferencesReaderSettingsStorage().load();
      expect(loaded!.readerAnimations, isFalse);
    });
  });

  // ── Saved Words ──

  group('restoreSavedWords', () {
    test('adds new words', () async {
      final manifest = buildManifest(
        savedWords: [
          BackupSavedWordEntry(
            expression: '食べる',
            reading: 'たべる',
            glossaries: jsonEncode(['to eat']),
            sentenceContext: '',
            dateAdded: DateTime.utc(2026, 1, 1),
          ),
          BackupSavedWordEntry(
            expression: '飲む',
            reading: 'のむ',
            glossaries: jsonEncode(['to drink']),
            sentenceContext: '',
            dateAdded: DateTime.utc(2026, 1, 2),
          ),
        ],
      );

      final result = await restoreService.restoreSavedWords(manifest);

      expect(result.added, 2);
      expect(result.skipped, 0);

      final allWords = await db.select(db.savedWords).get();
      expect(allWords, hasLength(2));
    });

    test('skips duplicates by expression+reading', () async {
      // Pre-insert a word
      await db
          .into(db.savedWords)
          .insert(
            SavedWordsCompanion.insert(
              expression: '食べる',
              reading: const Value('たべる'),
              glossaries: '["to eat"]',
            ),
          );

      final manifest = buildManifest(
        savedWords: [
          BackupSavedWordEntry(
            expression: '食べる',
            reading: 'たべる',
            glossaries: jsonEncode(['to eat']),
            sentenceContext: '',
            dateAdded: DateTime.utc(2026, 1, 1),
          ),
          BackupSavedWordEntry(
            expression: '新しい',
            reading: 'あたらしい',
            glossaries: jsonEncode(['new']),
            sentenceContext: '',
            dateAdded: DateTime.utc(2026, 1, 2),
          ),
        ],
      );

      final result = await restoreService.restoreSavedWords(manifest);

      expect(result.added, 1);
      expect(result.skipped, 1);

      final allWords = await db.select(db.savedWords).get();
      expect(allWords, hasLength(2));
    });
  });

  // ── Books ──

  group('restoreBooks', () {
    test('applies data directly when matching book has no user data', () async {
      final bookId = await db
          .into(db.books)
          .insert(
            BooksCompanion.insert(title: 'Test Book', filePath: '/fake/path'),
          );

      final manifest = buildManifest(
        books: [
          BackupBookEntry(
            bookKey: 'epub::test book',
            title: 'Test Book',
            bookType: 'epub',
            readProgress: 0.5,
            lastReadCfi: 'epubcfi(/6/4)',
            bookmarks: [
              BackupBookmarkEntry(
                cfi: 'epubcfi(/6/8)',
                progress: 0.25,
                chapterTitle: 'Ch1',
                userNote: '',
                dateAdded: DateTime.utc(2026, 1, 1),
              ),
            ],
            highlights: [
              BackupHighlightEntry(
                cfiRange: 'epubcfi(/6/4,/1:0,/1:5)',
                selectedText: 'hello',
                color: 'yellow',
                userNote: '',
                dateAdded: DateTime.utc(2026, 1, 1),
              ),
            ],
          ),
        ],
      );

      final result = await restoreService.restoreBooks(manifest);

      expect(result.applied, 1);
      expect(result.pending, 0);
      expect(result.conflicts, isEmpty);

      // Verify book was updated
      final book = await (db.select(
        db.books,
      )..where((t) => t.id.equals(bookId))).getSingle();
      expect(book.readProgress, 0.5);
      expect(book.lastReadCfi, 'epubcfi(/6/4)');

      // Verify bookmark was inserted
      final bookmarks = await (db.select(
        db.bookmarks,
      )..where((t) => t.bookId.equals(bookId))).get();
      expect(bookmarks, hasLength(1));
      expect(bookmarks[0].cfi, 'epubcfi(/6/8)');

      // Verify highlight was inserted
      final highlights = await (db.select(
        db.highlights,
      )..where((t) => t.bookId.equals(bookId))).get();
      expect(highlights, hasLength(1));
      expect(highlights[0].selectedText, 'hello');
    });

    test(
      'returns conflict when matching book has existing user data',
      () async {
        await db
            .into(db.books)
            .insert(
              BooksCompanion.insert(
                title: 'Test Book',
                filePath: '/fake/path',
                readProgress: const Value(0.3),
                lastReadCfi: const Value('epubcfi(/6/2)'),
              ),
            );

        final manifest = buildManifest(
          books: [
            const BackupBookEntry(
              bookKey: 'epub::test book',
              title: 'Test Book',
              bookType: 'epub',
              readProgress: 0.8,
              bookmarks: [],
              highlights: [],
            ),
          ],
        );

        final result = await restoreService.restoreBooks(manifest);

        expect(result.applied, 0);
        expect(result.conflicts, hasLength(1));
        expect(result.conflicts[0].backupEntry.readProgress, 0.8);
        expect(result.conflicts[0].existingBook.readProgress, 0.3);
      },
    );

    test('hash keys match only exact same file content', () async {
      final matchDir = Directory(p.join(tempDir.path, 'match'))..createSync();
      final otherDir = Directory(p.join(tempDir.path, 'other'))..createSync();

      File(p.join(matchDir.path, 'content.txt')).writeAsStringSync('same file');
      File(
        p.join(otherDir.path, 'content.txt'),
      ).writeAsStringSync('different file');

      final matchId = await db
          .into(db.books)
          .insert(
            BooksCompanion.insert(title: 'Same Title', filePath: matchDir.path),
          );
      await db
          .into(db.books)
          .insert(
            BooksCompanion.insert(title: 'Same Title', filePath: otherDir.path),
          );

      final key = await BookMatchService().generateHashKeyForPath(
        matchDir.path,
        'epub',
      );
      expect(key, isNotNull);

      final manifest = buildManifest(
        books: [
          BackupBookEntry(
            bookKey: key!,
            title: 'Same Title',
            bookType: 'epub',
            readProgress: 0.66,
            lastReadCfi: 'epubcfi(/6/12)',
            bookmarks: const [],
            highlights: const [],
          ),
        ],
      );

      final result = await restoreService.restoreBooks(manifest);

      expect(result.applied, 1);
      expect(result.pending, 0);
      expect(result.conflicts, isEmpty);

      final matched = await (db.select(
        db.books,
      )..where((t) => t.id.equals(matchId))).getSingle();
      expect(matched.readProgress, 0.66);
      expect(matched.lastReadCfi, 'epubcfi(/6/12)');
    });

    test('creates pending entry when no matching book exists', () async {
      final manifest = buildManifest(
        books: [
          const BackupBookEntry(
            bookKey: 'epub::missing book',
            title: 'Missing Book',
            bookType: 'epub',
            readProgress: 0.6,
            bookmarks: [],
            highlights: [],
          ),
        ],
      );

      final result = await restoreService.restoreBooks(manifest);

      expect(result.applied, 0);
      expect(result.pending, 1);
      expect(result.conflicts, isEmpty);

      final pending = await pendingRepo.findByBookKey('epub::missing book');
      expect(pending, isNotNull);
    });

    test(
      'restores pending history after re-importing identical content',
      () async {
        final backupDir = Directory(p.join(tempDir.path, 'backup_content'))
          ..createSync();
        final restoredDir = Directory(p.join(tempDir.path, 'restored_content'))
          ..createSync();

        File(
          p.join(backupDir.path, 'chapter.txt'),
        ).writeAsStringSync('same content');
        File(
          p.join(restoredDir.path, 'chapter.txt'),
        ).writeAsStringSync('same content');

        final matchService = BookMatchService();
        final bookKey = await matchService.generateHashKeyForPath(
          backupDir.path,
          'epub',
        );
        expect(bookKey, isNotNull);

        final manifest = buildManifest(
          books: [
            BackupBookEntry(
              bookKey: bookKey!,
              title: 'Imported Later',
              bookType: 'epub',
              readProgress: 0.75,
              lastReadCfi: 'epubcfi(/6/14)',
              bookmarks: [
                BackupBookmarkEntry(
                  cfi: 'epubcfi(/6/18)',
                  progress: 0.9,
                  chapterTitle: 'Chapter 3',
                  userNote: 'Resume here',
                  dateAdded: DateTime.utc(2026, 1, 3),
                ),
              ],
              highlights: [
                BackupHighlightEntry(
                  cfiRange: 'epubcfi(/6/20,/1:0,/1:6)',
                  selectedText: 'sample',
                  color: 'yellow',
                  userNote: 'Important',
                  dateAdded: DateTime.utc(2026, 1, 4),
                ),
              ],
            ),
          ],
        );

        final restoreResult = await restoreService.restoreBooks(manifest);
        expect(restoreResult.applied, 0);
        expect(restoreResult.pending, 1);

        final bookId = await db
            .into(db.books)
            .insert(
              BooksCompanion.insert(
                title: 'Imported Later',
                filePath: restoredDir.path,
              ),
            );

        final restoredKey = await matchService.generateHashKeyForPath(
          restoredDir.path,
          'epub',
        );
        expect(restoredKey, bookKey);

        final pending = await pendingRepo.findByBookKey(restoredKey!);
        expect(pending, isNotNull);

        final entry = BackupSerializer.decodeBookEntry(pending!.dataJson);
        await restoreService.applyBookData(bookId, entry);
        await pendingRepo.deleteById(pending.id);

        final restoredBook = await (db.select(
          db.books,
        )..where((t) => t.id.equals(bookId))).getSingle();
        expect(restoredBook.readProgress, 0.75);
        expect(restoredBook.lastReadCfi, 'epubcfi(/6/14)');

        final bookmarks = await (db.select(
          db.bookmarks,
        )..where((t) => t.bookId.equals(bookId))).get();
        expect(bookmarks, hasLength(1));
        expect(bookmarks.single.cfi, 'epubcfi(/6/18)');
        expect(bookmarks.single.userNote, 'Resume here');

        final highlights = await (db.select(
          db.highlights,
        )..where((t) => t.bookId.equals(bookId))).get();
        expect(highlights, hasLength(1));
        expect(highlights.single.selectedText, 'sample');
        expect(highlights.single.userNote, 'Important');

        expect(await pendingRepo.findByBookKey(restoredKey), equals(null));
      },
    );

    test(
      'restoring unmatched book repeatedly keeps one pending row with latest data',
      () async {
        final firstManifest = buildManifest(
          books: [
            const BackupBookEntry(
              bookKey: 'epub::same title',
              title: 'Same Title',
              bookType: 'epub',
              readProgress: 0.2,
              bookmarks: [],
              highlights: [],
            ),
          ],
        );

        final secondManifest = buildManifest(
          books: [
            const BackupBookEntry(
              bookKey: 'epub::same title',
              title: 'Same Title',
              bookType: 'epub',
              readProgress: 0.9,
              bookmarks: [],
              highlights: [],
            ),
          ],
        );

        await restoreService.restoreBooks(firstManifest);
        await restoreService.restoreBooks(secondManifest);

        final allPending = await pendingRepo.getAll();
        expect(allPending, hasLength(1));

        final decoded = BackupSerializer.decodeBookEntry(
          allPending.single.dataJson,
        );
        expect(decoded.readProgress, 0.9);
      },
    );

    test('applyBookData overwrites existing progress', () async {
      final bookId = await db
          .into(db.books)
          .insert(
            BooksCompanion.insert(
              title: 'Test Book',
              filePath: '/fake/path',
              readProgress: const Value(0.3),
            ),
          );

      const entry = BackupBookEntry(
        bookKey: 'epub::test book',
        title: 'Test Book',
        bookType: 'epub',
        readProgress: 0.9,
        lastReadCfi: 'epubcfi(/6/20)',
        overrideVerticalText: true,
        overrideReadingDirection: 'rtl',
        bookmarks: [],
        highlights: [],
      );

      await restoreService.applyBookData(bookId, entry);

      final book = await (db.select(
        db.books,
      )..where((t) => t.id.equals(bookId))).getSingle();
      expect(book.readProgress, 0.9);
      expect(book.lastReadCfi, 'epubcfi(/6/20)');
      expect(book.overrideVerticalText, true);
      expect(book.overrideReadingDirection, 'rtl');
    });

    test('bookmark dedup skips existing CFIs', () async {
      final bookId = await db
          .into(db.books)
          .insert(
            BooksCompanion.insert(title: 'Test Book', filePath: '/fake/path'),
          );

      // Pre-insert a bookmark
      await db
          .into(db.bookmarks)
          .insert(
            BookmarksCompanion.insert(bookId: bookId, cfi: 'epubcfi(/6/4)'),
          );

      final entry = BackupBookEntry(
        bookKey: 'epub::test book',
        title: 'Test Book',
        bookType: 'epub',
        readProgress: 0.0,
        bookmarks: [
          BackupBookmarkEntry(
            cfi: 'epubcfi(/6/4)', // duplicate
            progress: 0.1,
            chapterTitle: '',
            userNote: '',
            dateAdded: DateTime.utc(2026, 1, 1),
          ),
          BackupBookmarkEntry(
            cfi: 'epubcfi(/6/8)', // new
            progress: 0.2,
            chapterTitle: '',
            userNote: '',
            dateAdded: DateTime.utc(2026, 1, 2),
          ),
        ],
        highlights: [],
      );

      await restoreService.applyBookData(bookId, entry);

      final bookmarks = await (db.select(
        db.bookmarks,
      )..where((t) => t.bookId.equals(bookId))).get();
      expect(bookmarks, hasLength(2)); // 1 existing + 1 new
    });

    test('highlight dedup skips existing cfiRanges', () async {
      final bookId = await db
          .into(db.books)
          .insert(
            BooksCompanion.insert(title: 'Test Book', filePath: '/fake/path'),
          );

      // Pre-insert a highlight
      await db
          .into(db.highlights)
          .insert(
            HighlightsCompanion.insert(
              bookId: bookId,
              cfiRange: 'epubcfi(/6/4,/1:0,/1:5)',
              selectedText: 'existing',
            ),
          );

      final entry = BackupBookEntry(
        bookKey: 'epub::test book',
        title: 'Test Book',
        bookType: 'epub',
        readProgress: 0.0,
        bookmarks: [],
        highlights: [
          BackupHighlightEntry(
            cfiRange: 'epubcfi(/6/4,/1:0,/1:5)', // duplicate
            selectedText: 'existing',
            color: 'yellow',
            userNote: '',
            dateAdded: DateTime.utc(2026, 1, 1),
          ),
          BackupHighlightEntry(
            cfiRange: 'epubcfi(/6/8,/1:0,/1:10)', // new
            selectedText: 'new highlight',
            color: 'blue',
            userNote: '',
            dateAdded: DateTime.utc(2026, 1, 2),
          ),
        ],
      );

      await restoreService.applyBookData(bookId, entry);

      final highlights = await (db.select(
        db.highlights,
      )..where((t) => t.bookId.equals(bookId))).get();
      expect(highlights, hasLength(2)); // 1 existing + 1 new
    });

    test(
      'conflict detection: book with bookmarks but no progress is a conflict',
      () async {
        final bookId = await db
            .into(db.books)
            .insert(
              BooksCompanion.insert(
                title: 'Test Book',
                filePath: '/fake/path',
                // readProgress defaults to 0, lastReadCfi is null
              ),
            );

        // Add a bookmark — this makes the book have user data
        await db
            .into(db.bookmarks)
            .insert(
              BookmarksCompanion.insert(bookId: bookId, cfi: 'epubcfi(/6/4)'),
            );

        final manifest = buildManifest(
          books: [
            const BackupBookEntry(
              bookKey: 'epub::test book',
              title: 'Test Book',
              bookType: 'epub',
              readProgress: 0.5,
              bookmarks: [],
              highlights: [],
            ),
          ],
        );

        final result = await restoreService.restoreBooks(manifest);
        expect(result.conflicts, hasLength(1));
      },
    );
  });

  group('restoreBooks — server connections', () {
    BackupManifest manifestWithLink({required String bookKey}) =>
        BackupManifest(
          version: 1,
          createdAt: DateTime.utc(2026, 9, 1),
          settings: const BackupSettings(app: {}, reader: {}),
          savedWords: const [],
          serverConnections: const [
            BackupServerConnection(
              id: 7,
              serverType: 'komga',
              name: 'NAS',
              baseUrl: 'http://nas:25600',
            ),
          ],
          books: [
            BackupBookEntry(
              bookKey: bookKey,
              title: '坊っちゃん',
              bookType: 'epub',
              lastReadCfi: 'epubcfi(/6/4)',
              readProgress: 0.4,
              bookmarks: const [],
              highlights: const [],
              serverLink: const BackupServerLink(
                connectionId: 7,
                remoteIds: '{"bookId":"b9","seriesId":"s2"}',
              ),
            ),
          ],
        );

    test('recreates connections disabled and relinks a matched book', () async {
      final bookId = await db
          .into(db.books)
          .insert(BooksCompanion.insert(title: '坊っちゃん', filePath: '/nope'));

      final result = await restoreService.restoreBooks(
        manifestWithLink(bookKey: 'epub::坊っちゃん'),
      );
      expect(result.applied, 1);

      final connections = await db.select(db.serverConnections).get();
      expect(connections, hasLength(1));
      expect(connections.single.enabled, isFalse);
      expect(connections.single.baseUrl, 'http://nas:25600');

      final book = await (db.select(
        db.books,
      )..where((t) => t.id.equals(bookId))).getSingle();
      expect(book.serverConnectionId, connections.single.id);
      expect(book.remoteIds, '{"bookId":"b9","seriesId":"s2"}');
      expect(book.lastSyncedAt, null);
    });

    test('reuses an existing connection with the same server URL', () async {
      final existingId = await db
          .into(db.serverConnections)
          .insert(
            ServerConnectionsCompanion.insert(
              serverType: 'komga',
              name: 'Mine',
              baseUrl: 'http://NAS:25600',
            ),
          );
      await db
          .into(db.books)
          .insert(BooksCompanion.insert(title: '坊っちゃん', filePath: '/n'));

      await restoreService.restoreBooks(
        manifestWithLink(bookKey: 'epub::坊っちゃん'),
      );

      final connections = await db.select(db.serverConnections).get();
      expect(connections, hasLength(1), reason: 'no duplicate created');
      expect(connections.single.enabled, isTrue, reason: 'left untouched');
      final book = await (db.select(
        db.books,
      )..where((t) => t.title.equals('坊っちゃん'))).getSingle();
      expect(book.serverConnectionId, existingId);
    });

    test('a book imported after its server was removed gets its data, not the '
        'link', () async {
      await restoreService.restoreBooks(
        manifestWithLink(bookKey: 'epub::坊っちゃん'),
      );
      final pending = await db.select(db.pendingBookDatas).getSingle();
      final connection = await db.select(db.serverConnections).getSingle();
      await ServerConnectionRepository(db).delete(connection.id);
      final bookId = await db
          .into(db.books)
          .insert(BooksCompanion.insert(title: '坊っちゃん', filePath: '/n'));

      await restoreService.applyBookData(
        bookId,
        BackupSerializer.decodeBookEntry(pending.dataJson),
      );

      final book = await db.select(db.books).getSingle();
      expect(book.readProgress, 0.4);
      expect((book.serverConnectionId, book.remoteIds), (null, null));
    });

    test('pending book data carries the remapped connection id', () async {
      // No local book matches — the entry goes to PendingBookDatas.
      await restoreService.restoreBooks(
        manifestWithLink(bookKey: 'epub::坊っちゃん'),
      );

      final connections = await db.select(db.serverConnections).get();
      final pendingRows = await db.select(db.pendingBookDatas).get();
      expect(pendingRows, hasLength(1));
      final entry = BackupSerializer.decodeBookEntry(
        pendingRows.single.dataJson,
      );
      expect(entry.serverLink, isNotNull);
      expect(entry.serverLink!.connectionId, connections.single.id);
    });
  });

  test('words, bookmarks and highlights that exist twice restore', () async {
    BackupSavedWordEntry word(String expression, String sentence) =>
        BackupSavedWordEntry(
          expression: expression,
          reading: 'よみ',
          glossaries: '[]',
          sentenceContext: sentence,
          dateAdded: DateTime.utc(2026),
        );
    final manifest = buildManifest(
      savedWords: [word('犬', 'one'), word('犬', 'two'), word('猫', 'three')],
    );
    // Already twice on this device, which used to stop the whole restore.
    for (var i = 0; i < 2; i++) {
      await db
          .into(db.savedWords)
          .insert(
            SavedWordsCompanion.insert(
              expression: '猫',
              reading: const Value('よみ'),
              glossaries: '[]',
            ),
          );
    }

    final first = await restoreService.restoreSavedWords(manifest);
    expect((first.added, first.skipped), (2, 1));
    final again = await restoreService.restoreSavedWords(manifest);
    expect((again.added, again.skipped), (0, 3));

    final bookId = await db
        .into(db.books)
        .insert(BooksCompanion.insert(title: 'T', filePath: '/none'));
    for (var i = 0; i < 2; i++) {
      await db
          .into(db.bookmarks)
          .insert(BookmarksCompanion.insert(bookId: bookId, cfi: 'a'));
      await db
          .into(db.highlights)
          .insert(
            HighlightsCompanion.insert(
              bookId: bookId,
              cfiRange: 'a',
              selectedText: 'x',
            ),
          );
    }
    BackupBookmarkEntry bookmark(String cfi) => BackupBookmarkEntry(
      cfi: cfi,
      progress: 0,
      chapterTitle: '',
      userNote: '',
      dateAdded: DateTime.utc(2026),
    );
    BackupHighlightEntry highlight(String range) => BackupHighlightEntry(
      cfiRange: range,
      selectedText: 'x',
      color: 'yellow',
      userNote: '',
      dateAdded: DateTime.utc(2026),
    );
    await restoreService.applyBookData(
      bookId,
      BackupBookEntry(
        bookKey: 'epub::t',
        title: 'T',
        bookType: 'epub',
        readProgress: 0.9,
        bookmarks: [bookmark('a'), bookmark('b')],
        highlights: [highlight('a'), highlight('b')],
      ),
    );
    expect(await db.select(db.bookmarks).get(), hasLength(3));
    expect(await db.select(db.highlights).get(), hasLength(3));
  });
}
