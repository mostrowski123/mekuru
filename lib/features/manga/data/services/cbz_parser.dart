import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:mekuru/core/platform/image_convert.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/core/utils/zip_decode.dart';
import 'package:mekuru/features/backup/data/models/full_backup_manifest.dart';
import 'package:mekuru/features/manga/data/services/comic_info.dart';
import 'package:path/path.dart' as p;
import 'package:rar_reader/rar_reader.dart';

/// What a file is that was imported or opened as a book and is none.
enum NotABook implements UserSideFailure {
  /// A Yomitan dictionary, which is a zip too.
  dictionary,

  /// A Mekuru full backup, a zip too.
  backup,

  /// Nothing Mekuru reads.
  otherType,
}

/// Metadata extracted from a CBZ archive.
class CbzMetadata {
  /// Title derived from the CBZ filename (sans extension).
  final String title;

  /// Directory where images were extracted.
  final String imageDirPath;

  /// Sorted list of image filenames (basename only).
  final List<String> imageFileNames;

  /// Path to the cover image (first image by natural sort).
  final String? coverImagePath;

  /// Page dimensions keyed by the extracted filename, read from image headers
  /// during extraction. Pages whose header could not be parsed are absent.
  final Map<String, ImageDimensions> imageDimensions;

  /// Path to an embedded `.mokuro` OCR manifest extracted from the archive,
  /// or null when the archive carries none.
  final String? mokuroJsonPath;

  /// Each extracted filename's path inside the archive (`ch2/001.jpg` for a
  /// page saved as `ch2_001.jpg`), with '/' between folders.
  final Map<String, String> archivePaths;

  /// The archive's ComicInfo.xml; null when it has none or it is unreadable.
  final ComicInfo? comicInfo;

  /// How many file entries of each kind the import did not use: the
  /// lowercased extension without its dot when it is 1 to 5 ASCII letters or
  /// digits, `hidden` for a name that starts with a dot, `none` for a name
  /// without an extension, `other` for any other extension.
  final Map<String, int> otherFiles;

  const CbzMetadata({
    required this.title,
    required this.imageDirPath,
    required this.imageFileNames,
    this.coverImagePath,
    this.imageDimensions = const {},
    this.mokuroJsonPath,
    this.archivePaths = const {},
    this.comicInfo,
    this.otherFiles = const {},
  });

  /// Dimensions for [imageFileName], or null if its header was unreadable.
  ImageDimensions? dimensionsOf(String imageFileName) =>
      imageDimensions[imageFileName];
}

/// Image dimensions read from file headers without full decode.
class ImageDimensions {
  final int width;
  final int height;
  const ImageDimensions(this.width, this.height);
}

/// Reads an image's pixel dimensions straight out of its header bytes.
///
/// JPEG and PNG — effectively every page in a manga archive — are parsed
/// directly, because `image`'s own `startDecode` is not a header read for
/// JPEG: it walks the frame and allocates the full coefficient buffer, which
/// measures ~31ms on a single 1600x2300 page and scales with pixel count, not
/// file size. A direct SOF read is ~2µs. AVIF, which the package cannot
/// read, is parsed directly too. Other formats fall back to the package
/// decoder, which is correct and rare enough not to matter.
///
/// Returns null for bytes that carry no readable header rather than throwing.
ImageDimensions? readImageDimensionsFromBytes(Uint8List bytes) {
  try {
    return _jpegDimensions(bytes) ??
        _pngDimensions(bytes) ??
        _avifDimensions(bytes) ??
        _fallbackDimensions(bytes);
  } catch (e) {
    debugPrint('[CbzParser] Failed to read image dimensions: $e');
    return null;
  }
}

/// JPEG: walk the marker segments to the frame header (SOF0-SOF15, excluding
/// the DHT/JPG/DAC markers that share the range) and read its size fields.
ImageDimensions? _jpegDimensions(Uint8List b) {
  if (b.length < 4 || b[0] != 0xFF || b[1] != 0xD8) return null;
  var i = 2;
  while (i + 9 < b.length) {
    if (b[i] != 0xFF) {
      i++;
      continue;
    }
    final marker = b[i + 1];
    // Padding and standalone markers carry no length field.
    if (marker == 0xFF ||
        marker == 0x01 ||
        (marker >= 0xD0 && marker <= 0xD8)) {
      i += marker == 0xFF ? 1 : 2;
      continue;
    }
    if (marker == 0xDA) return null; // start of scan: no frame header found
    final isFrameHeader =
        marker >= 0xC0 &&
        marker <= 0xCF &&
        marker != 0xC4 &&
        marker != 0xC8 &&
        marker != 0xCC;
    if (isFrameHeader) {
      final height = (b[i + 5] << 8) | b[i + 6];
      final width = (b[i + 7] << 8) | b[i + 8];
      return width > 0 && height > 0 ? ImageDimensions(width, height) : null;
    }
    final segmentLength = (b[i + 2] << 8) | b[i + 3];
    if (segmentLength < 2) return null; // malformed; refuse to loop forever
    i += 2 + segmentLength;
  }
  return null;
}

