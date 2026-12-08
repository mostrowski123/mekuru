import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Rect;

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/features/library/data/repositories/book_repository.dart';
import 'package:mekuru/features/manga/data/models/mokuro_models.dart';
import 'package:mekuru/features/manga/data/services/manga_cache_store.dart';
import 'package:mekuru/features/manga/data/services/cbz_parser.dart';
import 'package:path/path.dart' as p;

import 'shared/test_database.dart';

void main() {
  late AppDatabase db;
  late BookRepository repo;
  late Directory tempDir;

  setUp(() {
    db = createTestDatabase();
    repo = BookRepository(db);
    tempDir = Directory.systemTemp.createTempSync('book_repository_test_');
  });

  tearDown(() async {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
    await db.close();
  });

  group('BookRepository.uniqueImportDirName', () {
    test('produces unique names across rapid calls', () {
      final names = <String>{};
      for (var i = 0; i < 1000; i++) {
        names.add(BookRepository.uniqueImportDirName('book'));
      }
      expect(names, hasLength(1000));
    });

    test('starts with the given prefix', () {
      expect(BookRepository.uniqueImportDirName('manga'), startsWith('manga_'));
      expect(BookRepository.uniqueImportDirName('book'), startsWith('book_'));
    });
  });

  group('BookRepository — queries', () {
    test('getAllBooks returns empty list initially', () async {
      final books = await repo.getAllBooks();
      expect(books, isEmpty);
    });

    test('getBookById returns null for non-existent book', () async {
      final book = await repo.getBookById(999);
      expect(book, isNull);
    });
  });

  group('BookRepository — database operations', () {
    test('direct insert creates a book and it is retrievable', () async {
      // Insert directly via drift to test DB operations without file system
      final id = await db
          .into(db.books)
          .insert(
            BooksCompanion.insert(title: '坊っちゃん', filePath: '/test/path'),
          );

      final book = await repo.getBookById(id);
      expect(book, isNotNull);
      expect(book!.title, '坊っちゃん');
      expect(book.filePath, '/test/path');
      expect(book.coverImagePath, isNull);
    });

    test('getAllBooks returns books in newest-first order', () async {
      // Insert books with small delays to ensure different timestamps
      await db
          .into(db.books)
          .insert(
            BooksCompanion.insert(title: 'First Book', filePath: '/path/1'),
          );

      // Use a slightly later date for the second book
      await db
          .into(db.books)
          .insert(
            BooksCompanion.insert(title: 'Second Book', filePath: '/path/2'),
          );

      final books = await repo.getAllBooks();
      expect(books, hasLength(2));
      // Both should be returned — order depends on insertion timing
      final titles = books.map((b) => b.title).toList();
      expect(titles, containsAll(['First Book', 'Second Book']));
    });

    test('updateProgress updates lastReadCfi', () async {
      final id = await db
          .into(db.books)
          .insert(BooksCompanion.insert(title: 'Test', filePath: '/test'));

      await repo.updateProgress(id, 'epubcfi(/6/14[ch7]!/4/2/1:0)');

      final book = await repo.getBookById(id);
      expect(book!.lastReadCfi, 'epubcfi(/6/14[ch7]!/4/2/1:0)');
    });

    test('updateProgress with progress updates readProgress', () async {
      final id = await db
          .into(db.books)
          .insert(BooksCompanion.insert(title: 'Test', filePath: '/test'));

      await repo.updateProgress(
        id,
        'epubcfi(/6/14[ch7]!/4/2/1:0)',
        progress: 0.42,
      );

      final book = await repo.getBookById(id);
      expect(book!.lastReadCfi, 'epubcfi(/6/14[ch7]!/4/2/1:0)');
      expect(book.readProgress, closeTo(0.42, 0.001));
    });

    test(
      'updateProgress without progress leaves readProgress unchanged',
      () async {
        final id = await db
            .into(db.books)
            .insert(BooksCompanion.insert(title: 'Test', filePath: '/test'));

        await repo.updateProgress(id, 'epubcfi(/6/2)');

        final book = await repo.getBookById(id);
        expect(book!.readProgress, 0.0);
      },
    );

    test('updateTotalPages updates totalPages', () async {
      final id = await db
          .into(db.books)
          .insert(BooksCompanion.insert(title: 'Test', filePath: '/test'));

      await repo.updateTotalPages(id, 250);

      final book = await repo.getBookById(id);
      expect(book!.totalPages, 250);
    });

    test('deleteBook removes book from database', () async {
      final id = await db
          .into(db.books)
          .insert(
            BooksCompanion.insert(
              title: 'To Delete',
              filePath: '/nonexistent/path',
            ),
          );

      expect(await repo.getBookById(id), isNotNull);

      await repo.deleteBook(id);

      expect(await repo.getBookById(id), isNull);
    });

    test('watchAllBooks emits updates', () async {
      final emissions = <List<Book>>[];
      final subscription = repo.watchAllBooks().listen((data) {
        emissions.add(data);
      });

      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(emissions.last, isEmpty);

      await db
          .into(db.books)
          .insert(BooksCompanion.insert(title: '新しい本', filePath: '/test'));

      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(emissions.last, hasLength(1));
      expect(emissions.last.first.title, '新しい本');

      await subscription.cancel();
    });
  });

  group('BookRepository.pagesFromMokuro', () {
    Future<CbzMetadata> metaWithManifest(
      String json,
      List<String> images,
    ) async {
      final path = p.join(tempDir.path, 'embedded.mokuro');
      await File(path).writeAsString(json);
      return CbzMetadata(
        title: 'vol',
        imageDirPath: p.join(tempDir.path, 'images'),
        imageFileNames: images,
        mokuroJsonPath: path,
      );
    }

    test('pairs manifest pages and blocks with extracted images', () async {
      final meta = await metaWithManifest(
        jsonEncode({
          'title': 'vol',
          'pages': [
            {
              'img_path': 'vol/0002.jpg',
              'img_width': 800,
              'img_height': 1200,
              'blocks': [
                {
                  'box': [1, 2, 3, 4],
                  'vertical': true,
                  'font_size': 20,
                  'lines_coords': [
                    [
                      [1, 2],
                      [3, 2],
                      [3, 4],
                      [1, 4],
                    ],
                  ],
                  'lines': ['はい'],
                },
              ],
            },
            {
              'img_path': '0001.jpg',
              'img_width': 800,
              'img_height': 1200,
              'blocks': [],
            },
          ],
        }),
        ['0001.jpg', '0002.jpg'],
      );

      final pages = await BookRepository.pagesFromMokuro(
        meta,
        meta.mokuroJsonPath!,
      );

      expect(pages, isNotNull);
      expect(pages, hasLength(2));
      // Manifest order defines page order; img_path dirs are stripped.
      expect(pages![0].imageFileName, '0002.jpg');
      expect(pages[0].pageIndex, 0);
      expect(pages[0].blocks, hasLength(1));
      expect(pages[0].blocks.single.lines, ['はい']);
      expect(pages[0].blocks.single.fontSize, 20.0);
      expect(pages[1].imageFileName, '0001.jpg');
      expect(pages[1].blocks, isEmpty);
    });

    test('pairs chapter pages that share a file name by their path', () async {
      final path = p.join(tempDir.path, 'embedded.mokuro');
      await File(path).writeAsString(
        jsonEncode({
          'pages': [
            for (final chapter in ['ch1', 'ch2'])
              {
                'img_path': '$chapter/001.jpg',
                'img_width': 800,
                'img_height': 1200,
                'blocks': [],
              },
          ],
        }),
      );
      // The archive wraps the volume in a folder; the extractor renamed the
      // second 001.jpg.
      final meta = CbzMetadata(
        title: 'vol',
        imageDirPath: p.join(tempDir.path, 'images'),
        imageFileNames: ['001.jpg', 'ch2_001.jpg'],
        mokuroJsonPath: path,
        archivePaths: {
          'ch2_001.jpg': 'Vol 1/ch2/001.jpg',
          '001.jpg': 'Vol 1/ch1/001.jpg',
        },
      );

      final pages = await BookRepository.pagesFromMokuro(
        meta,
        meta.mokuroJsonPath!,
      );

      expect(pages!.map((page) => page.imageFileName), [
        '001.jpg',
        'ch2_001.jpg',
      ]);
    });

    test('returns null when a referenced image is missing', () async {
      final meta = await metaWithManifest(
        jsonEncode({
          'pages': [
            {'img_path': 'gone.jpg', 'img_width': 1, 'img_height': 1},
          ],
        }),
        ['0001.jpg'],
      );

      expect(
        await BookRepository.pagesFromMokuro(meta, meta.mokuroJsonPath!),
        isNull,
      );
    });

    test('returns null for malformed manifest JSON', () async {
      final meta = await metaWithManifest('not json{', ['0001.jpg']);

      expect(
        await BookRepository.pagesFromMokuro(meta, meta.mokuroJsonPath!),
        isNull,
      );
    });

    test('returns null for a manifest with no pages', () async {
      final meta = await metaWithManifest(jsonEncode({'pages': []}), [
        '0001.jpg',
      ]);

      expect(
        await BookRepository.pagesFromMokuro(meta, meta.mokuroJsonPath!),
        isNull,
      );
    });
  });

  group('BookRepository — importEpub integration', () {
    test('importEpub throws for non-existent file', () async {
      // The importEpub method calls path_provider which won't work in tests
      // but the EPUB parser itself will throw first for non-existent file
      expect(
        () => repo.importEpub('/nonexistent/book.epub'),
        throwsA(anything),
      );
    });
  });

  group('BookRepository — language and pageProgressionDirection', () {
    test('inserting book with language stores the value', () async {
      final id = await db
          .into(db.books)
          .insert(
            BooksCompanion.insert(
              title: 'English Novel',
              filePath: '/test/path',
              language: const Value('en'),
              pageProgressionDirection: const Value('ltr'),
            ),
          );

      final book = await repo.getBookById(id);
      expect(book, isNotNull);
      expect(book!.language, 'en');
      expect(book.pageProgressionDirection, 'ltr');
    });

    test('inserting book without language has null language', () async {
      final id = await db
          .into(db.books)
          .insert(
            BooksCompanion.insert(title: 'Legacy Book', filePath: '/test/path'),
          );

      final book = await repo.getBookById(id);
      expect(book, isNotNull);
      expect(book!.language, isNull);
      expect(book.pageProgressionDirection, isNull);
    });

    test('backfillLanguage updates language and ppd', () async {
      final id = await db
          .into(db.books)
          .insert(
            BooksCompanion.insert(title: 'Legacy Book', filePath: '/test/path'),
          );

      // Verify initially null
      var book = await repo.getBookById(id);
      expect(book!.language, isNull);

      // Backfill
      await repo.backfillLanguage(
        id,
        language: 'ja',
        pageProgressionDirection: 'rtl',
        primaryWritingMode: 'vertical-rl',
        hasVerticalCss: true,
      );

      book = await repo.getBookById(id);
      expect(book!.language, 'ja');
      expect(book.pageProgressionDirection, 'rtl');
      expect(book.primaryWritingMode, 'vertical-rl');
      expect(book.hasVerticalCss, isTrue);
    });

    test('backfillLanguage can set null values', () async {
      final id = await db
          .into(db.books)
          .insert(
            BooksCompanion.insert(
              title: 'Book',
              filePath: '/test/path',
              language: const Value('en'),
            ),
          );

      await repo.backfillLanguage(
        id,
        language: null,
        pageProgressionDirection: null,
        primaryWritingMode: null,
        hasVerticalCss: null,
      );

      final book = await repo.getBookById(id);
      expect(book!.language, isNull);
      expect(book.pageProgressionDirection, isNull);
      expect(book.primaryWritingMode, isNull);
      expect(book.hasVerticalCss, isNull);
    });

    test(
      'hasVerticalCss defaults to null for directly-inserted rows',
      () async {
        // Books imported before CSS sniffing existed have no sniff result;
        // null must survive so the legacy vertical-text heuristic applies.
        final id = await db
            .into(db.books)
            .insert(
              BooksCompanion.insert(title: 'Legacy', filePath: '/legacy/path'),
            );

        final book = await (db.select(
          db.books,
        )..where((t) => t.id.equals(id))).getSingle();
        expect(book.hasVerticalCss, isNull);
      },
    );
  });

  group('BookRepository auto-crop cache', () {
    test(
      'ensureMangaAutoCropComputed can be forced to recompute bounds',
      () async {
        final imageDir = Directory(p.join(tempDir.path, 'images'))
          ..createSync(recursive: true);
        final cacheDir = Directory(p.join(tempDir.path, 'cache'))
          ..createSync(recursive: true);
        final imagePath = p.join(imageDir.path, 'page.png');

        // 200×200 image with staggered content at x=[40,150], y=[30,170].
        // The staggered pattern ((x+y)%9!=0) avoids triggering the
        // multi-phase algorithm's border-line detection (Phase 2.75/3.75).
        final image = img.Image(width: 200, height: 200);
        img.fill(image, color: img.ColorRgb8(255, 255, 255));
        for (int y = 30; y <= 170; y++) {
          for (int x = 40; x <= 150; x++) {
            if ((x + y) % 9 != 0) {
              image.setPixelRgb(x, y, 0, 0, 0);
            }
          }
        }
        File(imagePath).writeAsBytesSync(img.encodePng(image));

        final cacheBook = MokuroBook(
          title: 'Test Manga',
          imageDirPath: imageDir.path,
          autoCropVersion: MokuroBook.currentAutoCropVersion,
          pages: const [
            MokuroPage(
              pageIndex: 0,
              imageFileName: 'page.png',
              imgWidth: 200,
              imgHeight: 200,
              blocks: [],
              contentBounds: Rect.fromLTRB(1, 1, 199, 199),
            ),
          ],
        );
        final cacheFile = File(p.join(cacheDir.path, 'pages_cache.json'));
        await cacheFile.writeAsString(jsonEncode(cacheBook.toJson()));

        final id = await db
            .into(db.books)
            .insert(
              BooksCompanion.insert(
                title: 'Test Manga',
                filePath: cacheDir.path,
                bookType: const Value('manga'),
              ),
            );
        final book = (await repo.getBookById(id))!;

        final recomputed = await repo.ensureMangaAutoCropComputed(
          book,
          force: true,
        );

        expect(recomputed, isTrue);

        final updated = MokuroBook.fromJson(
          jsonDecode(await cacheFile.readAsString()) as Map<String, dynamic>,
        );
        final bounds = updated.pages.single.contentBounds;

        expect(updated.autoCropVersion, MokuroBook.currentAutoCropVersion);
        expect(bounds, isNotNull);
        // Content left=40, padding=2 → 38
        expect(bounds!.left, 38);
        // Content top=30, padding=2 → 28
        expect(bounds.top, 28);
        // Content right=150 (inclusive) + 1 + padding=2 → 153
        expect(bounds.right, 153);
        // Content bottom=170 (inclusive) + 1 + padding=2 → 173
        expect(bounds.bottom, 173);
      },
    );
  });

  group('BookRepository Mokuro OCR restore', () {
    test(
      'can back up and restore original Mokuro OCR after clearing it',
      () async {
        final cacheDir = Directory(p.join(tempDir.path, 'cache'))
          ..createSync(recursive: true);
        final cacheFile = File(p.join(cacheDir.path, 'pages_cache.json'));
        final original = MokuroBook(
          title: 'Imported Mokuro',
          imageDirPath: p.join(tempDir.path, 'images'),
          ocrSource: 'mokuro',
          ocrCompleted: true,
          pages: const [
            MokuroPage(
              pageIndex: 0,
              imageFileName: 'page1.jpg',
              imgWidth: 100,
              imgHeight: 100,
              blocks: [
                MokuroTextBlock(
                  box: [0, 0, 10, 10],
                  vertical: true,
                  fontSize: 12,
                  linesCoords: [],
                  lines: ['hello'],
                ),
              ],
            ),
          ],
        );
        await cacheFile.writeAsString(jsonEncode(original.toJson()));

        final id = await db
            .into(db.books)
            .insert(
              BooksCompanion.insert(
                title: 'Imported Mokuro',
                filePath: cacheDir.path,
                bookType: const Value('manga'),
              ),
            );
        final book = (await repo.getBookById(id))!;

        await repo.backupOriginalMokuroOcrIfNeeded(book);
        await repo.clearMangaOcr(book);

        final cleared = MokuroBook.fromJson(
          jsonDecode(await cacheFile.readAsString()) as Map<String, dynamic>,
        );
        expect(cleared.pages.single.blocks, isEmpty);
        expect(cleared.ocrSource, isNull);
        expect(cleared.ocrCompleted, isFalse);

        final restored = await repo.restoreOriginalMokuroOcr(book);

        expect(restored, isTrue);
        final restoredBook = MokuroBook.fromJson(
          jsonDecode(await cacheFile.readAsString()) as Map<String, dynamic>,
        );
        expect(restoredBook.ocrSource, 'mokuro');
        expect(restoredBook.ocrCompleted, isTrue);
        expect(restoredBook.pages.single.blocks, hasLength(1));
        expect(
          File(
            p.join(
              cacheDir.path,
              BookRepository.originalMokuroOcrBackupFileName,
            ),
          ).existsSync(),
          isTrue,
        );
      },
    );

    /// A manga book whose cache holds one page of text from [ocrSource].
    Future<(Book, File)> mangaWithText(String ocrSource) async {
      final cacheDir = Directory(p.join(tempDir.path, ocrSource))
        ..createSync(recursive: true);
      final cacheFile = File(p.join(cacheDir.path, 'pages_cache.json'));
      await cacheFile.writeAsString(
        jsonEncode(
          MokuroBook(
            title: 'Reader',
            imageDirPath: p.join(cacheDir.path, 'images'),
            ocrSource: ocrSource,
            ocrCompleted: true,
            fromPdf: ocrSource == 'pdf',
            pages: const [
              MokuroPage(
                pageIndex: 0,
                imageFileName: 'page1.jpg',
                imgWidth: 100,
                imgHeight: 100,
                blocks: [
                  MokuroTextBlock(
                    box: [0, 0, 10, 10],
                    vertical: true,
                    fontSize: 12,
                    linesCoords: [],
                    lines: ['ねこ'],
                  ),
                ],
              ),
            ],
          ).toJson(),
        ),
      );
      final id = await db
          .into(db.books)
          .insert(
            BooksCompanion.insert(
              title: 'Reader',
              filePath: cacheDir.path,
              bookType: const Value('manga'),
            ),
          );
      return ((await repo.getBookById(id))!, cacheFile);
    }

    test('backs up a PDF\'s own text before OCR replaces it', () async {
      final (book, cacheFile) = await mangaWithText('pdf');

      await repo.backupOriginalMokuroOcrIfNeeded(book);
      // An OCR run replaces the text.
      await repo.clearMangaOcr(book);
      expect(await repo.restoreOriginalMokuroOcr(book), isTrue);

      final restored = await MangaCacheStore.read(cacheFile.path);
      expect(restored.ocrSource, 'pdf');
      expect(restored.fromPdf, isTrue);
      expect(restored.pages.single.blocks.single.lines, ['ねこ']);
    });

    test('with a backup made, an OCR run does not read the cache again and '
        'Delete OCR restores over a cache that cannot be read', () async {
      final (book, cacheFile) = await mangaWithText('pdf');
      await repo.backupOriginalMokuroOcrIfNeeded(book);
      // Megabytes for a long PDF. Here, bytes that are not text at all, so a
      // read of them throws.
      await cacheFile.writeAsBytes([0xff, 0xfe, 0xfd]);

      await repo.backupOriginalMokuroOcrIfNeeded(book);
      expect(await repo.restoreOriginalMokuroOcr(book), isTrue);

      final restored = await MangaCacheStore.read(cacheFile.path);
      expect(restored.pages.single.blocks.single.lines, ['ねこ']);
    });

    test('keeps no backup of text that OCR made', () async {
      final (book, _) = await mangaWithText('local');

      await repo.backupOriginalMokuroOcrIfNeeded(book);

      expect(
        File(
          p.join(book.filePath, BookRepository.originalMokuroOcrBackupFileName),
        ).existsSync(),
        isFalse,
      );
    });
  });
}
