import 'dart:ui' show Rect;

import 'package:path/path.dart' as p;

/// File name of the cached page/OCR data inside a manga book's directory.
const String mangaPagesCacheFileName = 'pages_cache.json';

/// File name of the PDF kept beside it for the pages the reader draws from it
/// ([MokuroPage.drawn]).
const String mangaPdfFileName = 'book.pdf';

/// Why a manga's pages cannot be read or changed. Whoever shows it words it.
enum MangaPagesUnavailable implements Exception {
  /// The book is no longer in the library.
  bookGone,

  /// Its [mangaPagesCacheFileName] is gone: only a new import brings it
  /// back.
  pagesMissing,
}

/// Manifest for a single mokuro book discovered in a directory.
/// Contains paths but no parsed page data yet.
class MokuroBookManifest {
  final String title;
  final String htmlPath;
  final String imageDirPath;
  final String ocrDirPath;
  final List<String> imageFileNames;
  final String? safTreeUri;
  final String? safImageDirRelativePath;

  const MokuroBookManifest({
    required this.title,
    required this.htmlPath,
    required this.imageDirPath,
    required this.ocrDirPath,
    required this.imageFileNames,
    this.safTreeUri,
    this.safImageDirRelativePath,
  });
}

/// One line of a manga's table of contents. Only a PDF brings one.
class MangaContentsEntry {
  final String title;

  /// 0-based index of the page it opens.
  final int pageIndex;

  /// How deep it is nested: 0 for a top-level chapter.
  final int depth;

  const MangaContentsEntry({
    required this.title,
    required this.pageIndex,
    this.depth = 0,
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'page': pageIndex,
    if (depth > 0) 'depth': depth,
  };

  factory MangaContentsEntry.fromJson(Map<String, dynamic> json) =>
      MangaContentsEntry(
        title: json['title'] as String,
        pageIndex: (json['page'] as num).toInt(),
        depth: (json['depth'] as num?)?.toInt() ?? 0,
      );
}

/// A fully parsed mokuro book with all page data.
class MokuroBook {
  static const int currentAutoCropVersion = 8;

  final String title;
  final String imageDirPath;
  final String? safTreeUri;
  final String? safImageDirRelativePath;
  final int autoCropVersion;
  final String? ocrSource;
  final bool ocrCompleted;
  final String? ocrGeneration;
  final List<MokuroPage> pages;

  /// Imported from a PDF. Unlike [ocrSource], which OCR and Delete OCR
  /// rewrite, this stays: it gives the book its own page direction, and its
  /// page images are JPEGs of exactly the pages' size. Pages can also be
  /// [MokuroPage.drawn].
  final bool fromPdf;

  /// The table of contents, empty for a book without one.
  final List<MangaContentsEntry> contents;

  const MokuroBook({
    required this.title,
    required this.imageDirPath,
    this.safTreeUri,
    this.safImageDirRelativePath,
    this.autoCropVersion = 0,
    this.ocrSource,
    this.ocrCompleted = false,
    this.ocrGeneration,
    required this.pages,
    this.fromPdf = false,
    this.contents = const [],
  });

  static const Object _unset = Object();

  /// Whether auto-crop bounds were ever computed for this book (by any
  /// version of the algorithm).
  bool get hasAutoCropBounds =>
      autoCropVersion > 0 || pages.any((page) => page.contentBounds != null);

  /// The PDF that [MokuroPage.drawn] pages are drawn from. Found from the
  /// images' folder, which a restore and a moved iOS container keep right.
  String get pdfPath => p.join(p.dirname(imageDirPath), mangaPdfFileName);

  /// SAF tree-relative path of [page]'s image, or `null` when this book is
  /// not SAF-backed (read it from `imageDirPath` instead).
  String? safImagePathFor(MokuroPage page) {
    final imageDirRel = safImageDirRelativePath;
    if (safTreeUri == null || imageDirRel == null) return null;
    return p.posix.join(imageDirRel, page.imageFileName);
  }

