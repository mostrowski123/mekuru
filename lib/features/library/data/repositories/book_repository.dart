import 'package:local_manga_ocr/local_manga_ocr.dart';
import 'package:mekuru/features/manga/data/services/manga_cache_store.dart';
import 'package:mekuru/features/manga/data/services/ocr_background_worker.dart';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:mekuru/core/platform/android_saf_service.dart';
import 'package:mekuru/core/platform/capabilities.dart';
import 'package:mekuru/core/platform/icloud_files.dart';
import 'package:mekuru/core/platform/ios_storage.dart';
import 'package:mekuru/core/platform/saf_relative_path.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/core/utils/atomic_file.dart';
import 'package:mekuru/core/utils/file_fingerprint.dart';
import 'package:mekuru/features/backup/data/models/full_backup_manifest.dart';
import 'package:mekuru/features/library/data/services/epub_manga_converter.dart';
import 'package:mekuru/features/library/data/services/epub_parser.dart';
import 'package:mekuru/features/manga/data/models/mokuro_models.dart';
import 'package:mekuru/features/manga/data/services/cbz_parser.dart';
import 'package:mekuru/features/manga/data/services/manga_cbz_export.dart';
import 'package:mekuru/features/manga/data/services/manga_folder_scan.dart';
import 'package:mekuru/features/manga/data/services/mokuro_parser.dart';
import 'package:mekuru/features/manga/data/services/mokuro_word_segmenter.dart';
import 'package:mekuru/features/manga/data/services/pdf_pages.dart';
import 'package:mekuru/features/manga/data/services/pdf_text_blocks.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// compute() entry point: (epubPath, extractDir) → parsed metadata.
Future<EpubMetadata> _parseEpubForImport((String, String) args) =>
    EpubParser.parseEpub(args.$1, args.$2);

/// compute() entry point: (cacheDir, outPath, title, rtl) → written page
/// count.
Future<int> _writeCbzForExport((String, String, String, bool) args) =>
    writeCbz(args.$1, args.$2, title: args.$3, rtl: args.$4);

/// A manga import found no page images. The message names no title: it
/// reaches Sentry.
class NoPagesException implements Exception {
  /// For an archive, how many files of each kind it held instead of pages
  /// ([CbzMetadata.otherFiles]); null when the import was not an archive.
  final Map<String, int>? archiveFiles;

  const NoPagesException({this.archiveFiles});

  @override
  String toString() {
    final files = archiveFiles;
    if (files == null) return 'No pages found.';
    if (files.isEmpty) return 'No pages found: the archive lists no files.';
    final commonest = files.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        return byCount != 0 ? byCount : a.key.compareTo(b.key);
      });
    return 'No pages found. Other files: '
        '${commonest.take(6).map((e) => '${e.key}=${e.value}').join(', ')}';
  }
}

/// Repository for book CRUD operations and EPUB import.
class BookRepository {
  final AppDatabase _db;
  static const String originalMokuroOcrBackupFileName =
      'pages_cache.original_mokuro.json';
  static const _uuid = Uuid();

  BookRepository(this._db);

