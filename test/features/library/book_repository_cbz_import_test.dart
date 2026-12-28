import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/core/platform/icloud_files.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/features/library/data/repositories/book_repository.dart';
import 'package:mekuru/features/manga/data/models/mokuro_models.dart';
import 'package:mekuru/features/manga/data/services/mokuro_parser.dart';
import 'package:path/path.dart' as p;
import 'package:rar_reader/rar_reader.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import '../../shared/epub_fixtures.dart';
import '../../shared/fake_icloud.dart';
import '../../shared/fake_path_provider.dart';
import '../../shared/rar_fixtures.dart';
import '../../shared/test_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late BookRepository repo;
  late Directory tempDir;

  setUp(() {
    db = createTestDatabase();
    repo = BookRepository(db);
    tempDir = Directory.systemTemp.createTempSync('cbz_import_test_');
    PathProviderPlatform.instance = FakePathProviderPlatform(tempDir.path);
  });

  tearDown(() async {
    await db.close();
    if (tempDir.existsSync()) {
      try {
        tempDir.deleteSync(recursive: true);
      } catch (_) {
        // Windows can hold locks on freshly written files.
      }
    }
  });

  List<int> png(int width, int height) =>
      img.encodePng(img.Image(width: width, height: height));

  Future<String> createCbz(
    String name,
    Map<String, List<int>> entries, {
    Directory? directory,
  }) async {
    final archive = Archive();
    for (final entry in entries.entries) {
      archive.addFile(ArchiveFile(entry.key, entry.value.length, entry.value));
    }
    final path = p.join((directory ?? tempDir).path, '$name.cbz');
    await File(path).writeAsBytes(ZipEncoder().encode(archive));
    return path;
  }

  Future<MokuroBook> readPagesCache(String bookFilePath) async {
    final cacheFile = File(p.join(bookFilePath, 'pages_cache.json'));
    return MokuroBook.fromJson(
      jsonDecode(await cacheFile.readAsString()) as Map<String, dynamic>,
    );
  }

  group('a manga without pages is refused, not imported empty', () {
    // An empty book used to reach the library (MEKURU-1R, 2026-10-01). The
    // message reaches Sentry, so it names no title.
    final noPages = throwsA(
      isA<Exception>().having(
        (e) => '$e',
        'message',
        allOf(
          contains('No pages'),
          isNot(contains('no_images')),
          isNot(contains('Volume')),
        ),
      ),
    );

    test('a CBZ without images', () async {
      final cbzPath = await createCbz('no_images', {
        'notes.txt': utf8.encode('not a page'),
      });

      await expectLater(repo.importCbz(cbzPath), noPages);
      expect(await db.select(db.books).get(), isEmpty);
    });

    test('a .mokuro file without usable pages', () async {
      final mokuroPath = p.join(tempDir.path, 'Volume.mokuro');
      await File(mokuroPath).writeAsString(
        jsonEncode({
          'title': 'Volume',
          'volume': 'Volume',
          'pages': [
            {'img_width': 1000, 'img_height': 1500, 'blocks': []},
          ],
        }),
      );

      await expectLater(repo.importMangaFromFile(mokuroPath), noPages);
      expect(await db.select(db.books).get(), isEmpty);
    });

    Matcher refusedSaying(String text) =>
        throwsA(isA<NoPagesException>().having((e) => '$e', 'message', text));

    test('an archive of archives says what it held instead', () async {
      // MEKURU-3C: telemetry only had "No pages found." to go on.
      final cbzPath = await createCbz('bundle', {
        'Vol 1.cbz': [0x50, 0x4B, 0x03, 0x04],
        'Vol 2.cbz': [0x50, 0x4B, 0x03, 0x04],
        'readme.txt': utf8.encode('synthetic'),
      });
      const text = 'No pages found. Other files: cbz=2, txt=1';

      await expectLater(repo.importCbz(cbzPath), refusedSaying(text));
      expect(
        sanitizeErrorText(text),
        text,
        reason: 'telemetry must keep the counts the scrubber sees',
      );
    });

    test('an archive of empty folders says that it lists no files', () async {
      final cbzPath = await createCbz('folders', {'Vol 1/': const []});

      await expectLater(
        repo.importCbz(cbzPath),
        refusedSaying('No pages found: the archive lists no files.'),
      );
    });

    test('a file that is no whole zip is damaged, not without pages', () async {
      // MEKURU-3E: these used to read as an archive that lists no files.
      final whole = await File(
        await createCbz('whole', {'1.png': png(30, 40)}),
      ).readAsBytes();
      for (final (name, bytes) in [
        ('cut off', whole.sublist(0, whole.length - 30)),
        ('empty', ZipEncoder().encode(Archive())),
        ('a web page', utf8.encode('<!DOCTYPE html><p>Not found</p>')),
      ]) {
        final path = p.join(tempDir.path, '$name.cbz');
        await File(path).writeAsBytes(bytes);

        await expectLater(
          repo.importCbz(path),
          throwsFormatException,
          reason: name,
        );
      }
      expect(await db.select(db.books).get(), isEmpty);
    });

    test('names the six commonest kinds, most first', () {
      const error = NoPagesException(
        archiveFiles: {
          'a': 1,
          'b': 3,
          'c': 3,
          'd': 2,
          'e': 1,
          'f': 1,
          'g': 1,
          'h': 5,
        },
      );

      expect(
        '$error',
        'No pages found. Other files: h=5, b=3, c=3, d=2, a=1, e=1',
      );
    });

    test('a refusal that is not about an archive reads as before', () {
      expect('${const NoPagesException()}', 'No pages found.');
    });
  });

  group('BookRepository.importCbz', () {
    test('each page keeps its own dimensions after the natural sort', () async {
      // The archive order, the natural-sorted order, and the sizes are all
      // deliberately different. Dimensions are collected during extraction but
      // imageFileNames is natural-sorted afterwards, so a page must be matched
      // by name — an index-aligned lookup would silently mismatch here.
      final cbzPath = await createCbz('sorted', {
        'page_10.png': png(30, 40),
        'page_2.png': png(10, 20),
        'page_1.png': png(50, 60),
      });

      final book = (await repo.importCbz(cbzPath)).book;
      final cache = await readPagesCache(book.filePath);

      expect(cache.pages.map((page) => page.imageFileName), [
        'page_1.png',
        'page_2.png',
        'page_10.png',
      ], reason: 'pages must be in natural order');
      expect(cache.pages.map((page) => '${page.imgWidth}x${page.imgHeight}'), [
        '50x60',
        '10x20',
        '30x40',
      ], reason: 'each page must carry the size of its own image');
      expect(cache.pages.map((page) => page.pageIndex), [0, 1, 2]);
    });

    test('records the book with a page count and manga type', () async {
      final cbzPath = await createCbz('counted', {
        'a.png': png(8, 8),
        'b.png': png(8, 8),
      });

      final book = (await repo.importCbz(cbzPath)).book;

      expect(book.title, 'counted');
      expect(book.bookType, 'manga');
      expect(book.totalPages, 2);
      expect(book.coverImagePath, contains('a.png'));
      expect(await repo.getAllBooks(), hasLength(1));
    });

    test('falls back to zero for a page whose header is unreadable', () async {
      final cbzPath = await createCbz('partly_bad', {
        'good.png': png(12, 34),
        // Passes the extension filter but carries no usable header.
        'bad.jpg': [0xFF, 0xD8, 0xFF, 0xE0, 0, 0, 0, 0],
      });

      final book = (await repo.importCbz(cbzPath)).book;
      final cache = await readPagesCache(book.filePath);

      final bad = cache.pages.firstWhere((pg) => pg.imageFileName == 'bad.jpg');
      final good = cache.pages.firstWhere(
        (pg) => pg.imageFileName == 'good.png',
      );
      expect([bad.imgWidth, bad.imgHeight], [0, 0]);
      expect([good.imgWidth, good.imgHeight], [12, 34]);
      expect(
        cache.pages,
        hasLength(2),
        reason: 'an unreadable page must not be dropped from the book',
      );
    });

    test('imports JPEG pages, not only PNG', () async {
      final cbzPath = await createCbz('jpeg_pages', {
        'p1.jpg': img.encodeJpg(img.Image(width: 64, height: 96)),
      });

      final cache = await readPagesCache(
        (await repo.importCbz(cbzPath)).book.filePath,
      );

      expect(
        [cache.pages.single.imgWidth, cache.pages.single.imgHeight],
        [64, 96],
      );
    });

    test('reports progress monotonically from 0 to 1', () async {
      final cbzPath = await createCbz('progress', {
        'a.png': png(8, 8),
        'b.png': png(8, 8),
        'c.png': png(8, 8),
        'd.png': png(8, 8),
      });
      final seen = <double>[];

      await repo.importCbz(cbzPath, onProgress: seen.add);

      expect(seen, isNotEmpty);
      expect(seen.last, 1.0);
      expect(seen.first, greaterThan(0.0));
      for (var i = 1; i < seen.length; i++) {
        expect(
          seen[i],
          greaterThanOrEqualTo(seen[i - 1]),
          reason: 'progress must never go backwards',
        );
      }
    });

    test('leaves OCR unmarked so it can be run later', () async {
      final cbzPath = await createCbz('no_ocr', {'a.png': png(8, 8)});

      final imported = await repo.importCbz(cbzPath);
      final cache = await readPagesCache(imported.book.filePath);

      expect(imported.hasOcr, isFalse);
      expect(cache.ocrCompleted, isFalse);
      expect(cache.pages.single.blocks, isEmpty);
    });

    List<int> comicInfo(String fields) =>
        utf8.encode('<?xml version="1.0"?><ComicInfo>$fields</ComicInfo>');

    test('ComicInfo names the book and sets its direction', () async {
      final cbzPath = await createCbz('file_name', {
        '1.png': png(8, 12),
        'ComicInfo.xml': comicInfo(
          '<Series>葬送のフリーレン</Series><Number>2</Number>'
          '<Manga>YesAndRightToLeft</Manga>',
        ),
      });

      final book = (await repo.importCbz(cbzPath)).book;

      expect(book.title, '葬送のフリーレン 2');
      expect(book.pageProgressionDirection, 'rtl');
    });

    test('a server download keeps the title the server gave it', () async {
      final cbzPath = await createCbz('file_name', {
        '1.png': png(8, 12),
        'ComicInfo.xml': comicInfo('<Title>ComicInfo title</Title>'),
      });

      final book = (await repo.importCbz(cbzPath, title: 'Server title')).book;

      expect(book.title, 'Server title');
    });

    test('ComicInfo double pages stand alone, counted in page order', () async {
      // Archive order 10, 2, 1; page order 1, 2, 10: Image 1 is 2.png.
      final cbzPath = await createCbz('doubles', {
        '10.png': png(8, 12),
        '2.png': png(8, 12),
        '1.png': png(8, 12),
        'ComicInfo.xml': comicInfo(
          '<Pages><Page Image="1" DoublePage="True"/></Pages>',
        ),
      });

      final book = (await repo.importCbz(cbzPath)).book;
      final pages = (await readPagesCache(book.filePath)).pages;

      expect(pages.map((pg) => (pg.imageFileName, pg.spread)), [
        ('1.png', null),
        ('2.png', MangaPageSpread.center),
        ('10.png', null),
      ]);
    });

    test('double pages find their page when a .mokuro orders them', () async {
      Map<String, Object> page(String name) => {
        'img_path': name,
        'img_width': 8,
        'img_height': 8,
        'blocks': const [],
      };
      final cbzPath = await createCbz('mokuro_order', {
        'a.png': png(8, 8),
        'b.png': png(8, 8),
        'vol.mokuro': utf8.encode(
          jsonEncode({
            'pages': [page('b.png'), page('a.png')],
          }),
        ),
        'ComicInfo.xml': comicInfo(
          '<Pages><Page Image="0" DoublePage="true"/></Pages>',
        ),
      });

      final book = (await repo.importCbz(cbzPath)).book;
      final pages = (await readPagesCache(book.filePath)).pages;

      expect(pages.map((pg) => (pg.imageFileName, pg.spread)), [
        ('b.png', null),
        ('a.png', MangaPageSpread.center),
      ]);
    });

    test('reports the OCR data of an embedded .mokuro', () async {
      // What Mekuru's own CBZ export writes for a book with OCR.
      final cbzPath = await createCbz('with_ocr', {
        'p1.png': png(8, 8),
        'with_ocr.mokuro': utf8.encode(
          jsonEncode({
            'pages': [
              {
                'img_path': 'p1.png',
                'img_width': 8,
                'img_height': 8,
                'blocks': const [],
              },
            ],
          }),
        ),
      });

      final imported = await repo.importCbz(cbzPath);

      expect(imported.hasOcr, isTrue);
      expect(
        (await readPagesCache(imported.book.filePath)).ocrSource,
        'mokuro',
      );
    });
  });

  group('a .mokuro beside the archive its pages are in', () {
    late Directory series;

    setUp(
      () => series = Directory(p.join(tempDir.path, 'Series'))..createSync(),
    );

    Future<String> writeCbz(String name, List<String> images) => createCbz(
      p.basenameWithoutExtension(name),
      {for (final image in images) image: png(8, 12)},
      directory: series,
    );

    Future<String> writeMokuro(String name, List<String> images) async {
      final path = p.join(series.path, name);
      await File(path).writeAsString(
        jsonEncode({
          'title': 'Vol 01',
          'volume': 'Vol 01',
          'pages': [
            for (final image in images)
              {
                'img_path': image,
                'img_width': 8,
                'img_height': 12,
                'blocks': [
                  {
                    'box': [0, 0, 4, 4],
                    'vertical': true,
                    'font_size': 10,
                    'lines_coords': const [],
                    'lines': ['こんにちは'],
                  },
                ],
              },
          ],
        }),
      );
      return path;
    }

    test('imports the archive with the .mokuro\'s text', () async {
      await writeCbz('Vol 01.cbz', ['001.png', '002.png']);
      final mokuro = await writeMokuro('Vol 01.mokuro', ['001.png', '002.png']);

      final imported = await repo.importMangaFromFile(mokuro);

      expect(imported.hasOcr, isTrue);
      final pages = (await readPagesCache(imported.book.filePath)).pages;
      expect(pages, hasLength(2));
      expect(pages.first.blocks.single.lines, ['こんにちは']);
    });

    test(
      'a .mokuro that does not fit the archive imports without OCR',
      () async {
        await writeCbz('Vol 01.cbz', ['001.png', '002.png']);
        final mokuro = await writeMokuro('Vol 01.mokuro', ['other.png']);

        final imported = await repo.importMangaFromFile(mokuro);

        expect(imported.hasOcr, isFalse);
        expect(
          (await readPagesCache(imported.book.filePath)).pages,
          hasLength(2),
        );
      },
    );

    test('neither a folder nor an archive: the images are missing', () async {
      final mokuro = await writeMokuro('Vol 01.mokuro', ['001.png']);
      await writeCbz('Another.cbz', ['001.png']);

      await expectLater(
        repo.importMangaFromFile(mokuro),
        throwsA(isA<MangaImagesMissingException>()),
      );
      expect(await db.select(db.books).get(), isEmpty);
    });

    test('an images folder wins over an archive', () async {
      await writeCbz('Vol 01.cbz', ['001.png', '002.png']);
      final folder = Directory(p.join(series.path, 'Vol 01'))..createSync();
      await File(p.join(folder.path, '001.png')).writeAsBytes(png(8, 12));
      final mokuro = await writeMokuro('Vol 01.mokuro', ['001.png']);

      final imported = await repo.importMangaFromFile(mokuro);

      expect(imported.hasOcr, isTrue);
      expect(
        (await readPagesCache(imported.book.filePath)).pages,
        hasLength(1),
      );
    });

    group('in a picked iOS folder, still in iCloud', () {
      test('downloads the .mokuro and the archive, then imports', () async {
        final asked = fakeICloudOnIos();
        final archive = await writeCbz('Vol 01.cbz', ['001.png']);
        final mokuro = await writeMokuro('Vol 01.mokuro', ['001.png']);
        moveToICloud(archive);
        moveToICloud(mokuro);

        final imported = await repo.importMangaFromFile(mokuro);

        expect(imported.hasOcr, isTrue);
        expect(asked, [mokuro, archive]);
      });

      test('finds pages beside the .mokuro that are still in iCloud', () async {
        final asked = fakeICloudOnIos();
        final page = p.join(series.path, '001.png');
        await File(page).writeAsBytes(png(8, 12));
        moveToICloud(page);
        final mokuro = await writeMokuro('Vol 01.mokuro', ['001.png']);

        final imported = await repo.importMangaFromFile(mokuro);

        expect(imported.hasOcr, isTrue);
        expect(asked, [mokuro, page]);
      });

      test('a file iCloud could not download fails the import', () async {
        fakeICloudOnIos(failWith: 'NSURLErrorDomain -1009');
        final archive = await writeCbz('Vol 01.cbz', ['001.png']);
        final mokuro = await writeMokuro('Vol 01.mokuro', ['001.png']);
        moveToICloud(archive);

        await expectLater(
          repo.importMangaFromFile(mokuro),
          throwsA(isA<NotDownloadedException>()),
        );
        expect(await db.select(db.books).get(), isEmpty);
      });
    });

    group('in an Android folder grant', () {
      const channel = MethodChannel('mekuru/android_saf');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

      tearDown(() => messenger.setMockMethodCallHandler(channel, null));

      /// Serves [mokuro] and the listing of `Series`; `copyFromTreePath` of
      /// the archive is [onCopy], or fails when null.
      void mockGrant(
        String mokuro,
        List<String> asked, {
        void Function(String destPath)? onCopy,
      }) {
        messenger.setMockMethodCallHandler(channel, (call) async {
          final args = call.arguments as Map<Object?, Object?>;
          asked.add('${call.method} ${args['relativePath']}');
          switch (call.method) {
            case 'listNamesInTreeDir':
              return {
                'files': ['Vol 01.cbz', 'Vol 01.mokuro'],
                'folders': <String>[],
              };
            case 'copyFromTreePath':
              final dest = args['destPath']! as String;
              if (dest.endsWith('.mokuro')) {
                File(mokuro).copySync(dest);
                return null;
              }
              if (onCopy != null) {
                onCopy(dest);
                return null;
              }
          }
          throw PlatformException(code: 'saf_read_failed');
        });
      }

      Future<({Book book, bool hasOcr})> importFromGrant() =>
          repo.importMangaFromFile(
            '/saf/Series/Vol 01.mokuro',
            safTreeUri: 'content://tree',
            safSelectedFileRelativePath: 'Series/Vol 01.mokuro',
          );

      test('copies the archive natively and imports it', () async {
        final archive = await writeCbz('Vol 01.cbz', ['001.png', '002.png']);
        final mokuro = await writeMokuro('Vol 01.mokuro', [
          '001.png',
          '002.png',
        ]);
        final asked = <String>[];
        mockGrant(
          mokuro,
          asked,
          onCopy: (dest) => File(archive).copySync(dest),
        );

        final imported = await importFromGrant();

        expect(imported.hasOcr, isTrue);
        expect(
          (await readPagesCache(imported.book.filePath)).pages.first.blocks,
          hasLength(1),
        );
        expect(asked, contains('copyFromTreePath Series/Vol 01.cbz'));
      });

      test('a failed copy is an unreadable file', () async {
        final mokuro = await writeMokuro('Vol 01.mokuro', ['001.png']);
        mockGrant(mokuro, <String>[]);

        await expectLater(
          importFromGrant(),
          throwsA(
            isA<FileSystemException>().having(
              (e) => e.osError,
              'osError',
              isNotNull,
            ),
          ),
        );
        expect(await db.select(db.books).get(), isEmpty);
      });
    });
  });

  group('BookRepository import failure cleanup', () {
    List<Directory> leftoverBookDirs() {
      final booksDir = Directory(p.join(tempDir.path, 'books'));
      if (!booksDir.existsSync()) return const [];
      return booksDir.listSync().whereType<Directory>().toList();
    }

    Future<void> expectNothingStranded() async {
      expect(
        leftoverBookDirs(),
        isEmpty,
        reason: 'a failed import must not strand its directory in app storage',
      );
      expect(await repo.getAllBooks(), isEmpty);
    }

    test('importEpub deletes the book directory when import fails', () async {
      final corruptPath = p.join(tempDir.path, 'corrupt.epub');
      await File(corruptPath).writeAsBytes(corruptZipBytes);

      await expectLater(
        repo.importEpub(corruptPath),
        throwsA(isA<FileSystemException>()),
      );

      await expectNothingStranded();
    });

    // archive decodes these to an empty Archive instead of throwing; they
    // used to import as an empty book that never opened.
    test('importEpub refuses a file that is not a zip', () async {
      final path = p.join(tempDir.path, 'not_a_zip.epub');
      await File(path).writeAsString('<html>not an EPUB</html>');

      await expectLater(repo.importEpub(path), throwsA(isA<FormatException>()));
      await expectNothingStranded();
    });

    test('importEpub refuses a truncated EPUB', () async {
      final path = await createTestEpub();
      addTearDown(() => File(path).parent.delete(recursive: true));
      final bytes = await File(path).readAsBytes();
      await File(path).writeAsBytes(bytes.sublist(0, bytes.length ~/ 2));

      await expectLater(repo.importEpub(path), throwsA(isA<FormatException>()));
      await expectNothingStranded();
    });

    test('importCbz deletes the cache directory when import fails', () async {
      // The cache directory is created before the source is opened, so a
      // missing source file exercises the cleanup path.
      await expectLater(
        repo.importCbz(p.join(tempDir.path, 'missing.cbz')),
        throwsA(anything),
      );

      await expectNothingStranded();
    });

    test(
      'importCbz leaves nothing behind for a damaged RAR',
      skip: rarSkip,
      () async {
        // Pages are written as the archive is read, so this one fails after
        // its first page is already on disk.
        final whole = storedRar5({'1.png': png(8, 8), '2.png': png(8, 8)});
        final path = p.join(tempDir.path, 'cut.cbr');
        await File(path).writeAsBytes(whole.sublist(0, whole.length - 40));

        await expectLater(repo.importCbz(path), throwsA(isA<RarException>()));
        await expectNothingStranded();
      },
    );
  });

  group('importEpub keeps the cover', () {
    /// An EPUB whose manifest names its cover [href] and whose zip holds the
    /// cover as `OEBPS/[entry]`.
    Future<Book> importWithCover({
      required String href,
      required String entry,
    }) async {
      final archive = Archive();
      void add(String name, String text) =>
          archive.addFile(ArchiveFile.bytes(name, utf8.encode(text)));
      add(
        'META-INF/container.xml',
        '<?xml version="1.0"?><container version="1.0" '
            'xmlns="urn:oasis:names:tc:opendocument:xmlns:container">'
            '<rootfiles><rootfile full-path="OEBPS/content.opf" '
            'media-type="application/oebps-package+xml"/></rootfiles>'
            '</container>',
      );
      add(
        'OEBPS/content.opf',
        '<?xml version="1.0"?><package '
            'xmlns="http://www.idpf.org/2007/opf" version="3.0">'
            '<metadata xmlns:dc="http://purl.org/dc/elements/1.1/">'
            '<dc:title>表紙</dc:title></metadata><manifest>'
            '<item id="cover" href="$href" media-type="image/jpeg" '
            'properties="cover-image"/>'
            '<item id="c1" href="c1.xhtml" '
            'media-type="application/xhtml+xml"/>'
            '</manifest><spine><itemref idref="c1"/></spine></package>',
      );
      add('OEBPS/c1.xhtml', '<html xmlns="http://www.w3.org/1999/xhtml"/>');
      archive.addFile(ArchiveFile.bytes('OEBPS/$entry', testCoverJpegBytes));
      final path = p.join(tempDir.path, 'cover.epub');
      await File(path).writeAsBytes(ZipEncoder().encode(archive));
      return repo.importEpub(path);
    }

    test('when the zip names the file with the escape written out', () async {
      final book = await importWithCover(
        href: 'cover%201.jpg',
        entry: 'cover%201.jpg',
      );
      expect(book.coverImagePath, isNotNull);
      expect(
        await File(book.coverImagePath!).readAsBytes(),
        testCoverJpegBytes,
      );
    });

    test('when the href escapes the file name', () async {
      final book = await importWithCover(
        href: 'cover%201.jpg',
        entry: 'cover 1.jpg',
      );
      expect(book.coverImagePath, isNotNull);
      expect(
        await File(book.coverImagePath!).readAsBytes(),
        testCoverJpegBytes,
      );
    });
  });

  test('importCbz imports a CBR as a manga book', skip: rarSkip, () async {
    final path = p.join(tempDir.path, 'Vol 2.cbr');
    await File(path).writeAsBytes(
      storedRar5({'Vol 2/002.png': png(10, 20), 'Vol 2/001.png': png(30, 40)}),
    );

    final imported = await repo.importCbz(path);
    final cache = await readPagesCache(imported.book.filePath);

    expect(imported.book.title, 'Vol 2');
    expect(imported.book.bookType, 'manga');
    expect(imported.book.totalPages, 2);
    expect(cache.pages.map((page) => page.imageFileName), [
      '001.png',
      '002.png',
    ]);
    expect(cache.pages.first.imgWidth, 30);
  });
}