/// PNG: the IHDR chunk is fixed at offset 16, immediately after the 8-byte
/// signature and the chunk's own length/type fields.
ImageDimensions? _pngDimensions(Uint8List b) {
  const signature = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
  if (b.length < 24) return null;
  for (var i = 0; i < signature.length; i++) {
    if (b[i] != signature[i]) return null;
  }
  final width = (b[16] << 24) | (b[17] << 16) | (b[18] << 8) | b[19];
  final height = (b[20] << 24) | (b[21] << 16) | (b[22] << 8) | b[23];
  return width > 0 && height > 0 ? ImageDimensions(width, height) : null;
}

/// AVIF: the largest `ispe` (image spatial extent) property under
/// meta/iprp/ipco. The primary image's is the largest: a grid's covers its
/// tiles, an alpha plane matches it, a thumbnail is smaller.
// ponytail: ignores `irot`, so a rotated AVIF reports its stored size, which
// is also what the OCR decoders (ImageIO, libavif, BitmapRegionDecoder) read.
ImageDimensions? _avifDimensions(Uint8List b) {
  if (!isAvif(b)) return null;
  int u32(int i) =>
      (b[i] << 24) | (b[i + 1] << 16) | (b[i + 2] << 8) | b[i + 3];
  ImageDimensions? best;
  var bestArea = 0;
  void walk(int start, int end) {
    for (var i = start; i + 8 <= end;) {
      final size = u32(i);
      // 0 (to end of file) and 1 (64-bit size) only appear on mdat, which
      // follows meta.
      if (size < 8) return;
      final boxEnd = i + size < end ? i + size : end;
      switch (String.fromCharCodes(b, i + 4, i + 8)) {
        case 'meta':
          walk(i + 12, boxEnd); // a full box: version and flags come first
        case 'iprp' || 'ipco':
          walk(i + 8, boxEnd);
        case 'ispe' when i + 20 <= boxEnd:
          final width = u32(i + 12);
          final height = u32(i + 16);
          if (width * height > bestArea) {
            bestArea = width * height;
            best = ImageDimensions(width, height);
          }
      }
      i += size;
    }
  }

  walk(0, b.length);
  return best;
}

/// Reads image dimensions from the first 64 KB of the file at [path] —
/// enough for the JPEG SOF, PNG IHDR and AVIF meta headers above without
/// pulling whole pages into memory.
Future<ImageDimensions?> readImageDimensionsFromFile(String path) async {
  final raf = await File(path).open();
  try {
    return readImageDimensionsFromBytes(await raf.read(65536));
  } finally {
    await raf.close();
  }
}

ImageDimensions? _fallbackDimensions(Uint8List bytes) {
  final info = img.findDecoderForData(bytes)?.startDecode(bytes);
  if (info == null || info.width <= 0 || info.height <= 0) return null;
  return ImageDimensions(info.width, info.height);
}

/// Handles one file entry of an archive; [read] returns its data.
typedef _OnFile =
    Future<void> Function(String entryPath, Uint8List Function() read);

/// Parses manga archives into sorted image collections: CBZ/ZIP, and
/// CBR/RAR through package:rar_reader.
///
/// The archives hold image files (.jpg, .png, etc). This parser extracts the
/// images, sorts them naturally by filename, and provides metadata
/// compatible with the manga reader.
class CbzParser {
  /// The archive kinds [extract] reads, with their dots.
  static const archiveExtensions = ['.cbz', '.zip', '.cbr', '.rar'];

  static const Set<String> imageExtensions = {
    '.jpg',
    '.jpeg',
    '.png',
    '.gif',
    '.webp',
    '.bmp',
    '.tiff',
    '.tif',
    '.avif',
  };

  static final _shortExtension = RegExp(r'^[a-z0-9]{1,5}$');

  /// Canonical file name for page [oneBasedIndex] in a converted or exported
  /// manga book: zero-padded index plus [sourceName]'s lowercased extension,
  /// so natural and lexicographic sorts agree on the page order.
  // ponytail: pads to 4 digits — a >9999-page volume would sort wrong.
  static String pageFileName(int oneBasedIndex, String sourceName) =>
      '${oneBasedIndex.toString().padLeft(4, '0')}'
      '${p.extension(sourceName).toLowerCase()}';

