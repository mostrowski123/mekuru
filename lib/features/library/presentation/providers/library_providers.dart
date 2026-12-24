// ignore_for_file: unawaited_futures
import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:mekuru/features/backup/data/services/backup_serializer.dart';
import 'package:mekuru/features/backup/presentation/providers/backup_providers.dart';
import 'package:mekuru/features/library/data/repositories/book_repository.dart';
import 'package:mekuru/features/library/data/repositories/collection_repository.dart';
import 'package:mekuru/features/library/data/services/opened_book_file.dart';
import 'package:mekuru/features/manga/data/services/cbz_parser.dart'
    show NotABook;
import 'package:mekuru/features/manga/data/services/mokuro_parser.dart';
import 'package:mekuru/features/manga/presentation/widgets/scanned_pdf_notice.dart';
import 'package:mekuru/features/settings/presentation/providers/app_settings_providers.dart';
import 'package:mekuru/l10n/generated/app_localizations.dart';
import 'package:mekuru/core/platform/icloud_files.dart';
import 'package:mekuru/core/platform/opened_files.dart';
import 'package:mekuru/core/services/sentry_helpers.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/core/utils/file_fingerprint.dart';
import 'package:mekuru/core/utils/storage_full.dart';
import 'package:mekuru/main.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart' show PdfException, PdfPasswordException;
import 'package:rar_reader/rar_reader.dart'
    show RarEncryptedException, RarSolidUnsupportedException;
import 'package:sentry_flutter/sentry_flutter.dart';

// ──────────────── Sort ────────────────

/// Sort orders available in the library.
enum LibrarySortOrder { dateAdded, lastRead, alphabetical }

LibrarySortOrder _sortOrderFromString(String? value) => switch (value) {
  'lastRead' => LibrarySortOrder.lastRead,
  'alphabetical' => LibrarySortOrder.alphabetical,
  _ => LibrarySortOrder.dateAdded,
};

String librarySortLabel(AppLocalizations l10n, LibrarySortOrder order) =>
    switch (order) {
      LibrarySortOrder.dateAdded => l10n.librarySortDateImported,
      LibrarySortOrder.lastRead => l10n.librarySortRecentlyRead,
      LibrarySortOrder.alphabetical => l10n.librarySortAlphabetical,
    };

/// Manages the library sort order, persisted via app settings.
class LibrarySortNotifier extends Notifier<LibrarySortOrder> {
  bool _hasLoaded = false;

  @override
  LibrarySortOrder build() => LibrarySortOrder.dateAdded;

  Future<void> loadPersistedSort() async {
    if (_hasLoaded) return;
    _hasLoaded = true;
    final stored = await ref.read(appSettingsStorageProvider).loadSortOrder();
    if (stored != null) state = _sortOrderFromString(stored);
  }

  void setSortOrder(LibrarySortOrder order) {
    state = order;
    unawaited(ref.read(appSettingsStorageProvider).saveSortOrder(order.name));
  }
}

final librarySortProvider =
    NotifierProvider<LibrarySortNotifier, LibrarySortOrder>(
      LibrarySortNotifier.new,
    );

// ──────────────── Collections ────────────────

/// Provider for the collection repository.
final collectionRepositoryProvider = Provider<CollectionRepository>((ref) {
  return CollectionRepository(ref.watch(databaseProvider));
});

/// Reactive stream of all collections, ordered by name.
final collectionsProvider = StreamProvider<List<Collection>>((ref) {
  return ref.watch(collectionRepositoryProvider).watchCollections();
});

/// Reactive stream of all book ↔ collection memberships.
final bookCollectionsProvider = StreamProvider<List<BookCollection>>((ref) {
  return ref.watch(collectionRepositoryProvider).watchMemberships();
});

// ──────────────── Books ────────────────

/// Provider for the book repository.
final bookRepositoryProvider = Provider<BookRepository>((ref) {
  return BookRepository(ref.watch(databaseProvider));
});