  /// `ocrSource` accepts an explicit `null` to clear the value; omitting the
  /// argument keeps the current one (hence the `Object?` sentinel default).
  MokuroBook copyWith({
    int? autoCropVersion,
    Object? ocrSource = _unset,
    bool? ocrCompleted,
    List<MokuroPage>? pages,
  }) => MokuroBook(
    title: title,
    imageDirPath: imageDirPath,
    safTreeUri: safTreeUri,
    safImageDirRelativePath: safImageDirRelativePath,
    autoCropVersion: autoCropVersion ?? this.autoCropVersion,
    ocrSource: identical(ocrSource, _unset)
        ? this.ocrSource
        : ocrSource as String?,
    ocrCompleted: ocrCompleted ?? this.ocrCompleted,
    ocrGeneration: ocrGeneration,
    pages: pages ?? this.pages,
    fromPdf: fromPdf,
    contents: contents,
  );

  Map<String, dynamic> toJson() => {
    'title': title,
    'imageDirPath': imageDirPath,
    if (safTreeUri != null) 'safTreeUri': safTreeUri,
    if (safImageDirRelativePath != null)
      'safImageDirRelativePath': safImageDirRelativePath,
    'autoCropVersion': autoCropVersion,
    if (ocrSource != null) 'ocrSource': ocrSource,
    'ocrCompleted': ocrCompleted,
    if (ocrGeneration != null) 'ocrGeneration': ocrGeneration,
    if (fromPdf) 'fromPdf': true,
    if (contents.isNotEmpty)
      'contents': contents.map((entry) => entry.toJson()).toList(),
    'pages': pages.map((p) => p.toJson()).toList(),
  };

  factory MokuroBook.fromJson(Map<String, dynamic> json) {
    final ocrSource = json['ocrSource'] as String?;
    final hasExplicitOcrCompleted = json.containsKey('ocrCompleted');
    return MokuroBook(
      title: (json['title'] as String?) ?? '',
      imageDirPath: json['imageDirPath'] as String,
      safTreeUri: json['safTreeUri'] as String?,
      safImageDirRelativePath: json['safImageDirRelativePath'] as String?,
      autoCropVersion: (json['autoCropVersion'] as num?)?.toInt() ?? 0,
      ocrSource: ocrSource,
      ocrGeneration: json['ocrGeneration'] as String?,
      ocrCompleted: hasExplicitOcrCompleted
          ? (json['ocrCompleted'] as bool? ?? false)
          : ocrSource != null,
      pages: (json['pages'] as List)
          .map((p) => MokuroPage.fromJson(p as Map<String, dynamic>))
          .toList(),
      fromPdf: json['fromPdf'] == true,
      contents: [
        for (final entry in json['contents'] as List? ?? const [])
          MangaContentsEntry.fromJson(entry as Map<String, dynamic>),
      ],
    );
  }
}

/// Where a page sits in a two-page spread, as its source declares it (an
/// EPUB's `page-spread-*` spine properties, or ComicInfo's DoublePage, which
/// is [center]). Pages detected as wide on screen are not stored.
enum MangaPageSpread { left, right, center }

/// A single manga page with its OCR data and computed word positions.
class MokuroPage {
  final int pageIndex;
  final String imageFileName;
  final int imgWidth;
  final int imgHeight;
  final List<MokuroTextBlock> blocks;
  final Rect? contentBounds;

  /// Native or remote page-level completion, including successful empty pages.
  /// Retained through word segmentation and export/backup cache updates.
  final Map<String, dynamic>? ocr;

  bool hasOcr(MokuroBook book) =>
      ocr?['completed'] == true || blocks.isNotEmpty || book.ocrCompleted;

  /// Optional extension in Mekuru-exported .mokuro files. Ordinary Mokuro
  /// imports retain their historical "all pages processed" semantics.
  static Map<String, dynamic>? importedOcrState(Map<String, dynamic> page) {
    if (!page.containsKey('mekuru_ocr')) return null;
    final value = page['mekuru_ocr'];
    if (value is Map && value['completed'] is bool) {
      return Map<String, dynamic>.from(value);
    }
    return const {'completed': false};
  }

  /// Label of the MeCab dictionary that produced this page's word
  /// segmentation (`MecabFeatureLayout.label`). `null` on caches written
  /// before provenance was recorded; those are treated as IPADIC.
  final String? segmentationDictionary;

  /// The page's declared place in a two-page spread; null when undeclared.
  final MangaPageSpread? spread;

  /// The reader draws this page from the book's PDF ([MokuroBook.pdfPath]).
  /// Its image file is there only once something needed one
  /// (`PdfPages.savePictures`), or for the cover.
  final bool drawn;

  const MokuroPage({
    required this.pageIndex,
    required this.imageFileName,
    required this.imgWidth,
    required this.imgHeight,
    required this.blocks,
    this.contentBounds,
    this.ocr,
    this.segmentationDictionary,
    this.spread,
    this.drawn = false,
  });