  /// File name an embedded `.mokuro` manifest is extracted to (in the book
  /// dir, beside `images/`).
  static const String embeddedMokuroFileName = 'embedded.mokuro';

  /// Extract a ZIP or RAR archive to [outputDir] and return metadata.
  ///
  /// Images are extracted to `[outputDir]/images/`. Files nested in
  /// subdirectories within the archive are flattened into the images folder.
  /// Non-image files (e.g., metadata XML, thumbs.db) are skipped. A RAR
  /// archive throws [RarException] (a [FormatException]) when it can't be
  /// read, including the [RarEncryptedException] and
  /// [RarSolidUnsupportedException] cases. Any other file that is no whole
  /// ZIP throws a [FormatException], and a ZIP that is something else of
  /// Mekuru's [NotABook].
  static Future<CbzMetadata> extract(
    String cbzPath,
    String outputDir, {
    void Function(double progress)? onProgress,
  }) async {
    final title = p.basenameWithoutExtension(cbzPath);
    final imageDir = Directory(p.join(outputDir, 'images'));
    await imageDir.create(recursive: true);

    final imageDimensions = <String, ImageDimensions>{};
    // Saved page name → its path in the archive, which decides page order.
    final entryPaths = <String, String>{};
    String? mokuroJsonPath;
    ComicInfo? comicInfo;
    final otherFiles = <String, int>{};
    void countOther(String kind) =>
        otherFiles.update(kind, (n) => n + 1, ifAbsent: () => 1);

    Future<void> writeImage(String entryPath, Uint8List data) async {
      final fileName = p.basename(entryPath);

      // Handle duplicate filenames from nested dirs by prefixing
      var outputName = fileName;
      if (entryPaths.containsKey(outputName)) {
        final parentDir = p.basename(p.dirname(entryPath));
        final stem = p.basenameWithoutExtension(fileName);
        final ext = p.extension(fileName);
        final prefix = (parentDir.isNotEmpty && parentDir != '.')
            ? '${parentDir}_'
            : '';
        final baseName = '$prefix$stem';
        outputName = '$baseName$ext';

        var suffix = 2;
        while (entryPaths.containsKey(outputName)) {
          outputName = '${baseName}_$suffix$ext';
          suffix++;
        }
      }

      await File(p.join(imageDir.path, outputName)).writeAsBytes(data);
      entryPaths[outputName] = entryPath;

      // The decompressed bytes are already in hand, so take the page size
      // now rather than reading every page back off disk after extraction.
      final dimensions = readImageDimensionsFromBytes(data);
      if (dimensions != null) {
        imageDimensions[outputName] = dimensions;
      }
    }

    // Every file entry of either archive type, in archive order. [read]
    // decompresses it; only pages and the manifest are read.
    Future<void> onFile(String entryPath, Uint8List Function() read) async {
      final baseName = p.basename(entryPath);
      final extension = p.extension(baseName).toLowerCase();
      if (baseName.startsWith('.')) {
        countOther('hidden');
      } else if (isImageFile(baseName)) {
        await writeImage(entryPath, read());
      } else if (mokuroJsonPath == null && extension == '.mokuro') {
        // An embedded mokuro OCR manifest (images + .mokuro archived
        // together) travels with the archive; extract it beside images/ so
        // the importer can restore tap-to-lookup without re-running OCR.
        final outPath = p.join(outputDir, embeddedMokuroFileName);
        await File(outPath).writeAsBytes(read());
        mokuroJsonPath = outPath;
      } else if (comicInfo == null &&
          baseName.toLowerCase() == 'comicinfo.xml') {
        comicInfo = ComicInfo.tryParse(
          utf8.decode(read(), allowMalformed: true),
        );
      } else if (extension.isEmpty) {
        countOther('none');
      } else {
        final kind = extension.substring(1);
        countOther(_shortExtension.hasMatch(kind) ? kind : 'other');
      }
    }

    // The bytes decide, not the extension: a .cbr is often a zip, and
    // servers hand out RAR comics under a .cbz name.
    if (await _isRar(cbzPath)) {
      await _extractRar(cbzPath, onFile, onProgress);
    } else {
      await _extractZip(cbzPath, onFile, onProgress);
    }

    // Pages in natural order of their full path in the archive, ignoring
    // case (as Komga and Mihon read CBZs): ch1/10.jpg comes before ch2/1.jpg
    // whatever the flattened names or the archive's entry order.
    final imageFileNames = entryPaths.keys.toList()
      ..sort(
        (a, b) => _naturalCompare(
          entryPaths[a]!.toLowerCase(),
          entryPaths[b]!.toLowerCase(),
        ),
      );

    // Cover is the first image
    final coverImagePath = imageFileNames.isNotEmpty
        ? p.join(imageDir.path, imageFileNames.first)
        : null;

    debugPrint(
      '[CbzParser] Extracted ${imageFileNames.length} images from "$title"',
    );

    return CbzMetadata(
      title: title,
      imageDirPath: imageDir.path,
      imageFileNames: imageFileNames,
      coverImagePath: coverImagePath,
      imageDimensions: imageDimensions,
      mokuroJsonPath: mokuroJsonPath,
      archivePaths: entryPaths,
      comicInfo: comicInfo,
      otherFiles: otherFiles,
    );
  }