  /// Collision-proof directory name for an imported book: a sortable
  /// timestamp plus a random suffix, so concurrent or rapid imports (e.g.
  /// batch import) can never claim the same directory.
  @visibleForTesting
  static String uniqueImportDirName(String prefix) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final suffix = _uuid.v4().substring(0, 8);
    return '${prefix}_${timestamp}_$suffix';
  }

  /// Dir names currently being populated by an import. The orphan sweep must
  /// never touch these, regardless of any other signal — the name-timestamp
  /// age gate alone would miss an import that straddles a forward clock jump
  /// (e.g. an NTP sync), and must stay safe if [sweepOrphanImportDirs] is
  /// ever called with a smaller `minAge`.
  @visibleForTesting
  static final inFlightImportDirNames = <String>{};

  /// Matches every naming era of import dirs — `<prefix>_<ms>` with an
  /// optional `_<uuid8>` suffix (added later for batch-import collisions) —
  /// capturing the creation timestamp in group 1.
  @visibleForTesting
  static final importDirName = RegExp(
    r'^(?:book|manga)_(\d+)(?:_[0-9a-f]{8})?$',
  );

  /// True while any import is writing into `books/` (see
  /// [inFlightImportDirNames]); a full backup taken now would ship a
  /// half-written directory.
  static bool get hasImportInFlight =>
      inFlightImportDirNames.isNotEmpty || _importsPending > 0;

  static var _importsPending = 0;

  /// Runs [imports], which count as in flight until they are done: also while
  /// they wait for another, copy their file or ask the user something.
  static Future<T> asImportInFlight<T>(Future<T> Function() imports) async {
    _importsPending++;
    try {
      return await imports();
    } finally {
      _importsPending--;
    }
  }

  /// PDF imports run one at a time. Each encodes a few pages in isolates, and
  /// the UI isolate can't run while the Dart VM's isolate slots (8 on a phone)
  /// are all encoding: three books added together froze the app (MEKURU-2P).
  static Future<void> _pdfImports = Future.value();

  static const booksSegment = 'books';

  /// The single root every import dir lives under. Keep [booksSegment] and
  /// this helper the only spellings of the layout — [claimedDirNames] must
  /// always look for the same segment the writer creates.
  static Future<Directory> _booksRootDir() async {
    final appDir = await getApplicationSupportDirectory();
    return Directory(p.join(appDir.path, booksSegment));
  }

  /// Dir names under a `books` path segment that [path] claims — every
  /// occurrence, never the absolute prefix, because stored paths go stale
  /// when Android restores the app into a different data directory. Also
  /// how the full backup decides which directories ship.
  static Iterable<String> claimedDirNames(String path) sync* {
    final parts = p.split(p.normalize(path));
    for (var i = 0; i < parts.length - 1; i++) {
      if (parts[i] == booksSegment) yield parts[i + 1];
    }
  }

  // ──────────────── Queries ────────────────

  /// Get all books ordered by date added (newest first).
  Future<List<Book>> getAllBooks() => (_db.select(
    _db.books,
  )..orderBy([(t) => OrderingTerm.desc(t.dateAdded)])).get();

  /// Watch all books (reactive stream).
  Stream<List<Book>> watchAllBooks() => (_db.select(
    _db.books,
  )..orderBy([(t) => OrderingTerm.desc(t.dateAdded)])).watch();

  /// Get a single book by id.
  Future<Book?> getBookById(int id) =>
      (_db.select(_db.books)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// The book imported from the file with [fingerprint]
  /// ([Books.sourceFingerprint]), if it is still in the library: the one read
  /// last when the user added it twice. With [addedSince] only one that was added
  /// from then on.
  Future<Book?> getBookByFingerprint(
    String fingerprint, {
    DateTime? addedSince,
  }) =>
      (_db.select(_db.books)
            ..where(
              (t) =>
                  t.sourceFingerprint.equals(fingerprint) &
                  (addedSince == null
                      ? const Constant(true)
                      : t.dateAdded.isBiggerOrEqualValue(addedSince)),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.lastReadAt)])
            ..limit(1))
          .getSingleOrNull();

  /// Get the most recently read book (by [lastReadAt]).
  /// Returns `null` if no book has been opened yet.
  Future<Book?> getMostRecentlyReadBook() =>
      (_db.select(_db.books)
            ..where((t) => t.lastReadAt.isNotNull())
            ..orderBy([(t) => OrderingTerm.desc(t.lastReadAt)])
            ..limit(1))
          .getSingleOrNull();

  // ──────────────── Import ────────────────

  /// Creates a fresh import directory under app storage, runs [body] in it,
  /// and deletes the directory (recursive, best-effort) if [body] throws, so
  /// a failed import never strands a partial copy/extraction in app storage.
  Future<T> _inNewImportDir<T>(
    String prefix,
    Future<T> Function(Directory dir) body,
  ) async {
    final name = uniqueImportDirName(prefix);
    final dir = Directory(p.join((await _booksRootDir()).path, name));
    inFlightImportDirNames.add(name);
    try {
      await dir.create(recursive: true);
      // Books stay out of iCloud backups: they can be gigabytes, and the
      // app's own backup is the supported way to move a library.
      await excludeFromIosBackup([dir.parent.path]);
      return await body(dir);
    } catch (_) {
      try {
        await dir.delete(recursive: true);
      } catch (_) {
        // Best-effort only — the OS may still hold file locks (Windows).
      }
      rethrow;
    } finally {
      inFlightImportDirNames.remove(name);
    }
  }

  /// Every manga import goes through here: one without pages would become
  /// an empty, unreadable book (MEKURU-1R).
  static void _requirePages(int pageCount, {Map<String, int>? archiveFiles}) {
    if (pageCount == 0) throw NoPagesException(archiveFiles: archiveFiles);
  }

  /// Import an EPUB file into the library.
  ///
  /// 1. Copies the EPUB to app storage
  /// 2. Unzips and parses metadata
  /// 3. Extracts cover image
  /// 4. Creates a Book entry in the database, with [sourceId] when it is a
  ///    downloaded free book ([Books.sourceId])
  ///
  /// Returns the created [Book].
  Future<Book> importEpub(String sourcePath, {String? sourceId}) async {
    // Reject over-cap files before the copy below — a rejected import must
    // not strand a full-size copy in app storage (Sentry MEKURU-1D).
    await EpubParser.ensureWithinSizeCap(File(sourcePath));

    return _inNewImportDir('book', (bookDir) async {
      // Copy EPUB to app storage
      final epubFileName = p.basename(sourcePath);
      final storedEpubPath = p.join(bookDir.path, epubFileName);
      await File(sourcePath).copy(storedEpubPath);

      // Unzip to a subdirectory
      final extractDir = p.join(bookDir.path, 'content');
      await Directory(extractDir).create(recursive: true);

      // Parse EPUB metadata — extraction inflates up to the whole book, so
      // keep it off the UI isolate.
      final metadata = await compute(_parseEpubForImport, (
        storedEpubPath,
        extractDir,
      ));

      // Resolve cover image path
      String? coverImagePath;
      if (metadata.coverImageRelativePath != null) {
        final coverPath = p.join(extractDir, metadata.coverImageRelativePath!);
        if (await File(coverPath).exists()) {
          coverImagePath = coverPath;
        }
      }

      // Insert into database
      final bookId = await _db
          .into(_db.books)
          .insert(
            BooksCompanion.insert(
              title: metadata.title,
              filePath: extractDir,
              coverImagePath: coverImagePath != null
                  ? Value(coverImagePath)
                  : const Value.absent(),
              language: metadata.language != null
                  ? Value(metadata.language)
                  : const Value.absent(),
              pageProgressionDirection:
                  metadata.pageProgressionDirection != null
                  ? Value(metadata.pageProgressionDirection)
                  : const Value.absent(),
              primaryWritingMode: metadata.primaryWritingMode != null
                  ? Value(metadata.primaryWritingMode)
                  : const Value.absent(),
              hasVerticalCss: Value(metadata.hasVerticalCss),
              sourceId: Value.absentIfNull(sourceId),
              sourceFingerprint: Value(await fileFingerprint(sourcePath)),
            ),
          );

      return (await getBookById(bookId))!;
    });
  }

  /// Import a manga book from a `.mokuro` or `.html` file.
  ///
  /// [filePath] is the file's location, which the image directory is found
  /// from. A manifest in an Android folder grant is read through
  /// [safTreeUri] and [safSelectedFileRelativePath] instead.
  ///
  /// A `.mokuro` whose pages are not in a folder is paired with the archive
  /// named after its volume beside it (mokuro run on archives leaves the pages
  /// inside them), which is then imported with the manifest's OCR text.
  ///
  /// Returns the created [Book]. [hasOcr] is false when that archive did not
  /// fit the manifest.
  Future<({Book book, bool hasOcr})> importMangaFromFile(
    String filePath, {
    String? safTreeUri,
    String? safSelectedFileRelativePath,
  }) async {
    debugPrint('[MangaImport] importMangaFromFile called with: $filePath');
    if (safTreeUri != null) {
      debugPrint(
        '[MangaImport] SAF enabled tree=$safTreeUri '
        'fileRel=$safSelectedFileRelativePath',
      );
    }

    final ext = p.extension(filePath).toLowerCase();
    // A folder-first SAF import copies the selected .mokuro/.html file (and,
    // for a .mokuro with its pages in an archive, that archive) to this temp
    // folder, so the parser can read it locally while images/OCR stay in
    // place.
    Directory? tmp;
    try {
      var readPath = filePath;
      if (safTreeUri != null && safSelectedFileRelativePath != null) {
        tmp = await (await getTemporaryDirectory()).createTemp('manga_import_');
        readPath = p.join(tmp.path, 'manifest$ext');
        final failure = await AndroidSafService.copyFromTreePath(
          safTreeUri,
          safSelectedFileRelativePath,
          readPath,
        );
        if (failure != null) {
          throw Exception(
            'Could not read selected file from folder access grant:\n'
            '$safSelectedFileRelativePath\n$failure',
          );
        }
      } else {
        await downloadFromICloud([filePath]);
      }

      final (MokuroBookManifest, List<MokuroPage>) parsed;
      try {
        if (ext == '.mokuro') {
          parsed = await MokuroParser.parseMokuroFile(
            readPath,
            safTreeUri: safTreeUri,
            safSelectedFileRelativePath: safSelectedFileRelativePath,
          );
        } else if (ext == '.html') {
          parsed = await MokuroParser.parseSingleHtmlFile(
            readPath,
            safTreeUri: safTreeUri,
            safSelectedFileRelativePath: safSelectedFileRelativePath,
          );
        } else {
          throw UnsupportedError(
            'Unsupported file type: $ext\n'
            'Expected a .mokuro or .html file.',
          );
        }
      } on MangaImagesMissingException catch (missing) {
        if (ext != '.mokuro') rethrow;
        return await _importMokuroWithArchive(
          readPath,
          filePath,
          missing,
          safTreeUri: safTreeUri,
          safSelectedFileRelativePath: safSelectedFileRelativePath,
        );
      }

      return (
        book: await _importManifestWithPages(parsed.$1, parsed.$2),
        hasOcr: true,
      );
    } finally {
      try {
        await tmp?.delete(recursive: true);
      } catch (_) {
        // Best-effort temp cleanup only.
      }
    }
  }

  /// Imports the archive beside a `.mokuro` whose image folder is missing,
  /// with the manifest [mokuroPath] (the local copy) as its OCR text. Rethrows
  /// [missing] when no archive is named after the volume. An archive in a
  /// folder grant is copied next to [mokuroPath], in the caller's temp folder.
  Future<({Book book, bool hasOcr})> _importMokuroWithArchive(
    String mokuroPath,
    String filePath,
    MangaImagesMissingException missing, {
    String? safTreeUri,
    String? safSelectedFileRelativePath,
  }) async {
    final volumes = {p.basenameWithoutExtension(filePath), missing.folderName};
    final treeDir = safTreeUri == null || safSelectedFileRelativePath == null
        ? null
        : normalizeSafRelativeDir(p.posix.dirname(safSelectedFileRelativePath));
    final dir = p.dirname(filePath);
    final names = treeDir == null
        ? (await listLocalFolder(dir)).files
        : (await AndroidSafService.listNamesInTreeDir(
            safTreeUri!,
            relativePath: treeDir,
          )).files;
    final archive = volumeArchiveName(names, volumes) ?? (throw missing);
    if (treeDir == null) {
      final archivePath = p.join(dir, archive);
      await downloadFromICloud([archivePath]);
      return importCbz(archivePath, mokuroPath: mokuroPath);
    }

    final archivePath = p.join(p.dirname(mokuroPath), archive);
    final failure = await AndroidSafService.copyFromTreePath(
      safTreeUri!,
      joinSafRelative([treeDir, archive]),
      archivePath,
    );
    if (failure != null) {
      throw FileSystemException(
        'Could not copy the archive from the folder access grant: $failure',
        archive,
        const OSError('unreadable'),
      );
    }
    return importCbz(archivePath, mokuroPath: mokuroPath);
  }

  /// Import a manga archive (CBZ/ZIP or CBR/RAR, told apart by
  /// [CbzParser.extract]) into the library.
  ///
  /// Extracts images from the archive, reads dimensions for each page,
  /// and creates a manga book. When the archive embeds a `.mokuro` OCR
  /// manifest (e.g. one of our own exports, or images zipped together with
  /// mokuro output), its text blocks are imported so tap-to-lookup works
  /// immediately; otherwise pages get empty blocks and OCR can be run later.
  ///
  /// A ComicInfo.xml in the archive gives the book its title, its reading
  /// direction and its double pages. [title], when given, wins: server
  /// downloads keep the server's title, which re-linking matches.
  ///
  /// [mokuroPath] is a `.mokuro` written beside the archive (mokuro leaves the
  /// pages inside it): it is read instead of any manifest inside the archive.
  ///
  /// Returns the created [Book]. [hasOcr] is true when the manifest's OCR
  /// data was imported with it.
  Future<({Book book, bool hasOcr})> importCbz(
    String sourcePath, {
    String? title,
    String? mokuroPath,
    void Function(double progress)? onProgress,
  }) async {
    return _inNewImportDir('manga', (cacheDir) async {
      // Extract the archive, which also reports each page's dimensions from
      // the bytes it already holds — no second pass over the extracted files.
      final cbzMeta = await CbzParser.extract(
        sourcePath,
        cacheDir.path,
        onProgress: onProgress,
      );

      // An embedded .mokuro manifest carries OCR data: pair its pages with
      // the extracted images so tap-to-lookup works without re-running OCR.
      // Any mismatch or parse failure falls back to the plain no-OCR import.
      final fileNames = cbzMeta.imageFileNames;
      final manifestPath = mokuroPath ?? cbzMeta.mokuroJsonPath;
      final ocrPages = manifestPath != null
          ? await pagesFromMokuro(cbzMeta, manifestPath)
          : null;

      final pages =
          ocrPages ??
          <MokuroPage>[
            for (var i = 0; i < fileNames.length; i++)
              MokuroPage(
                pageIndex: i,
                imageFileName: fileNames[i],
                imgWidth: cbzMeta.dimensionsOf(fileNames[i])?.width ?? 0,
                imgHeight: cbzMeta.dimensionsOf(fileNames[i])?.height ?? 0,
                blocks: const [],
              ),
          ];
      _requirePages(pages.length, archiveFiles: cbzMeta.otherFiles);

      // ComicInfo numbers pages in file order; a .mokuro may order them
      // otherwise, so the double pages are found by name.
      final comicInfo = cbzMeta.comicInfo;
      final doublePages = {
        for (final image in comicInfo?.doublePages ?? const <int>{})
          if (image < fileNames.length) fileNames[image],
      };

      final book = await _saveMangaBook(
        cacheDir,
        MokuroBook(
          title: title ?? comicInfo?.title ?? cbzMeta.title,
          imageDirPath: cbzMeta.imageDirPath,
          ocrSource: ocrPages != null ? 'mokuro' : null,
          ocrCompleted:
              ocrPages != null &&
              ocrPages.every((page) => page.ocr?['completed'] != false),
          pages: [
            for (final page in pages)
              doublePages.contains(page.imageFileName)
                  ? page.copyWith(spread: MangaPageSpread.center)
                  : page,
          ],
        ),
        coverImagePath: cbzMeta.coverImagePath,
        pageProgressionDirection: comicInfo?.direction,
        sourceFingerprint: await fileFingerprint(sourcePath),
      );
      return (book: book, hasOcr: ocrPages != null);
    });
  }

  /// Imports a PDF as a manga-type book, with the PDF's own text laid out as
  /// tappable blocks, so text PDFs need no OCR. Pages without text (scanned)
  /// stay open to OCR. The reader draws pages from a copy of the PDF, which
  /// is as sharp as the screen at any zoom; scanned pages, slow to draw, are
  /// saved as one JPEG each ([PdfPages.plan]). [title] defaults to the file
  /// name, like CBZ (servers name downloads after their title, which their
  /// re-linking matches). The caller keeps [sourcePath]. [sourceId] marks a
  /// downloaded free book ([Books.sourceId]).
  /// [scanned] is true when most pages had no text: the user is told why its
  /// words can't be tapped.
  Future<({Book book, bool scanned})> importPdf(
    String sourcePath, {
    String? title,
    String? sourceId,
    void Function(double progress)? onProgress,
  }) {
    final imported = asImportInFlight(
      () => _pdfImports.then(
        (_) => _importPdf(
          sourcePath,
          title: title,
          sourceId: sourceId,
          onProgress: onProgress,
        ),
      ),
    );
    _pdfImports = imported.then((_) {}, onError: (_) {});
    return imported;
  }

  Future<({Book book, bool scanned})> _importPdf(
    String sourcePath, {
    String? title,
    String? sourceId,
    void Function(double progress)? onProgress,
  }) async {
    final name = title ?? p.basenameWithoutExtension(sourcePath);
    return _inNewImportDir('manga', (dir) async {
      final imagesDir = await Directory(p.join(dir.path, 'images')).create();
      final pdf = await PdfPages.open(sourcePath);
      try {
        final plan = await pdf.plan();
        if (plan.contains(null)) {
          await copyFileAtomic(
            File(sourcePath),
            File(p.join(dir.path, mangaPdfFileName)),
          );
        }
        final pages = <MokuroPage>[];
        var verticalPages = 0;
        for (final (i, picturePixels) in plan.indexed) {
          final fileName = CbzParser.pageFileName(i + 1, 'page.jpg');
          final size = pdf.sizeOf(i, picturePixels);
          final drawn = picturePixels == null;
          // The first page is the cover, which is a file.
          if (!drawn || i == 0) {
            await pdf.savePicture(i, size, p.join(imagesDir.path, fileName));
          }
          final blocks = pdfPageBlocks(await pdf.glyphs(i, size));
          if (blocks.isNotEmpty && blocks.first.vertical) verticalPages++;
          pages.add(
            MokuroPage(
              pageIndex: i,
              imageFileName: fileName,
              imgWidth: size.width,
              imgHeight: size.height,
              blocks: blocks,
              drawn: drawn,
            ),
          );
          onProgress?.call((i + 1) / plan.length);
        }
        await pdf.picturesWritten();
        _requirePages(pages.length);
        final pagesWithText = [
          for (final page in pages) page.blocks.isNotEmpty,
        ];
        final textPages = pagesWithText.where((text) => text).length;
        final book = await _saveMangaBook(
          dir,
          MokuroBook(
            title: name,
            imageDirPath: imagesDir.path,
            ocrSource: 'pdf',
            ocrCompleted: textPages == pages.length,
            pages: pages,
            fromPdf: true,
            contents: await pdf.contents(),
          ),
          coverImagePath: p.join(imagesDir.path, pages.first.imageFileName),
          // Vertical books turn right to left. A scanned PDF has no text to
          // tell, so it follows the reader's manga setting.
          pageProgressionDirection: textPages == 0
              ? null
              : verticalPages * 2 >= textPages
              ? 'rtl'
              : 'ltr',
          sourceId: sourceId,
          sourceFingerprint: await fileFingerprint(sourcePath),
        );
        return (book: book, scanned: pdfLooksScanned(pagesWithText));
      } finally {
        await pdf.close();
      }
    });
  }

  /// Writes a manga-type book's `pages_cache.json` into [dir] and inserts
  /// its Books row. Pages with text are word-segmented first; Mokuro text
  /// also gets the backup that Delete OCR restores after an OCR run replaced
  /// it. (A PDF's own text is backed up only when OCR first runs, by
  /// [backupOriginalMokuroOcrIfNeeded]: most text PDFs never see OCR, and
  /// the copy would double their cache.)
  Future<Book> _saveMangaBook(
    Directory dir,
    MokuroBook mokuroBook, {
    String? coverImagePath,
    String? pageProgressionDirection,
    String? sourceId,
    String? sourceFingerprint,
  }) async {
    var book = mokuroBook;
    String? cacheJson;
    if (book.pages.any((page) => page.blocks.isNotEmpty)) {
      // Segment words with MeCab off the UI isolate, exactly as the
      // mokuro folder import does. Without MeCab it returns no cache, and
      // the pages are segmented when the book opens.
      final segmented = await MokuroWordSegmenter.segmentBookInBackground(book);
      book = segmented.book;
      cacheJson = segmented.cacheJson;
    }
    cacheJson ??= jsonEncode(book.toJson());

    final cacheBytes = utf8.encode(cacheJson);
    await writeBytesAtomic(
      File(p.join(dir.path, mangaPagesCacheFileName)),
      cacheBytes,
    );
    if (book.ocrSource == 'mokuro') {
      await writeBytesAtomic(
        File(p.join(dir.path, originalMokuroOcrBackupFileName)),
        cacheBytes,
      );
    }
    debugPrint('[MangaImport] Cached ${book.pages.length} pages');

    final bookId = await _db
        .into(_db.books)
        .insert(
          BooksCompanion.insert(
            title: book.title,
            filePath: dir.path,
            bookType: const Value('manga'),
            coverImagePath: Value.absentIfNull(coverImagePath),
            totalPages: Value(book.pages.length),
            pageProgressionDirection: Value.absentIfNull(
              pageProgressionDirection,
            ),
            sourceId: Value.absentIfNull(sourceId),
            sourceFingerprint: Value.absentIfNull(sourceFingerprint),
          ),
        );
    return (await getBookById(bookId))!;
  }

  /// Build OCR-backed pages from the `.mokuro` manifest at [mokuroPath] (one
  /// from inside the archive, or one beside it), pairing
  /// each page's `img_path` basename with an extracted image. Returns null —
  /// falling back to the no-OCR import — when the manifest is unreadable,
  /// empty, or references an image the archive did not contain (a stale or
  /// mismatched manifest must never silently drop pages).
  @visibleForTesting
  static Future<List<MokuroPage>?> pagesFromMokuro(
    CbzMetadata cbzMeta,
    String mokuroPath,
  ) async {
    try {
      final json =
          jsonDecode(await File(mokuroPath).readAsString())
              as Map<String, dynamic>;
      final pagesJson = json['pages'];
      if (pagesJson is! List || pagesJson.isEmpty) return null;

      final extracted = cbzMeta.imageFileNames.toSet();
      // img_path is relative to the volume folder, which the archive may
      // wrap in a folder of its own: match the end of each page's archive
      // path, so ch1/001.jpg and ch2/001.jpg find their own images. Older
      // manifests that don't match the archive's layout pair by file name.
      String? extractedNameFor(String imgPath) {
        final wanted = p.posix.normalize(imgPath.replaceAll('\\', '/'));
        for (final MapEntry(key: name, value: path)
            in cbzMeta.archivePaths.entries) {
          final archived = path.replaceAll('\\', '/');
          if (archived == wanted || archived.endsWith('/$wanted')) return name;
        }
        final fileName = p.posix.basename(wanted);
        return extracted.contains(fileName) ? fileName : null;
      }

      final pages = <MokuroPage>[];
      for (final pageJson in pagesJson) {
        if (pageJson is! Map<String, dynamic>) continue;
        final imgPath = pageJson['img_path'];
        if (imgPath is! String) continue;
        final imageFileName = extractedNameFor(imgPath);
        if (imageFileName == null) return null;
        final imgWidth = pageJson['img_width'];
        final imgHeight = pageJson['img_height'];
        final dimensions = cbzMeta.dimensionsOf(imageFileName);
        final rawBlocks = pageJson['blocks'];
        pages.add(
          MokuroPage(
            pageIndex: pages.length,
            imageFileName: imageFileName,
            ocr: MokuroPage.importedOcrState(pageJson),
            imgWidth: imgWidth is num && imgWidth > 0
                ? imgWidth.toInt()
                : dimensions?.width ?? 0,
            imgHeight: imgHeight is num && imgHeight > 0
                ? imgHeight.toInt()
                : dimensions?.height ?? 0,
            blocks: rawBlocks is List
                ? rawBlocks
                      .whereType<Map<String, dynamic>>()
                      .map(MokuroTextBlock.fromOcrJson)
                      .toList()
                : const <MokuroTextBlock>[],
          ),
        );
      }
      return pages.isEmpty ? null : pages;
    } catch (e) {
      debugPrint(
        '[CbzImport] Embedded .mokuro unusable, importing without OCR: $e',
      );
      return null;
    }
  }

  /// Convert an imported image-only (fixed-layout) EPUB into a manga book,
  /// in place on the same Books row.
  Future<Book> convertEpubToManga(Book book) async {
    if (book.bookType != 'epub') {
      throw ArgumentError('Only EPUB books can be converted, got $book');
    }
    final contentDir = book.filePath;
    if (!await Directory(contentDir).exists()) {
      throw FileSystemException(
        'EPUB content is missing — re-import the book',
        contentDir,
      );
    }
    final bookDir = p.dirname(contentDir);

    // Spine scanning and the image moves touch every page file — keep them
    // off the UI isolate. Throws EpubNotMangaException for non-manga EPUBs.
    final pages = await compute(applyEpubMangaConversion, (
      contentDir,
      bookDir,
    ));

    final imageDirPath = p.join(bookDir, 'images');
    final mokuroBook = MokuroBook(
      title: book.title,
      imageDirPath: imageDirPath,
      ocrCompleted: false,
      pages: pages,
    );
    await writeStringAtomic(
      File(p.join(bookDir, mangaPagesCacheFileName)),
      jsonEncode(mokuroBook.toJson()),
    );

    // Only after the manga payload is fully on disk does the row flip; the
    // stale epub reading position is meaningless for a page-based book.
    await (_db.update(_db.books)..where((t) => t.id.equals(book.id))).write(
      BooksCompanion(
        bookType: const Value('manga'),
        filePath: Value(bookDir),
        coverImagePath: Value(p.join(imageDirPath, pages.first.imageFileName)),
        totalPages: Value(pages.length),
        lastReadCfi: const Value(null),
        readProgress: const Value(0.0),
      ),
    );

    // Best-effort cleanup of the now-unused EPUB payload; a failure here
    // leaves dead bytes that deleteBook removes later, never a broken book.
    try {
      await Directory(contentDir).delete(recursive: true);
    } catch (_) {}
    try {
      await for (final entry in Directory(bookDir).list()) {
        if (entry is File && p.extension(entry.path).toLowerCase() == '.epub') {
          await entry.delete();
        }
      }
    } catch (_) {}

    return (await getBookById(book.id))!;
  }

  /// Build a CBZ of [book]'s pages in a temp file named [fileName], its
  /// ComicInfo.xml reading right to left when [rtl].
  ///
  /// Returns the temp file path and the number of pages written. The caller
  /// owns sharing and deleting the file. Throws [EmptyMangaExportException]
  /// or [SafMangaExportUnsupportedException] for books that cannot export.
  Future<(String, int)> exportMangaCbz(
    Book book, {
    required String fileName,
    required bool rtl,
  }) async {
    if (book.bookType != 'manga') {
      throw ArgumentError('Only manga books can be exported, got $book');
    }
    final outPath = p.join((await getTemporaryDirectory()).path, fileName);
    // The zip streams every page file — keep it off the UI isolate.
    Future<int> write() =>
        compute(_writeCbzForExport, (book.filePath, outPath, book.title, rtl));
    // The reader draws the pages of a kept PDF, so they may have no file.
    final keepsPdf = File(p.join(book.filePath, mangaPdfFileName)).existsSync();
    if (!keepsPdf) return (outPath, await write());
    final manga = await MangaCacheStore.read(
      p.join(book.filePath, mangaPagesCacheFileName),
    );
    final pageCount = await PdfPages.withPictures(manga, manga.pages, write);
    return (outPath, pageCount);
  }

  /// Copies the manifest's page images into `<cacheDir>/pages/`, the layout a
  /// full restore gives a linked manga it adopts, and returns that directory.
  /// Pages still in iCloud are downloaded first. Names that would land
  /// outside it (a hostile `img_path`) are skipped, and so are pages the
  /// folder lacks (e.g. one a sync client never finished downloading): the
  /// reader shows them as missing, as it does for a manga linked in place on
  /// Android.
  @visibleForTesting
  static Future<String> copyPagesInto(
    Directory cacheDir,
    MokuroBookManifest manifest,
  ) async {
    final pagesDir = Directory(
      p.join(cacheDir.path, FullBackupManifest.linkedPagesDirName),
    );
    await pagesDir.create();
    final pages = [
      for (final name in manifest.imageFileNames)
        if (p.join(pagesDir.path, name) case final dest
            when p.isWithin(pagesDir.path, dest))
          (source: p.join(manifest.imageDirPath, name), dest: dest),
    ];
    await downloadFromICloud(pages.map((page) => page.source));
    for (final page in pages) {
      final source = File(page.source);
      final dest = File(page.dest);
      if (!await source.exists()) continue;
      await dest.parent.create(recursive: true);
      await source.copy(dest.path);
    }
    return pagesDir.path;
  }

  /// Shared mokuro import: pages copied in on iOS, cover found, then saved.
  Future<Book> _importManifestWithPages(
    MokuroBookManifest manifest,
    List<MokuroPage> rawPages,
  ) async {
    _requirePages(rawPages.length);
    return _inNewImportDir('manga', (cacheDir) async {
      // iOS grants a picked folder for this session only (a security-scoped
      // URL), so a manga linked in place would be unreadable after a
      // relaunch. Copy its pages in instead.
      final imageDirPath =
          defaultTargetPlatform == TargetPlatform.iOS &&
              manifest.safTreeUri == null
          ? await copyPagesInto(cacheDir, manifest)
          : manifest.imageDirPath;

      // Cover = the first existing name in CbzParser.coverCandidates order;
      // the full restore applies the same rule to pages it adopts.
      String? coverImagePath;
      if (manifest.imageFileNames.isNotEmpty) {
        for (final fileName in CbzParser.coverCandidates(
          manifest.imageFileNames,
        )) {
          if (manifest.safTreeUri != null &&
              manifest.safImageDirRelativePath != null) {
            final relPath = p.posix.join(
              manifest.safImageDirRelativePath!,
              fileName,
            );
            final exists = await AndroidSafService.existsInTreePath(
              manifest.safTreeUri!,
              relPath,
            );
            if (!exists) continue;

            final uri = await AndroidSafService.getDocumentUriInTree(
              manifest.safTreeUri!,
              relPath,
            );
            if (uri != null) {
              coverImagePath = uri;
              break;
            }
          } else {
            final candidatePath = p.join(imageDirPath, fileName);
            if (await File(candidatePath).exists()) {
              coverImagePath = candidatePath;
              break;
            }
          }
        }
      }

      return _saveMangaBook(
        cacheDir,
        MokuroBook(
          title: manifest.title,
          imageDirPath: imageDirPath,
          safTreeUri: manifest.safTreeUri,
          safImageDirRelativePath: manifest.safImageDirRelativePath,
          ocrSource: 'mokuro',
          ocrCompleted: rawPages.every(
            (page) => page.ocr?['completed'] != false,
          ),
          pages: rawPages,
        ),
        coverImagePath: coverImagePath,
      );
    });
  }

  // ──────────────── Update ────────────────

  /// Process-wide hook fired after every progress write, wired by the sync
  /// feature to push linked books' progress to their server. Static because
  /// more than one BookRepository instance exists (library + reader).
  static void Function(int bookId)? onProgressWritten;

  /// Update reading progress (CFI / scroll position and percentage).
  ///
  /// [href]/[hrefProgression] are the EPUB reader's current spine item and
  /// position within it (0..1) — the locator server progress APIs speak.
  Future<void> updateProgress(
    int bookId,
    String cfi, {
    double? progress,
    String? href,
    double? hrefProgression,
  }) async {
    await (_db.update(_db.books)..where((t) => t.id.equals(bookId))).write(
      BooksCompanion(
        lastReadCfi: Value(cfi),
        readProgress: progress != null ? Value(progress) : const Value.absent(),
        lastReadHref: href != null ? Value(href) : const Value.absent(),
        lastReadProgression: hrefProgression != null
            ? Value(hrefProgression)
            : const Value.absent(),
        lastReadAt: Value(DateTime.now()),
      ),
    );
    onProgressWritten?.call(bookId);
  }

  /// Update total pages count.
  Future<void> updateTotalPages(int bookId, int totalPages) =>
      (_db.update(_db.books)..where((t) => t.id.equals(bookId))).write(
        BooksCompanion(totalPages: Value(totalPages)),
      );

  /// Update the book title (rename).
  Future<void> updateTitle(int bookId, String title) =>
      (_db.update(_db.books)..where((t) => t.id.equals(bookId))).write(
        BooksCompanion(title: Value(title)),
      );

  /// Backfill language metadata for a legacy book (imported before v8).
  Future<void> backfillLanguage(
    int bookId, {
    required String? language,
    required String? pageProgressionDirection,
    required String? primaryWritingMode,
    required bool? hasVerticalCss,
  }) => (_db.update(_db.books)..where((t) => t.id.equals(bookId))).write(
    BooksCompanion(
      language: Value(language),
      pageProgressionDirection: Value(pageProgressionDirection),
      primaryWritingMode: Value(primaryWritingMode),
      hasVerticalCss: Value(hasVerticalCss),
    ),
  );

  /// Saves a book's own page direction (`null` returns it to the default).
  Future<void> updateReadingDirectionOverride(int bookId, String? direction) =>
      (_db.update(_db.books)..where((t) => t.id.equals(bookId))).write(
        BooksCompanion(overrideReadingDirection: Value(direction)),
      );

  /// Saves a manga's "Shift pairs by one page" choice (Spread view).
  Future<void> updateMangaSpreadShift(int bookId, bool shift) =>
      (_db.update(_db.books)..where((t) => t.id.equals(bookId))).write(
        BooksCompanion(mangaSpreadShift: Value(shift)),
      );

  /// Saves the view mode picked for a manga, as its storage value.
  Future<void> updateMangaViewMode(int bookId, String mode) =>
      (_db.update(_db.books)..where((t) => t.id.equals(bookId))).write(
        BooksCompanion(mangaViewMode: Value(mode)),
      );

  Future<void> setFavorite(int bookId, bool favorite) =>
      (_db.update(_db.books)..where((t) => t.id.equals(bookId))).write(
        BooksCompanion(isFavorite: Value(favorite)),
      );

  /// Save per-book display overrides (verticalText and readingDirection).
  ///
  /// Pass `null` to clear an override and revert to the book's default.
  Future<void> updateDisplayOverrides(
    int bookId, {
    required bool? verticalText,
    required String? readingDirection,
  }) => (_db.update(_db.books)..where((t) => t.id.equals(bookId))).write(
    BooksCompanion(
      overrideVerticalText: Value(verticalText),
      overrideReadingDirection: Value(readingDirection),
    ),
  );

  /// Update the cover image path (custom cover).
  Future<void> updateCoverImagePath(int bookId, String? path) =>
      (_db.update(_db.books)..where((t) => t.id.equals(bookId))).write(
        BooksCompanion(coverImagePath: Value(path)),
      );

  // ──────────────── Manga OCR ────────────────

  /// Re-run MeCab word segmentation on an existing manga book.
  ///
  /// Reads the cached page data, runs
  /// [MokuroWordSegmenter.segmentBookInBackground] to re-segment (it
  /// replaces each block's words wholesale), and writes back the updated
  /// cache.
  Future<void> reprocessMangaOcr(Book book) async {
    if (book.bookType != 'manga') return;

    final cacheFile = File(p.join(book.filePath, mangaPagesCacheFileName));
    final content = await MangaCacheStore.readEncoded(cacheFile.path);
    final mokuroBook = await decodeMangaCache(content);

    // Re-run segmentation; the worker isolate also encodes the updated
    // cache JSON. Existing contentBounds (if any) are preserved by
    // MokuroPage.copyWith through the segmentation pipeline, and if MeCab
    // is unavailable the book comes back untouched (keeping the current
    // words is strictly better than wiping them).
    final (book: updated, cacheJson: updatedJson) =
        await MokuroWordSegmenter.segmentBookInBackground(mokuroBook);
    if (updatedJson == null) {
      debugPrint(
        '[MangaOCR] MeCab unavailable — cache left untouched '
        'for "${book.title}"',
      );
      return;
    }

    await MangaCacheStore.merge(cacheFile, before: content, after: updatedJson);

    debugPrint(
      '[MangaOCR] Reprocessed ${updated.pages.length} pages '
      'for "${book.title}"',
    );
  }

  /// Whether text from [ocrSource] came with the book (Mokuro's OCR, a
  /// PDF's own text layer) rather than from an OCR run in the app. Only
  /// that text is backed up, for Delete OCR to restore.
  static bool isOriginalText(String? ocrSource) =>
      ocrSource == 'mokuro' || ocrSource == 'pdf';

  /// Backs up the text [book] came with (see [isOriginalText]) before an
  /// OCR run changes it, unless a backup exists already.
  Future<void> backupOriginalMokuroOcrIfNeeded(Book book) async {
    if (book.bookType != 'manga') return;

    // First: a missing cache says so even when a backup exists.
    final cachePath = p.join(book.filePath, mangaPagesCacheFileName);
    await MangaCacheStore.requirePresent(cachePath);

    final backupFile = File(
      p.join(book.filePath, originalMokuroOcrBackupFileName),
    );
    if (await backupFile.exists()) {
      return;
    }

    final content = await MangaCacheStore.readEncoded(cachePath);
    final mokuroBook = await decodeMangaCache(content);
    if (!isOriginalText(mokuroBook.ocrSource)) {
      return;
    }

    await writeStringAtomic(backupFile, content);
    debugPrint('[MangaOCR] Backed up the original text of book ${book.id}');
  }

  Future<bool> restoreOriginalMokuroOcr(Book book) async {
    if (book.bookType != 'manga') return false;

    final cacheFile = File(p.join(book.filePath, mangaPagesCacheFileName));
    // The backup replaces it, whatever it holds.
    await MangaCacheStore.requirePresent(cacheFile.path);

    final backupFile = File(
      p.join(book.filePath, originalMokuroOcrBackupFileName),
    );
    if (!await backupFile.exists()) {
      return false;
    }

    final content = await backupFile.readAsString();
    await decodeMangaCache(content); // Validate the backup first.

    await MangaCacheStore.reset(cacheFile, book.id, content);
    debugPrint('[MangaOCR] Restored original Mokuro OCR for "${book.title}"');
    return true;
  }

  /// Remove OCR data from all pages in a manga cache file.
  ///
  /// Keeps page metadata (image dimensions, content bounds) and clears only
  /// OCR text blocks/word overlays so OCR can be run again from scratch.
  Future<void> clearMangaOcr(Book book) async {
    if (book.bookType != 'manga') return;

    final cacheFile = File(p.join(book.filePath, mangaPagesCacheFileName));
    final mokuroBook = await MangaCacheStore.read(cacheFile.path);

    final clearedPages = mokuroBook.pages
        .map(
          (page) =>
              page.copyWith(blocks: const [], ocr: const {'completed': false}),
        )
        .toList();

    final updated = mokuroBook.copyWith(
      ocrSource: null,
      ocrCompleted: false,
      pages: clearedPages,
    );

    await MangaCacheStore.reset(
      cacheFile,
      book.id,
      jsonEncode(updated.toJson()),
    );
    debugPrint('[MangaOCR] Cleared OCR for "${book.title}"');
  }

  /// Compute and cache auto-crop bounds on demand for a manga book.
  ///
  /// Returns `true` if bounds were computed and cache was updated.
  /// Returns `false` if bounds already existed (no work performed).
  Future<bool> ensureMangaAutoCropComputed(
    Book book, {
    bool force = false,
    int whiteThreshold = 240,
  }) async {
    if (book.bookType != 'manga') return false;

    final cacheFile = File(p.join(book.filePath, mangaPagesCacheFileName));
    final content = await MangaCacheStore.readEncoded(cacheFile.path);
    final mokuroBook = await decodeMangaCache(content);

    if (!force &&
        mokuroBook.autoCropVersion >= MokuroBook.currentAutoCropVersion) {
      return false;
    }

    final withBounds =
        mokuroBook.safTreeUri != null &&
            mokuroBook.safImageDirRelativePath != null
        ? await MokuroParser.computeAllContentBoundsSaf(
            mokuroBook.pages,
            mokuroBook.safTreeUri!,
            mokuroBook.safImageDirRelativePath!,
            whiteThreshold: whiteThreshold,
          )
        : await MokuroParser.computeAllContentBounds(
            mokuroBook,
            whiteThreshold: whiteThreshold,
          );

    final updated = mokuroBook.copyWith(
      autoCropVersion: MokuroBook.currentAutoCropVersion,
      pages: withBounds,
    );

    await MangaCacheStore.merge(
      cacheFile,
      before: content,
      after: jsonEncode(updated.toJson()),
    );
    debugPrint(
      '[MangaAutoCrop] Computed bounds for ${withBounds.length} pages '
      'for "${book.title}"',
    );
    return true;
  }

  // ──────────────── Delete ────────────────

  /// Delete a book and its cached/extracted files.
  ///
  /// For EPUB: deletes the entire book directory (copied files).
  /// For manga: deletes only the cache directory. Original images are
  /// kept since they belong to the user.
  Future<void> deleteBook(int bookId) async {
    // iOS scans run in the app; without the stop request a scan of this
    // book keeps going and writes into the folder deleted below.
    if (LocalMangaOcr.available || longWork == LongWork.inApp) {
      await clearOcrTaskState(bookId);
    }
    final book = await getBookById(bookId);

    // The book with its bookmarks, highlights and places in collections: all of
    // it, or none.
    await _db.transaction(() async {
      await (_db.delete(
        _db.bookCollections,
      )..where((t) => t.bookId.equals(bookId))).go();
      await (_db.delete(
        _db.bookmarks,
      )..where((t) => t.bookId.equals(bookId))).go();
      await (_db.delete(
        _db.highlights,
      )..where((t) => t.bookId.equals(bookId))).go();
      await (_db.delete(_db.books)..where((t) => t.id.equals(bookId))).go();
    });

    // Only now: a book that can't be deleted keeps its files.
    if (book != null) {
      // Manga rows store the import dir itself; EPUB rows store its
      // `content/` subdir. The name guard makes it impossible for a
      // malformed row to resolve to the books root — and deletes the
      // wrapper even when `content/` is already gone (stale installs
      // used to strand it with the full copied .epub inside).
      final dir = Directory(
        book.bookType == 'manga' ? book.filePath : p.dirname(book.filePath),
      );
      try {
        if (importDirName.hasMatch(p.basename(dir.path)) &&
            await dir.exists()) {
          await dir.delete(recursive: true);
        }
      } on FileSystemException catch (e) {
        // No book has them any more: a later launch sweeps them.
        logFailure('library.book_files_not_deleted', e);
      }
    }
  }

  // ──────────────── Orphan sweep ────────────────

  static const trashDirName = '.trash';
  static const _trashRetention = Duration(days: 14);

  /// Quarantines import directories under `books/` that no book row
  /// references — leftovers of failed or process-killed imports — and
  /// hard-deletes previously quarantined entries after [_trashRetention].
  ///
  /// Deliberately paranoid: it aborts outright whenever the database cannot
  /// be trusted to enumerate every live book (empty table, or any row whose
  /// path yields no `books/<dir>` segment), skips anything younger than
  /// [minAge] (age comes from the timestamp embedded in every import dir
  /// name), and skips dirs registered in [inFlightImportDirNames].
  /// Never throws. Returns the number of directories quarantined.
  ///
  /// First it deletes `vocabulary_export.csv` from app support, which the
  /// vocabulary CSV export left there before 2026-11-22.
  Future<int> sweepOrphanImportDirs({
    Duration minAge = const Duration(days: 7),
  }) async {
    try {
      try {
        final appDir = await getApplicationSupportDirectory();
        await File(p.join(appDir.path, 'vocabulary_export.csv')).delete();
      } on FileSystemException {
        // Already gone, never exported, or not a file: nothing to do.
      }
      final booksRoot = await _booksRootDir();
      if (!await booksRoot.exists()) return 0;

      // In this order: the folders, then the imports under way, then the
      // library. A folder seen here belongs to an import that is still
      // registered when asked next, or that ended before the library is
      // read and so is in it. Read the other way round, an import that
      // ended in between was in neither, and its folder was taken.
      final candidates = <Directory>[];
      await for (final entity in booksRoot.list(followLinks: false)) {
        if (entity is Directory &&
            importDirName.hasMatch(p.basename(entity.path))) {
          candidates.add(entity);
        }
      }
      final inFlight = {...inFlightImportDirNames};

      // An empty table alongside existing files can mean the database was
      // lost (e.g. a partial restore) while the books survived — never
      // treat that as "everything is an orphan".
      final books = await getAllBooks();
      if (books.isEmpty) return 0;

      final referenced = <String>{};
      for (final book in books) {
        final own = claimedDirNames(book.filePath).toList();
        if (own.isEmpty) {
          // Parsing that can't see a live book can't be trusted to clear
          // anything — abort, and make the permanently dead sweep visible.
          logUsage(
            'library.orphan_cleanup_aborted',
            attrs: {'reason': 'unparseable_file_path'},
          );
          return 0;
        }
        referenced.addAll(own);
        final cover = book.coverImagePath;
        // Covers are best-effort: they may legitimately live outside
        // books/ or be a content:// URI, which yields no segments.
        if (cover != null) referenced.addAll(claimedDirNames(cover));
      }

      final trashDir = Directory(p.join(booksRoot.path, trashDirName));
      final trashDeleted = await _emptyExpiredTrash(trashDir);

      final now = DateTime.now();
      var quarantined = 0;
      for (final entity in candidates) {
        final name = p.basename(entity.path);
        final match = importDirName.firstMatch(name)!;
        if (inFlight.contains(name) || inFlightImportDirNames.contains(name)) {
          continue;
        }
        if (referenced.contains(name)) continue;
        final createdMs = int.tryParse(match.group(1)!);
        if (createdMs == null) continue;
        final created = DateTime.fromMillisecondsSinceEpoch(createdMs);
        // Also skips future timestamps (negative difference).
        if (now.difference(created) < minAge) continue;
        try {
          await trashDir.create(recursive: true);
          await entity.rename(
            p.join(trashDir.path, '${now.millisecondsSinceEpoch}_$name'),
          );
          quarantined++;
        } catch (_) {
          // Best-effort per entry.
        }
      }

      // ponytail: no restore UI — recovery within the retention window is
      // manual (adb / support); add UI only if a detection bug ever fires.
      if (quarantined > 0 || trashDeleted > 0) {
        logUsage(
          'library.orphan_cleanup',
          attrs: {'quarantined': quarantined, 'trash_deleted': trashDeleted},
        );
      }
      return quarantined;
    } catch (e) {
      logFailure('library.orphan_cleanup', e);
      return 0;
    }
  }

  /// Deletes `.trash` entries older than [_trashRetention]. An entry must
  /// be `<ms>_<name>` where `<name>` satisfies [importDirName] — the same
  /// predicate every other deletion decision consults; anything else is
  /// never deleted.
  static Future<int> _emptyExpiredTrash(Directory trashDir) async {
    if (!await trashDir.exists()) return 0;
    final now = DateTime.now();
    var deleted = 0;
    await for (final entity in trashDir.list(followLinks: false)) {
      final name = p.basename(entity.path);
      final sep = name.indexOf('_');
      if (sep <= 0) continue;
      final quarantinedMs = int.tryParse(name.substring(0, sep));
      if (quarantinedMs == null) continue;
      if (!importDirName.hasMatch(name.substring(sep + 1))) continue;
      final quarantinedAt = DateTime.fromMillisecondsSinceEpoch(quarantinedMs);
      if (now.difference(quarantinedAt) < _trashRetention) continue;
      try {
        await entity.delete(recursive: true);
        deleted++;
      } catch (_) {
        // Best-effort per entry.
      }
    }
    return deleted;
  }
}
