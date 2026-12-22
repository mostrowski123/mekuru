import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mekuru/core/database/database_provider.dart' show Book;
import 'package:mekuru/core/services/download_to_file.dart';
import 'package:mekuru/features/backup/data/services/book_match_service.dart';
import 'package:mekuru/features/library/data/repositories/book_repository.dart';
import 'package:mekuru/features/manga/data/models/mokuro_models.dart';
import 'package:mekuru/features/manga/data/services/manga_cache_store.dart';
import 'package:mekuru/features/reader/data/services/mecab_service.dart';
import 'package:path/path.dart' as p;

import '../integration_test/shared/test_infrastructure.dart';
import '../integration_test/test_helpers.dart';

/// Times the PDF import on a device, in a profile build:
///
///     flutter build apk --profile --target benchmark/pdf_import_benchmark.dart
///     flutter drive --profile --use-application-binary build/app/outputs/flutter-apk/app-play-profile.apk \
///         --driver test_driver/integration_test.dart -d <device>
///
/// The PDFs come from a folder served on the computer, which an emulator
/// reaches at 10.0.2.2 (`python -m http.server 8765 --bind 127.0.0.1` in
/// it). Its `list.txt` names one file a line, each followed by how many
/// times to import it (3 without). Every import prints a line that starts
/// `PDFBENCH `: the time, and on a file's first import hashes of the book it
/// left, so two builds can be shown to import the same book.
const _host = String.fromEnvironment(
  'PDF_BENCH_URL',
  defaultValue: 'http://10.0.2.2:8765',
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('PDF import timings', (tester) async {
    final temp = await Directory.systemTemp.createTemp('pdf_bench_');
    addTearDown(() => temp.delete(recursive: true));
    await cleanupAppBooksDir();
    addTearDown(cleanupAppBooksDir);
    final db = createTestDatabase();
    addTearDown(db.close);
    final repo = BookRepository(db);

    Future<String> fetch(String name) async {
      final path = p.join(temp.path, name);
      await downloadToFile('$_host/$name', path);
      return path;
    }

    // The app has MeCab up long before anyone imports a PDF.
    expect(await MecabService.instance.ensureInitialized(), isTrue);

    for (final line in await File(await fetch('list.txt')).readAsLines()) {
      if (line.trim().isEmpty) continue;
      final [name, ...rest] = line.trim().split(RegExp(r'\s+'));
      final runs = rest.isEmpty ? 3 : int.parse(rest.first);
      final path = await fetch(name);
      for (var run = 0; run < runs; run++) {
        final watch = Stopwatch()..start();
        final imported = await repo.importPdf(path);
        final ms = watch.elapsedMilliseconds;
        final book = imported.book;
        final result = {
          'pdf': name,
          'run': run,
          'ms': ms,
          'pages': book.totalPages,
          if (run == 0) ...await _fingerprint(book, imported.scanned),
        };
        // ignore: avoid_print
        print('PDFBENCH ${jsonEncode(result)}');
        await repo.deleteBook(book.id);
      }
      await File(path).delete();
    }
  }, timeout: Timeout.none);
}

/// What the import left behind, as hashes two builds can be compared by: the
/// page images, the pages' text and words, and the book's row.
Future<Map<String, Object?>> _fingerprint(Book book, bool scanned) async {
  final encoded = await MangaCacheStore.readEncoded(
    p.join(book.filePath, mangaPagesCacheFileName),
  );
  final manga = await decodeMangaCache(encoded);
  return {
    'images': await BookMatchService().computeSha256ForPath(manga.imageDirPath),
    // The cache names the book's folder, which is new with every import.
    'cache': sha256
        .convert(utf8.encode(encoded.replaceAll(book.filePath, '<dir>')))
        .toString(),
    'words': manga.pages
        .expand((page) => page.blocks)
        .fold<int>(0, (sum, block) => sum + block.words.length),
    'row': [
      book.title,
      book.bookType,
      book.totalPages,
      book.pageProgressionDirection,
      p.relative(book.coverImagePath ?? '', from: book.filePath),
      scanned,
    ].join('|'),
  };
}