  static Future<bool> _isRar(String path) async {
    final file = await File(path).open();
    try {
      return RarReader.isRar(await file.read(6));
    } finally {
      await file.close();
    }
  }

  static Future<void> _extractZip(
    String path,
    _OnFile onFile,
    void Function(double progress)? onProgress,
  ) async {
    // Stream-decode from disk: entries stay file-backed windows instead of
    // one whole-archive Uint8List.
    final input = InputFileStream(path);
    try {
      final files = decodeZip(input).where((f) => f.isFile);
      _refuseOtherZips({for (final file in files) file.name});
      final total = files.length;
      var done = 0;
      for (final file in files) {
        await onFile(file.name, () => file.content);
        // clear(), never close(): every entry shares the one file handle
        // owned by `input` — closing an entry would truncate all later ones.
        file.clear();
        onProgress?.call(++done / total);
      }
    } finally {
      // Awaited: an unawaited close races file deletion on Windows
      // (sharing violation) — same reason as kanjivg_download_service.
      await input.close();
    }
  }

  /// Throws [NotABook] for the other zips a Mekuru user has. A full backup
  /// holds the pages of every manga, which would import as one endless book.
  static void _refuseOtherZips(Set<String> names) {
    if (names.contains(FullBackupManifest.databaseEntry)) {
      throw NotABook.backup;
    }
    if (names.contains('index.json') && names.any(_dictionaryBank.hasMatch)) {
      throw NotABook.dictionary;
    }
  }

  /// A Yomitan dictionary's data files: term_bank_1.json, kanji_bank_1.json,
  /// term_meta_bank_1.json.
  static final _dictionaryBank = RegExp(r'^\w+_bank_\d+\.json$');

  /// One pass in archive order: a solid RAR decompresses as one stream, so
  /// entries can't be revisited or counted up front.
  static Future<void> _extractRar(
    String path,
    _OnFile onFile,
    void Function(double progress)? onProgress,
  ) async {
    final length = await File(path).length();
    final reader = RarReader.open(path);
    try {
      for (var e = reader.nextEntry(); e != null; e = reader.nextEntry()) {
        if (e.isFile) await onFile(e.name, reader.readEntry);
        onProgress?.call(reader.bytesConsumed / length);
      }
      onProgress?.call(1.0);
    } finally {
      reader.close();
    }
  }

  // ── Private helpers ──

  /// True for file names with one of [imageExtensions].
  static bool isImageFile(String fileName) =>
      imageExtensions.contains(p.extension(fileName).toLowerCase());

  /// Image file names in cover order: a plain ASCII sort, not the natural
  /// order pages are read in. The mokuro page order does not always start
  /// with the cover (names like `_01.jpg` or `000.jpg` precede numbered
  /// pages, and the ASCII sort puts them first). The manga import and the
  /// full restore both take the first existing name from this list.
  static List<String> coverCandidates(Iterable<String> fileNames) =>
      fileNames.where(isImageFile).toList()..sort();

  /// Natural string comparison that handles embedded numbers.
  /// Matches the algorithm in MokuroParser for consistency.
  static int _naturalCompare(String a, String b) {
    final aSegments = _splitNumeric(a);
    final bSegments = _splitNumeric(b);
    final len = aSegments.length < bSegments.length
        ? aSegments.length
        : bSegments.length;

    for (var i = 0; i < len; i++) {
      final aNum = int.tryParse(aSegments[i]);
      final bNum = int.tryParse(bSegments[i]);
      if (aNum != null && bNum != null) {
        if (aNum != bNum) return aNum.compareTo(bNum);
      } else {
        final cmp = aSegments[i].compareTo(bSegments[i]);
        if (cmp != 0) return cmp;
      }
    }
    return aSegments.length.compareTo(bSegments.length);
  }

  static List<String> _splitNumeric(String s) {
    return RegExp(r'(\d+|\D+)').allMatches(s).map((m) => m.group(0)!).toList();
  }
}