  MokuroPage copyWith({
    List<MokuroTextBlock>? blocks,
    Rect? contentBounds,
    String? segmentationDictionary,
    Map<String, dynamic>? ocr,
    MangaPageSpread? spread,
  }) => MokuroPage(
    pageIndex: pageIndex,
    imageFileName: imageFileName,
    imgWidth: imgWidth,
    imgHeight: imgHeight,
    blocks: blocks ?? this.blocks,
    contentBounds: contentBounds ?? this.contentBounds,
    ocr: ocr ?? this.ocr,
    segmentationDictionary:
        segmentationDictionary ?? this.segmentationDictionary,
    spread: spread ?? this.spread,
    drawn: drawn,
  );

  Map<String, dynamic> toJson() => {
    'pageIndex': pageIndex,
    'imageFileName': imageFileName,
    'imgWidth': imgWidth,
    'imgHeight': imgHeight,
    'blocks': blocks.map((b) => b.toJson()).toList(),
    if (ocr != null) 'ocr': ocr,
    if (segmentationDictionary != null)
      'segmentationDictionary': segmentationDictionary,
    // Every writer goes through toJson, so a declared spread is never lost:
    // cache merges drop keys a writer leaves out.
    if (spread != null) 'spread': spread!.name,
    if (drawn) 'drawn': true,
    if (contentBounds != null)
      'contentBounds': [
        contentBounds!.left,
        contentBounds!.top,
        contentBounds!.right,
        contentBounds!.bottom,
      ],
  };

  factory MokuroPage.fromJson(Map<String, dynamic> json) {
    final cb = json['contentBounds'] as List?;
    return MokuroPage(
      pageIndex: json['pageIndex'] as int,
      imageFileName: json['imageFileName'] as String,
      imgWidth: json['imgWidth'] as int,
      imgHeight: json['imgHeight'] as int,
      blocks: (json['blocks'] as List)
          .map((b) => MokuroTextBlock.fromJson(b as Map<String, dynamic>))
          .toList(),
      segmentationDictionary: json['segmentationDictionary'] as String?,
      ocr: (json['ocr'] as Map?)?.cast<String, dynamic>(),
      spread: MangaPageSpread.values.asNameMap()[json['spread']],
      drawn: json['drawn'] == true,
      contentBounds: cb != null
          ? Rect.fromLTRB(
              (cb[0] as num).toDouble(),
              (cb[1] as num).toDouble(),
              (cb[2] as num).toDouble(),
              (cb[3] as num).toDouble(),
            )
          : null,
    );
  }
}

/// A text block (speech bubble or text region) from mokuro OCR.
class MokuroTextBlock {
  /// Bounding rectangle [x1, y1, x2, y2] in image pixel coordinates.
  final List<double> box;

  /// Whether the text is vertical (top-to-bottom).
  final bool vertical;

  /// Estimated font size from OCR.
  final double fontSize;

  /// Per-line quadrilateral coordinates: list of 4-point quads.
  /// Each quad is [[x1,y1],[x2,y2],[x3,y3],[x4,y4]].
  final List<List<List<double>>> linesCoords;

  /// Recognized text per line.
  final List<String> lines;

  /// Word-level data computed by MeCab segmentation.
  final List<MokuroWord> words;

  const MokuroTextBlock({
    required this.box,
    required this.vertical,
    required this.fontSize,
    required this.linesCoords,
    required this.lines,
    this.words = const [],
  });

  /// Full text of this block (all lines concatenated).
  String get fullText => lines.join();

  MokuroTextBlock copyWith({List<MokuroWord>? words}) => MokuroTextBlock(
    box: box,
    vertical: vertical,
    fontSize: fontSize,
    linesCoords: linesCoords,
    lines: lines,
    words: words ?? this.words,
  );

  Map<String, dynamic> toJson() => {
    'box': box,
    'vertical': vertical,
    'fontSize': fontSize,
    'linesCoords': linesCoords,
    'lines': lines,
    'words': words.map((w) => w.toJson()).toList(),
  };