/// Reactive stream of all books in the library, sorted by the current sort
/// order.
final booksProvider = StreamProvider<List<Book>>((ref) {
  final sortOrder = ref.watch(librarySortProvider);
  final stream = ref.watch(bookRepositoryProvider).watchAllBooks();
  return stream.map((books) {
    switch (sortOrder) {
      case LibrarySortOrder.dateAdded:
        books.sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
      case LibrarySortOrder.lastRead:
        books.sort((a, b) {
          // Books never opened go to the end.
          if (a.lastReadAt == null && b.lastReadAt == null) return 0;
          if (a.lastReadAt == null) return 1;
          if (b.lastReadAt == null) return -1;
          return b.lastReadAt!.compareTo(a.lastReadAt!);
        });
      case LibrarySortOrder.alphabetical:
        books.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
    }
    return books;
  });
});

/// Every book opened at least once, most recently read first, whatever the
/// library's sort: the Recent tab. Derived from [booksProvider], which the
/// Library tab keeps alive, so the rows are read once.
final recentlyReadBooksProvider = Provider.autoDispose<AsyncValue<List<Book>>>(
  (ref) => ref
      .watch(booksProvider)
      .whenData(
        (books) =>
            books.where((book) => book.lastReadAt != null).toList()
              ..sort((a, b) => b.lastReadAt!.compareTo(a.lastReadAt!)),
      ),
);

/// State for book import progress.
class BookImportState {
  final bool isImporting;
  final double? progress; // null = indeterminate, 0.0–1.0 = determinate

  /// Banner texts, built in the app's language when shown.
  final String Function(AppLocalizations l10n)? error;
  final String Function(AppLocalizations l10n)? successMessage;
  final Book? importedBook;

  /// 1-based index of the file currently importing within a batch.
  /// Only set (along with [batchTotal]) when importing more than one file.
  final int? batchCurrent;
  final int? batchTotal;

  const BookImportState({
    this.isImporting = false,
    this.progress,
    this.error,
    this.successMessage,
    this.importedBook,
    this.batchCurrent,
    this.batchTotal,
  });
}

/// Why an import failed, as a short sentence in the user's language.
String importFailureReason(AppLocalizations l10n, Object error) =>
    switch (error) {
      PdfPasswordException() ||
      RarEncryptedException() => l10n.libraryImportReasonPasswordProtected,
      RarSolidUnsupportedException() => l10n.libraryImportReasonSolidRar,
      // FPDF_ERR_FILE: PDFium could not open the file.
      PdfException(errorCode: 2) => l10n.libraryImportReasonUnreadable,
      PdfException() || FormatException() => l10n.libraryImportReasonDamaged,
      NoPagesException() => l10n.libraryImportReasonNoPages,
      MangaImagesMissingException(:final folderName) =>
        l10n.libraryImportReasonImagesMissing(folder: folderName),
      NotDownloadedException() => l10n.libraryImportReasonInICloud,
      NotABook.dictionary => l10n.libraryImportReasonDictionary,
      NotABook.backup => l10n.libraryImportReasonBackup,
      NotABook.otherType ||
      UnsupportedError() => l10n.libraryImportReasonUnsupported,
      // The copy, the extraction or the database filled the device.
      _ when isStorageFull(error) => l10n.localOcrStorageFull,
      FileSystemException(osError: OSError()) ||
      PlatformException(
        code: 'unreadable',
      ) => l10n.libraryImportReasonUnreadable,
      _ => l10n.libraryImportReasonUnknown,
    };

/// One file of a batch: the [name] a failure is reported under, and its
/// import, which reports its progress and returns the book it added, if any.
typedef _Import = ({
  String name,
  Future<Book?> Function(void Function(double? progress) onProgress) run,
});

/// Notifier for managing book import state.
class BookImportNotifier extends Notifier<BookImportState> {
  Timer? _autoDismissTimer;

  @override
  BookImportState build() => const BookImportState();

  void _showSuccess(String Function(AppLocalizations l10n) message, Book book) {
    _autoDismissTimer?.cancel();
    state = BookImportState(successMessage: message, importedBook: book);
    _autoDismissTimer = Timer(const Duration(seconds: 5), clearState);
  }

  /// Import one or more EPUB ('epub'), manga archive ('cbz': ZIP or RAR),
  /// PDF ('pdf') or mokuro manifest ('manga') files. Manifests in an
  /// Android SAF folder are 'manga_saf', with the folder's [safTreeUri].
  ///
  /// Individual failures don't abort the batch: remaining files still
  /// import, and a summary error names the files that failed and why.
  /// Returns the number of successfully imported books.
  Future<int> importFiles(
    List<String> filePaths, {
    required String format,
    String? safTreeUri,
  }) => _importAll([
    for (final path in filePaths)
      (
        name: p.basename(path),
        run: (onProgress) => importOne(
          path,
          format: format,
          safTreeUri: safTreeUri,
          onProgress: onProgress,
        ),
      ),
  ]);

