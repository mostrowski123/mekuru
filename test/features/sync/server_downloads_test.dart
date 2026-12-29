import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/features/library/data/repositories/book_repository.dart';
import 'package:mekuru/features/sync/data/services/server_download_work.dart';
import 'package:path/path.dart' as p;

import '../../shared/end_background_work.dart';
import 'server_downloads_app.dart';

/// Books from a server, from the tap to the library.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final answers in [true, false]) {
    testWidgets('on iOS ending the background work stops a book '
        '${answers ? 'that waits for its next try' : 'being fetched'}', (
      tester,
    ) async {
      await inApp(
        tester,
        () => onIos(() async {
          // Fails, or says nothing at all.
          answer = (request) async {
            if (!answers) return Completer<void>().future;
            request.response.statusCode = HttpStatus.internalServerError;
            await request.response.close();
          };
          await downloadBook();
          // After the second try, the next one is four seconds away.
          await until(() => asked == (answers ? 2 : 1));
          await Future<void>.delayed(const Duration(milliseconds: 500));
          final before = asked;

          final stopped = Stopwatch()..start();
          await endBackgroundWork();
          await until(() => waiting().isEmpty);

          expect(stopped.elapsed, lessThan(const Duration(seconds: 3)));
          expect(asked, before);
          expect(await message(tester), l10n.serverBrowseDownloadStopped);
        }),
      );
    });
  }

  group('a file that arrived just before Mekuru was closed', () {
    /// That there are [books] in the library once Mekuru was opened again, and
    /// [linked] of them linked. [before] is done with the file when it was there.
    void fileTest(
      String what, {
      required int books,
      int linked = 1,
      required Future<void> Function(String path) before,
    }) => testWidgets(what, (tester) async {
      await inApp(tester, () async {
        final dir = ServerDownloadWorkDir(
          p.join(
            downloads().path,
            'job_${DateTime.now().microsecondsSinceEpoch}',
          ),
        );
        Directory(dir.path).createSync(recursive: true);
        await dir.writeJob(
          key: 'b1',
          fileName: 'book.cbz',
          meta: {
            'connectionId': komga.id,
            'serverType': 'komga',
            'ids': bookIds,
            'format': 'imageArchive',
            'title': bookTitle,
          },
        );
        final path = dir.filePath('book.cbz');
        File(path).writeAsBytesSync(cbzOf('001.png'));
        await dir.writeStatus(
          const ServerDownloadWorkStatus(state: ServerDownloadWorkState.done),
        );
        await before(path);

        await notifier().resumeDownloadsIn(downloads().path);
        await until(() => waiting().isEmpty);

        expect(await db.select(db.books).get(), hasLength(books));
        expect(await linkedTitles(), List.filled(linked, bookTitle));
      });
    });

    /// The file at [path], in the library since [before] the [download] was
    /// chosen, by the library's whole seconds.
    Future<int> added(
      String path, {
      required String download,
      Duration before = Duration.zero,
    }) async {
      final (:book, hasOcr: _) = await BookRepository(
        db,
      ).importCbz(path, title: bookTitle);
      final chosenAt = ServerDownloadWorkDir(p.dirname(download)).chosenAt;
      await (db.update(db.books)..where((t) => t.id.equals(book.id))).write(
        BooksCompanion(dateAdded: Value(chosenAt.subtract(before))),
      );
      return book.id;
    }

    fileTest(
      'is not added twice when it was in the library by then',
      books: 1,
      before: (path) => added(path, download: path),
    );

    fileTest(
      'nor when it was linked too',
      books: 1,
      before: (path) async => connections.linkBook(
        await added(path, download: path),
        komga.id,
        bookIds,
      ),
    );

    fileTest(
      'is added beside the same one that the user had, and downloaded anyway',
      books: 2,
      before: (path) =>
          added(path, download: path, before: const Duration(minutes: 1)),
    );

    /// The user's own edition, which was linked while the download went on.
    Future<void> linkOwn(String download) async {
      final own = File(p.join(support.path, 'own.cbz'))
        ..writeAsBytesSync(cbzOf('002.png'));
      await connections.linkBook(
        await added(
          own.path,
          download: download,
          before: const Duration(minutes: 1),
        ),
        komga.id,
        bookIds,
      );
    }

    fileTest(
      "is added beside the user's own edition that was linked meanwhile",
      books: 2,
      linked: 2,
      before: linkOwn,
    );

    fileTest(
      'and not twice then either',
      books: 2,
      linked: 2,
      before: (path) async {
        await linkOwn(path);
        await connections.linkBook(
          await added(path, download: path),
          komga.id,
          bookIds,
        );
      },
    );
  });
}