  factory MokuroTextBlock.fromJson(
    Map<String, dynamic> json,
  ) => MokuroTextBlock(
    box: (json['box'] as List).map((e) => (e as num).toDouble()).toList(),
    vertical: json['vertical'] as bool,
    fontSize: (json['fontSize'] as num).toDouble(),
    linesCoords: (json['linesCoords'] as List)
        .map(
          (line) => (line as List)
              .map(
                (point) =>
                    (point as List).map((v) => (v as num).toDouble()).toList(),
              )
              .toList(),
        )
        .toList(),
    lines: (json['lines'] as List).cast<String>(),
    words:
        (json['words'] as List?)
            ?.map((w) => MokuroWord.fromJson(w as Map<String, dynamic>))
            .toList() ??
        [],
  );

  /// Encode this block in mokuro OCR JSON shape — the inverse of
  /// [MokuroTextBlock.fromOcrJson]. Word segmentation is device-derived and
  /// deliberately excluded; importers recompute it with their own MeCab
  /// dictionary.
  Map<String, dynamic> toOcrJson() => {
    'box': box,
    'vertical': vertical,
    'font_size': fontSize,
    'lines_coords': linesCoords,
    'lines': lines,
  };

  /// Parse a mokuro OCR JSON block into a [MokuroTextBlock].
  factory MokuroTextBlock.fromOcrJson(Map<String, dynamic> json) {
    final box = json['box'];
    final vertical = json['vertical'];
    final fontSize = json['font_size'];
    final lines = json['lines'];
    return MokuroTextBlock(
      box: box is List
          ? box.map((e) => e is num ? e.toDouble() : 0.0).toList()
          : [0.0, 0.0, 0.0, 0.0],
      vertical: vertical is bool ? vertical : true,
      fontSize: fontSize is num ? fontSize.toDouble() : 0.0,
      linesCoords: _parseOcrLinesCoords(json['lines_coords']),
      // Unusable entries become empty strings rather than being dropped:
      // `lines` must stay index-aligned with `linesCoords`.
      lines: lines is List
          ? lines.map((e) => e is String ? e : '').toList()
          : const [],
    );
  }

  /// Parse the OCR `lines_coords` field, tolerating missing or malformed
  /// data — some mokuro-compatible tools omit it entirely or emit nulls.
  ///
  /// A malformed line quad becomes an empty list rather than being dropped,
  /// so indices stay aligned with `lines` (consumers skip quads with fewer
  /// than 4 points).
  static List<List<List<double>>> _parseOcrLinesCoords(dynamic raw) {
    if (raw is! List) return const [];
    return raw.map((line) {
      if (line is! List) return <List<double>>[];
      final quad = <List<double>>[];
      for (final point in line) {
        if (point is! List) return <List<double>>[];
        final coords = <double>[];
        for (final value in point) {
          if (value is! num) return <List<double>>[];
          coords.add(value.toDouble());
        }
        quad.add(coords);
      }
      return quad;
    }).toList();
  }
}

/// A single word within a text block, with its bounding box in image coords.
class MokuroWord {
  final String surface;
  final String? dictionaryForm;
  final String? reading;

  /// Bounding box in image pixel coordinates.
  final Rect boundingBox;

  final int blockIndex;
  final int lineIndex;
  final int charStartInLine;
  final int charEndInLine;

  const MokuroWord({
    required this.surface,
    this.dictionaryForm,
    this.reading,
    required this.boundingBox,
    required this.blockIndex,
    required this.lineIndex,
    required this.charStartInLine,
    required this.charEndInLine,
  });

  Map<String, dynamic> toJson() => {
    'surface': surface,
    if (dictionaryForm != null) 'dictForm': dictionaryForm,
    if (reading != null) 'reading': reading,
    'box': [
      boundingBox.left,
      boundingBox.top,
      boundingBox.right,
      boundingBox.bottom,
    ],
    'blockIdx': blockIndex,
    'lineIdx': lineIndex,
    'charStart': charStartInLine,
    'charEnd': charEndInLine,
  };

  factory MokuroWord.fromJson(Map<String, dynamic> json) {
    final box = json['box'] as List;
    return MokuroWord(
      surface: json['surface'] as String,
      dictionaryForm: json['dictForm'] as String?,
      reading: json['reading'] as String?,
      boundingBox: Rect.fromLTRB(
        (box[0] as num).toDouble(),
        (box[1] as num).toDouble(),
        (box[2] as num).toDouble(),
        (box[3] as num).toDouble(),
      ),
      blockIndex: json['blockIdx'] as int,
      lineIndex: json['lineIdx'] as int,
      charStartInLine: json['charStart'] as int,
      charEndInLine: json['charEnd'] as int,
    );
  }
}
