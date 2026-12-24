import 'dart:convert';
import 'dart:io';

import 'package:convert/convert.dart';
import 'package:crypto/crypto.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/features/backup/data/models/backup_manifest.dart';
import 'package:mekuru/features/backup/data/services/backup_serializer.dart';
import 'package:mekuru/features/manga/data/services/cbz_parser.dart';
import 'package:path/path.dart' as p;

/// Generates stable identity keys for books and matches them across backups.
class BookMatchService {
  static const _hashMarker = 'sha256';

  /// Generate a stable identity key for a book.
  ///
  /// Format: `{bookType}::{normalizedTitle}`
  /// Distinguishes an EPUB and a manga with the same title.
  String generateKey(String title, String bookType) =>
      '$bookType::${normalizeTitle(title)}';

  /// The title normalization every title-based match shares (backup
  /// matching, server linking): trim + lowercase.
  static String normalizeTitle(String title) => title.trim().toLowerCase();

  /// Returns whether [bookKey] is a hash-based key.
  bool isHashKey(String bookKey) {
    return bookKey.contains('::$_hashMarker::');
  }

  /// The book in [library] each of [entries] belongs to, in their order;
  /// null for one that is not there. Copies of one book each get their own.
  ///
  /// The file a book was imported from finds it at once, whatever another
  /// version made of that file (a PDF's pages are drawn at import), and a
  /// hash key finds its exact content. A manga's falls back further, because
  /// up to 1.83.1 the key also covered the page data Mekuru keeps beside the
  /// pages, which differs with every import: to the title where one entry and
  /// one manga are left with it, then to that old key, which still fits a
  /// manga nothing touched since (never one [justImported]). Not for an EPUB:
  /// its places mean nothing in other content, where a manga's are page
  /// numbers. A title is never enough for two different files.
  Future<List<Book?>> matchAll(
    List<BackupBookEntry> entries,
    List<Book> library, {
    bool justImported = false,
  }) async {
    final matches = List<Book?>.filled(entries.length, null);
    List<int> unmatched(bool Function(BackupBookEntry entry) where) => [
      for (final (i, entry) in entries.indexed)
        if (matches[i] == null && where(entry)) i,
    ];
    List<Book> free() {
      final taken = {for (final book in matches) book?.id};
      return [
        for (final book in library)
          if (!taken.contains(book.id)) book,
      ];
    }

    void pair(
      List<int> left,
      String? Function(BackupBookEntry entry) entryKey,
      Map<String, List<Book>> books,
    ) {
      for (final i in left) {
        final found = books[entryKey(entries[i])];
        if (found != null && found.isNotEmpty) matches[i] = found.removeAt(0);
      }
    }

    pair(unmatched((_) => true), _entryFileKey, _group(free(), _fileKey));

    // Reads every book left, so only for what the files did not settle.
    bool hashed(BackupBookEntry entry) => isHashKey(entry.bookKey);
    if (unmatched(hashed).isNotEmpty) {
      final keys = {
        for (final book in free())
          book.id: await generateHashKeyForPath(book.filePath, book.bookType),
      };
      pair(
        unmatched(hashed),
        (entry) => entry.bookKey,
        _group(free(), (book) => keys[book.id]),
      );
    }

    for (final i in unmatched((entry) => !hashed(entry))) {
      matches[i] = findLegacyMatch(entries[i].bookKey, [
        for (final book in library)
          if (!_isOtherFile(entries[i], book)) book,
      ]);
    }

    bool hashedManga(BackupBookEntry entry) =>
        entry.bookKey.startsWith('$_manga::$_hashMarker::');
    final byTitle = <String, List<int>>{};
    for (final i in unmatched(hashedManga)) {
      byTitle.putIfAbsent(normalizeTitle(entries[i].title), () => []).add(i);
    }
    final manga = _group(
      free().where((book) => book.bookType == _manga),
      (book) => normalizeTitle(book.title),
    );
    for (final MapEntry(key: title, value: same) in byTitle.entries) {
      if (same case [final i]) {
        final books = [
          for (final book in manga[title] ?? const <Book>[])
            if (!_isOtherFile(entries[i], book)) book,
        ];
        if (books.length == 1) matches[i] = books.single;
      }
    }

    // Reads whole manga a second time. An entry with a fingerprint is from a
    // version that no longer writes the old key.
    bool mayHaveOldKey(BackupBookEntry entry) =>
        hashedManga(entry) && entry.sourceFingerprint == null;
    if (!justImported && unmatched(mayHaveOldKey).isNotEmpty) {
      final keys = {
        for (final book in free())
          if (book.bookType == _manga)
            book.id: _toKey(await computeSha256ForPath(book.filePath), _manga),
      };
      pair(
        unmatched(mayHaveOldKey),
        (entry) => entry.bookKey,
        _group(free(), (book) => keys[book.id]),
      );
    }
    return matches;
  }