  /// Imports the files another app opened in Mekuru, each for what it turns
  /// out to be. One whose book is in the library already is not added again.
  /// [confirmEpub] asks about an EPUB that may be too large for the device.
  ///
  /// Returns the book to open: the only file's, new or not.
  Future<Book?> importOpenedFiles(
    List<OpenedFile> files, {
    required Future<bool> Function(String epubPath) confirmEpub,
  }) async {
    logUsage('library.files_opened', attrs: {'count': files.length});
    Book? book;
    await _importAll([
      for (final file in files)
        (
          name: file.name,
          run: (onProgress) => _withCopy(file, (copy) async {
            book = await ref
                .read(bookRepositoryProvider)
                .getBookByFingerprint(await fileFingerprint(copy.path));
            if (book != null) return null;
            final format = await openedFileFormat(copy.path);
            final path = (await copy.rename(
              p.join(copy.parent.path, openedFileName(file.name, format)),
            )).path;
            if (format == 'epub' && !await confirmEpub(path)) return null;
            return book = await importOne(
              path,
              format: format,
              onProgress: onProgress,
            );
          }),
        ),
    ]);
    return files.length == 1 ? book : null;
  }

  /// Runs [action] on a copy of [file] that is gone afterwards.
  Future<Book?> _withCopy(
    OpenedFile file,
    Future<Book?> Function(File copy) action,
  ) async {
    final dir = Directory(
      p.join((await getTemporaryDirectory()).path, 'opened_files'),
    );
    Future<void> clear() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    }

