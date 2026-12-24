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
  /// A hash key finds its exact content. A manga's falls back further,
  /// because up to 1.83.1 the key also covered the page data Mekuru keeps
  /// beside the pages, which differs with every import: to the title where
  /// one entry and one manga are left with it, then to that old key, which
  /// still fits a manga nothing touched since. Never for an EPUB: its places
  /// mean nothing in other content, where a manga's are page numbers.
  Future<List<Book?>> matchAll(
    List<BackupBookEntry> entries,
    List<Book> library,
  ) async {
    final matches = List<Book?>.filled(entries.length, null);
    final taken = <int>{};

    Future<void> matchBy(
      Future<String?> Function(Book book) keyOf,
      Iterable<Book> books,
    ) async {
      final byKey = <String, List<Book>>{};
      for (final book in books) {
        final key = await keyOf(book);
        if (key != null) byKey.putIfAbsent(key, () => []).add(book);
      }
      for (final (i, entry) in entries.indexed) {
        final found = matches[i] == null ? byKey[entry.bookKey] : null;
        if (found == null || found.isEmpty) continue;
        matches[i] = found.removeAt(0);
        taken.add(matches[i]!.id);
      }
    }

    if (entries.any((entry) => isHashKey(entry.bookKey))) {
      await matchBy(_hashKey, library);
    }
    for (final (i, entry) in entries.indexed) {
      if (isHashKey(entry.bookKey)) continue;
      matches[i] = findLegacyMatch(entry.bookKey, library);
    }

    List<int> left() => [
      for (final (i, entry) in entries.indexed)
        if (matches[i] == null && _isMangaHashKey(entry.bookKey)) i,
    ];
    List<Book> free() => [
      for (final book in library)
        if (book.bookType == _manga && !taken.contains(book.id)) book,
    ];

    final entriesByTitle = <String, List<int>>{};
    for (final i in left()) {
      final title = normalizeTitle(entries[i].title);
      entriesByTitle.putIfAbsent(title, () => []).add(i);
    }
    final booksByTitle = <String, List<Book>>{};
    for (final book in free()) {
      booksByTitle.putIfAbsent(normalizeTitle(book.title), () => []).add(book);
    }
    for (final MapEntry(key: title, value: same) in entriesByTitle.entries) {
      if (booksByTitle[title] case [final book] when same.length == 1) {
        matches[same.single] = book;
        taken.add(book.id);
      }
    }

    // Last, as it reads whole manga a second time.
    if (left().isNotEmpty) {
      await matchBy(
        (book) async => _toHashKey(
          await computeSha256ForPath(book.filePath),
          book.bookType,
        ),
        free(),
      );
    }
    return matches;
  }

  Future<String?> _hashKey(Book book) =>
      generateHashKeyForPath(book.filePath, book.bookType);

  static const _manga = 'manga';

  /// Of either kind [matchAll] knows.
  bool _isMangaHashKey(String bookKey) =>
      bookKey.startsWith('$_manga::$_hashMarker::');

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
    return _toHashKey(pages ?? await computeSha256ForPath(filePath), bookType);
  }

  static String? _toHashKey(String? digest, String bookType) =>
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

  /// The one of the [waiting] data rows for [book], a manga, by title, or
  /// null when there is none or several: see [matchAll] for why its key may
  /// not fit.
  PendingBookData? waitingForTitle(Book book, List<PendingBookData> waiting) {
    final title = normalizeTitle(book.title);
    final same = [
      for (final row in waiting)
        if (_isMangaHashKey(row.bookKey) &&
            normalizeTitle(
                  BackupSerializer.tryDecodeBookEntry(row)?.title ?? '',
                ) ==
                title)
          row,
    ];
    return same.length == 1 ? same.single : null;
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
