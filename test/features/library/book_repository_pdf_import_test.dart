import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/features/library/data/repositories/book_repository.dart';
import 'package:mekuru/features/manga/data/models/mokuro_models.dart';
import 'package:mekuru/features/manga/data/services/manga_cache_store.dart';
import 'package:mekuru/features/manga/data/services/pdf_pages.dart';
import 'package:path/path.dart' as p;

import '../../shared/fake_path_provider.dart';
import '../../shared/pdf_builder.dart';
import '../../shared/test_database.dart';

const _scan = ScannedPage(2480, 3508);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late BookRepository repo;
  late Directory dir;

  setUp(() {
    db = createTestDatabase();
    repo = BookRepository(db);
    dir = Directory.systemTemp.createTempSync('pdf_import_test_');
    useFakePathProvider(dir.path);
  });
  tearDown(() async {
    await db.close();
    dir.deleteSync(recursive: true);
  });

  Future<(Book, MokuroBook)> import(List<PdfTestPage> pages) async {
    final file = File(p.join(dir.path, 'book in.pdf'))
      ..writeAsBytesSync(buildPdf(pages));
    final book = (await repo.importPdf(file.path)).book;
    return (
      book,
      await MangaCacheStore.read(
        p.join(book.filePath, mangaPagesCacheFileName),
      ),
    );
  }

  List<String> pictures(MokuroBook manga) => [
    for (final file in Directory(manga.imageDirPath).listSync())
      p.basename(file.path),
  ]..sort();

  test(
    'a PDF is kept for the pages drawn from it, its scans as pictures',
    () async {
      final (book, manga) = await import(const [
        DrawnPage(),
        DrawnPage(),
        _scan,
      ]);

      expect(manga.pages.map((page) => page.drawn), [true, true, false]);
      expect(File(manga.pdfPath).existsSync(), isTrue);
      expect(p.isWithin(book.filePath, manga.pdfPath), isTrue);
      // The cover, and the scan.
      expect(pictures(manga), [
        manga.pages[0].imageFileName,
        manga.pages[2].imageFileName,
      ]);
      expect(File(book.coverImagePath!).existsSync(), isTrue);
      expect(manga.pages[2].imgWidth, closeTo(2480, 2));
    },
  );

  test(
    'a scanned book is only pictures: no second copy of it is kept',
    () async {
      final (_, manga) = await import(const [_scan, _scan]);

      expect(manga.pages.map((page) => page.drawn), [false, false]);
      expect(File(manga.pdfPath).existsSync(), isFalse);
      expect(pictures(manga), hasLength(2));
    },
  );

  test(
    'Export as CBZ holds every page, and leaves no pictures behind',
    () async {
      final (book, manga) = await import(const [
        DrawnPage(),
        DrawnPage(),
        _scan,
      ]);
      final before = pictures(manga);

      final (path, count) = await repo.exportMangaCbz(
        book,
        fileName: 'out.cbz',
        rtl: true,
      );

      expect(count, 3);
      final zip = ZipDecoder().decodeBytes(File(path).readAsBytesSync());
      expect(
        zip.files.where((file) => file.name.endsWith('.jpg')),
        hasLength(3),
      );
      expect(pictures(manga), before);
    },
  );

  test(
    'an export does not take the pictures of a scan that starts with it',
    () async {
      final (book, manga) = await import(const [DrawnPage(), DrawnPage()]);

      await Future.wait([
        repo.exportMangaCbz(book, fileName: 'out.cbz', rtl: true),
        PdfPages.savePictures(manga, manga.pages),
      ]);

      expect(pictures(manga), hasLength(2));
      for (final page in manga.pages) {
        final file = File(p.join(manga.imageDirPath, page.imageFileName));
        final picture = img.decodeJpg(file.readAsBytesSync())!;
        // The Android OCR engine refuses a picture of any other size.
        expect(
          (picture.width, picture.height),
          (page.imgWidth, page.imgHeight),
        );
      }
    },
  );

  test('auto-crop finds the margins of a page drawn from the PDF', () async {
    final (book, _) = await import(const [DrawnPage(), DrawnPage()]);
    await repo.ensureMangaAutoCropComputed(book);

    final manga = await MangaCacheStore.read(
      p.join(book.filePath, mangaPagesCacheFileName),
    );
    for (final page in manga.pages) {
      // The bars run from a tenth to nine tenths of the width.
      final crop = page.contentBounds!;
      expect(crop.left / page.imgWidth, closeTo(0.1, 0.01));
      expect(crop.right / page.imgWidth, closeTo(0.9, 0.01));
      expect(page.drawn, isTrue);
    }
  });
}