  /// The one of the [waiting] data rows for [book], which was just imported,
  /// or null: the newest of several, one with a hash key before one that
  /// goes by the title.
  Future<PendingBookData?> waitingFor(
    Book book,
    List<PendingBookData> waiting,
  ) async {
    final rows = <(PendingBookData, BackupBookEntry)>[
      for (final row in waiting.reversed)
        if (row.bookKey.startsWith('${book.bookType}::'))
          if (BackupSerializer.tryDecodeBookEntry(row) case final entry?)
            (row, entry),
    ];
    if (rows.isEmpty) return null;
    final matches = await matchAll(
      [for (final (_, entry) in rows) entry],
      [book],
      justImported: true,
    );
    final found = [
      for (final (i, (row, _)) in rows.indexed)
        if (matches[i] != null) row,
    ];
    return found.where((row) => isHashKey(row.bookKey)).firstOrNull ??
        found.firstOrNull;
  }

  static Map<String, List<Book>> _group(
    Iterable<Book> books,
    String? Function(Book book) keyOf,
  ) {
    final groups = <String, List<Book>>{};
    for (final book in books) {
      if (keyOf(book) case final key?) {
        groups.putIfAbsent(key, () => []).add(book);
      }
    }
    return groups;
  }

  static String? _fileKey(Book book) =>
      _toKey(book.sourceFingerprint, book.bookType);

  static String? _entryFileKey(BackupBookEntry entry) =>
      _toKey(entry.sourceFingerprint, entry.bookType);

  /// Whether [entry] and [book] are known to come from different files.
  static bool _isOtherFile(BackupBookEntry entry, Book book) {
    final (a, b) = (_entryFileKey(entry), _fileKey(book));
    return a != null && b != null && a != b;
  }

  static const _manga = 'manga';

  /// Generate the preferred backup key for a book:
  /// hash key when possible, otherwise legacy title key.
  Future<String> generatePreferredKey(
    String title,
    String bookType,
    String filePath,
  ) async {
    final hashKey = await generateHashKeyForPath(filePath, bookType);
    if (hashKey != null) return hashKey;
    return generateKey(title, bookType);
  }

  /// Generates a hash-based key from file or directory content:
  /// `{bookType}::sha256::{digest}`.
  ///
  /// A manga's covers its page images only: the page data beside them names
  /// the import folder and changes with OCR. That is all there is of one
  /// whose pages stay in a linked folder, so its key covers that, as before.
  /// Returns `null` when [filePath] cannot be read.
  Future<String?> generateHashKeyForPath(
    String filePath,
    String bookType,
  ) async {
    final pages = bookType == _manga
        ? await computeSha256ForPath(filePath, where: CbzParser.isImageFile)
        : null;
    return _toKey(pages ?? await computeSha256ForPath(filePath), bookType);
  }

  static String? _toKey(String? digest, String bookType) =>
      digest == null ? null : '$bookType::$_hashMarker::$digest';

  /// Computes SHA-256 for a file or directory.
  ///
  /// For directories, hashes all files in recursive relative-path order,
  /// including each relative path in the hash input for determinism. With
  /// [where], only the files whose path it accepts, and `null` for none.
  Future<String?> computeSha256ForPath(
    String filePath, {
    bool Function(String path)? where,
  }) async {
    final type = FileSystemEntity.typeSync(filePath, followLinks: false);
    if (type == FileSystemEntityType.notFound) return null;

    if (type == FileSystemEntityType.file) {
      final file = File(filePath);
      try {
        final digest = await sha256.bind(file.openRead()).first;
        return digest.toString();
      } catch (_) {
        return null;
      }
    }

    if (type != FileSystemEntityType.directory) return null;

    final dir = Directory(filePath);
    final files = <File>[];
    try {
      await for (final entity in dir.list(
        recursive: true,
        followLinks: false,
      )) {
        if (entity is File && (where == null || where(entity.path))) {
          files.add(entity);
        }
      }
    } catch (_) {
      return null;
    }
    if (where != null && files.isEmpty) return null;

    files.sort(
      (a, b) => p
          .relative(a.path, from: dir.path)
          .compareTo(p.relative(b.path, from: dir.path)),
    );

    final sink = AccumulatorSink<Digest>();
    final converter = sha256.startChunkedConversion(sink);
    try {
      for (final file in files) {
        final relativePath = p
            .relative(file.path, from: dir.path)
            .replaceAll('\\', '/');
        converter.add(utf8.encode(relativePath));
        converter.add([0]);
        await for (final chunk in file.openRead()) {
          converter.add(chunk);
        }
        converter.add([0]);
      }
      converter.close();
      return sink.events.single.toString();
    } catch (_) {
      return null;
    }
  }

  /// Find a matching book in the existing library by legacy title-based key.
  /// Returns the first match, or `null` if no match is found.
  Book? findLegacyMatch(String bookKey, List<Book> existingBooks) {
    for (final book in existingBooks) {
      final existingKey = generateKey(book.title, book.bookType);
      if (existingKey == bookKey) return book;
    }
    return null;
  }
}