    await clear(); // What an import that died with the app left.
    try {
      await dir.create(recursive: true);
      final copy = File(p.join(dir.path, 'copy'));
      await file.copyTo(copy.path);
      return await action(copy);
    } finally {
      await clear();
    }
  }

  /// The batch now importing. The next waits for it: files can be opened from
  /// another app at any moment, and [state] tells of one batch.
  Future<void> _batch = Future.value();

  /// Runs the imports one after another and says in [state] how it goes. One
  /// that returns null had nothing to add. Returns the number of books added.
  Future<int> _importAll(List<_Import> imports) {
    if (imports.isEmpty) return Future.value(0);
    final added = BookRepository.asImportInFlight(
      () => _batch.then((_) => _runBatch(imports)),
    );
    _batch = added.then((_) {}, onError: (_) {});
    return added;
  }

  Future<int> _runBatch(List<_Import> imports) async {
    final total = imports.length;
    final failures = <({String name, Object error})>[];
    final added = <Book>[];

    for (final (i, import) in imports.indexed) {
      void updateProgress(double? fileProgress) {
        state = BookImportState(
          isImporting: true,
          // A single file is indeterminate until it reports progress (EPUB
          // and mokuro manifests never do).
          progress: fileProgress == null && total == 1
              ? null
              : (i + (fileProgress ?? 0)) / total,
          batchCurrent: total > 1 ? i + 1 : null,
          batchTotal: total > 1 ? total : null,
        );
      }

      updateProgress(null);
      try {
        if (await import.run(updateProgress) case final book?) added.add(book);
      } catch (e, st) {
        logFailure('library.import_failed', e, stackTrace: st);
        failures.add((name: import.name, error: e));
      }
    }

    if (failures.isNotEmpty) {
      state = BookImportState(
        error: (l10n) => [
          if (total > 1)
            l10n.libraryImportPartial(
              succeeded: added.length,
              // Not the files that had nothing to add.
              total: added.length + failures.length,
            ),
          for (final failure in failures)
            l10n.libraryImportFailedFile(
              file: failure.name,
              reason: importFailureReason(l10n, failure.error),
            ),
        ].join('\n'),
      );
    } else if (added.isNotEmpty) {
      final book = added.last;
      _showSuccess(
        (l10n) => added.length == 1
            ? l10n.serverBrowseAddedToLibrary(title: book.title)
            : l10n.libraryImportedBooks(count: added.length),
        book,
      );
    } else {
      clearState();
    }
    return added.length;
  }

  /// One file through the import pipeline: the repository import (a PDF
  /// that turns out scanned explains itself), pending backup data and
  /// telemetry. [title] names a PDF (free-book downloads); other files
  /// carry their own. [sourceId] marks a downloaded free book (EPUB or PDF),
  /// before the scanned-PDF notice can offer OCR, which reads it.
  /// [safTreeUri] is the SAF folder of a 'manga_saf' manifest. Throws on
  /// failure; does not touch [state].
  Future<Book> importOne(
    String filePath, {
    required String format,
    String? title,
    String? sourceId,
    String? safTreeUri,
    void Function(double progress)? onProgress,
  }) async {
    final repo = ref.read(bookRepositoryProvider);
    // An archive without a .mokuro, or with one that did not fit it, brings no
    // text along.
    Book announceMissingOcr(({Book book, bool hasOcr}) imported) {
      if (!imported.hasOcr) {
        announce((l10n) => l10n.libraryImportedWithoutOcrMessage);
      }
      return imported.book;
    }

    final book = await tracedOperation(
      'book.import_duration_ms',
      action: () => switch (format) {
        'cbz' =>
          repo
              .importCbz(filePath, onProgress: onProgress)
              .then(announceMissingOcr),
        'pdf' =>
          repo
              .importPdf(
                filePath,
                title: title,
                sourceId: sourceId,
                onProgress: onProgress,
              )
              .then(explainIfScanned),
        'manga' || 'manga_saf' =>
          repo
              .importMangaFromFile(
                filePath,
                safTreeUri: safTreeUri,
                // A SAF manifest's path is synthetic: '/saf/<path in the
                // tree>', which may be in a subfolder.
                safSelectedFileRelativePath: safTreeUri == null
                    ? null
                    : p.posix.relative(filePath, from: '/saf'),
              )
              .then(announceMissingOcr),
        _ => repo.importEpub(filePath, sourceId: sourceId),
      },
      attributes: {'format': format},
    );
    await applyPendingBackupData(book);
    _logBookImported(format);
    return book;
  }

  /// One success log (mirrored to Firebase) plus a counter, so the failure
  /// rate is derivable against tracedOperation's book.import_failed count.
  void _logBookImported(String format) {
    logUsage('book.imported', attrs: {'format': format});
    countUsage('book.imported', attrs: {'format': format});
  }

  /// Check for pending backup data matching this book and apply it.
  Future<void> applyPendingBackupData(Book book) async {
    try {
      final pendingRepo = ref.read(pendingBookDataRepositoryProvider);
      final matchService = ref.read(bookMatchServiceProvider);
      final hashKey = await matchService.generateHashKeyForPath(
        book.filePath,
        book.bookType,
      );

      PendingBookData? pending;
      if (hashKey != null) {
        pending = await pendingRepo.findByBookKey(hashKey);
      }

      // Backward compatibility with old title-based backup keys.
      pending ??= await pendingRepo.findByBookKey(
        matchService.generateKey(book.title, book.bookType),
      );
      if (pending == null && book.bookType == 'manga') {
        pending = matchService.waitingForTitle(
          book,
          await pendingRepo.getAll(),
        );
      }

      if (pending != null) {
        final restoreService = ref.read(restoreServiceProvider);
        final entry = BackupSerializer.decodeBookEntry(pending.dataJson);
        await restoreService.applyBookData(book.id, entry);
        await pendingRepo.deleteById(pending.id);
        debugPrint('[Backup] Applied pending data for "${book.title}"');
      }
    } catch (e, st) {
      // Don't let pending data errors block import
      debugPrint('[Backup] Failed to apply pending data: $e');
      Sentry.captureException(e, stackTrace: st);
    }
  }

  void clearState() {
    _autoDismissTimer?.cancel();
    state = const BookImportState();
  }

  /// Throws when the book could not be deleted; the caller says so
  /// (saveLibraryChange), not the import banner.
  Future<void> deleteBook(int bookId) async {
    final repo = ref.read(bookRepositoryProvider);
    final book = await repo.getBookById(bookId);
    await repo.deleteBook(bookId);
    if (book != null) {
      logUsage('library.book_deleted', attrs: {'format': book.bookType});
    }
  }
}

final bookImportProvider =
    NotifierProvider<BookImportNotifier, BookImportState>(
      BookImportNotifier.new,
    );
