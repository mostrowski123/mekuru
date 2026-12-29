import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:image/image.dart' as img;

/// Minimal valid JPEG (1x1 pixel) used as the fixture cover image.
const testCoverJpegBytes = [
  0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10, 0x4A, 0x46, 0x49, 0x46, 0x00, //
  0x01, 0x01, 0x00, 0x00, 0x01, 0x00, 0x01, 0x00, 0x00, 0xFF, 0xD9,
];

/// Hand-crafted corrupt zip: a CDFH that claims a 255-byte filename, followed
/// by an EOCD that points back to byte 0. The decoder reads the CDFH header,
/// then tries to read the filename, runs past EOF, and throws — the same
/// RangeError path that crashed in production.
const corruptZipBytes = [
  // Central Directory File Header (46 bytes)
  0x50, 0x4B, 0x01, 0x02, // signature
  0x1F, 0x00, 0x0A, 0x00, // versions
  0x00, 0x00, 0x00, 0x00, // flags, compression
  0x00, 0x00, 0x00, 0x00, // mod time/date
  0x00, 0x00, 0x00, 0x00, // crc
  0x00, 0x00, 0x00, 0x00, // compressed size
  0x00, 0x00, 0x00, 0x00, // uncompressed size
  0xFF, 0x00, // filename length = 255 (no bytes follow)
  0x00, 0x00, // extra length
  0x00, 0x00, // comment length
  0x00, 0x00, // disk number
  0x00, 0x00, // internal attrs
  0x00, 0x00, 0x00, 0x00, // external attrs
  0x00, 0x00, 0x00, 0x00, // local header offset
  // End of Central Directory Record (22 bytes)
  0x50, 0x4B, 0x05, 0x06, // signature
  0x00, 0x00, 0x00, 0x00, // disk numbers
  0x01, 0x00, 0x01, 0x00, // entries
  0x2E, 0x00, 0x00, 0x00, // CD size = 46
  0x00, 0x00, 0x00, 0x00, // CD offset = 0
  0x00, 0x00, // comment length
];

/// Creates a minimal valid EPUB zip file for testing.
///
/// Returns the path to the written file; the caller owns cleanup of the
/// containing temp directory (the file's parent).
Future<String> createTestEpub({
  String title = 'テスト本',
  String? author,
  String? language,
  String? pageProgressionDirection,
  String? primaryWritingMode,
  bool includeCover = true,
  bool includeContainerXml = true,
  String? customOpfContent,
  String? stylesheetContent,
  String? chapterBodyStyle,
  String fileName = 'test.epub',
}) async {
  final archive = Archive();

  // META-INF/container.xml
  if (includeContainerXml) {
    final containerXml = '''<?xml version="1.0" encoding="UTF-8"?>
<container version="1.0" xmlns="urn:oasis:names:tc:opendocument:xmlns:container">
  <rootfiles>
    <rootfile full-path="OEBPS/content.opf" media-type="application/oebps-package+xml"/>
  </rootfiles>
</container>''';
    final containerBytes = utf8.encode(containerXml);
    archive.addFile(
      ArchiveFile(
        'META-INF/container.xml',
        containerBytes.length,
        containerBytes,
      ),
    );
  }

  // OEBPS/content.opf
  final opfContent =
      customOpfContent ??
      '''<?xml version="1.0" encoding="UTF-8"?>
<package xmlns="http://www.idpf.org/2007/opf" version="3.0">
  <metadata xmlns:dc="http://purl.org/dc/elements/1.1/">
    <dc:title>$title</dc:title>
    ${author != null ? '<dc:creator>$author</dc:creator>' : ''}
    ${language != null ? '<dc:language>$language</dc:language>' : ''}
    <meta name="cover" content="cover-img"/>
    ${primaryWritingMode != null ? '<meta name="primary-writing-mode" content="$primaryWritingMode"/>' : ''}
  </metadata>
  <manifest>
    ${includeCover ? '<item id="cover-img" href="images/cover.jpg" media-type="image/jpeg"/>' : ''}
    ${stylesheetContent != null ? '<item id="css-main" href="styles/main.css" media-type="text/css"/>' : ''}
    <item id="chapter1" href="chapter1.xhtml" media-type="application/xhtml+xml"/>
  </manifest>
  <spine${pageProgressionDirection != null ? ' page-progression-direction="$pageProgressionDirection"' : ''}>
    <itemref idref="chapter1"/>
  </spine>
</package>''';
  final opfBytes = utf8.encode(opfContent);
  archive.addFile(ArchiveFile('OEBPS/content.opf', opfBytes.length, opfBytes));

  // Cover image (tiny 1x1 JPEG placeholder)
  if (includeCover) {
    archive.addFile(
      ArchiveFile(
        'OEBPS/images/cover.jpg',
        testCoverJpegBytes.length,
        testCoverJpegBytes,
      ),
    );
  }

  // Stylesheet
  if (stylesheetContent != null) {
    final cssBytes = utf8.encode(stylesheetContent);
    archive.addFile(
      ArchiveFile('OEBPS/styles/main.css', cssBytes.length, cssBytes),
    );
  }

  // Chapter content
  final bodyTag = chapterBodyStyle != null
      ? '<body style="$chapterBodyStyle">'
      : '<body>';
  final chapterContent = utf8.encode('''<?xml version="1.0" encoding="UTF-8"?>
<html xmlns="http://www.w3.org/1999/xhtml">
<head><title>Chapter 1</title></head>
$bodyTag<p>これはテストです。</p></body>
</html>''');
  archive.addFile(
    ArchiveFile('OEBPS/chapter1.xhtml', chapterContent.length, chapterContent),
  );

  // Write to temp file
  final tempDir = await Directory.systemTemp.createTemp('epub_test_');
  final epubPath = '${tempDir.path}/$fileName';
  await File(epubPath).writeAsBytes(ZipEncoder().encode(archive));

  return epubPath;
}

/// Creates a fixed-layout (image-per-page) manga EPUB for testing.
///
/// Page `i` (0-based, spine order) is a PNG sized `(10 + i) x (100 + i)`, so
/// tests can tell which source image landed on which converted page purely by
/// its dimensions; pages in [landscapePages] are `(100 + i) x (10 + i)`
/// instead. Every XHTML doc contains `&nbsp;` to require the HTML5 entity
/// mapping when parsed.
///
/// [itemrefProperties] sets a page's spine `properties` (e.g.
/// `rendition:page-spread-left`). [pageDocNames] names a page's XHTML
/// document instead of `page_<i>.xhtml`; its zip entry and its manifest href
/// are both written as given. [prePaginated] declares a fixed layout, with
/// a viewport the size of each page's image; its pages are for a browser,
/// whose XML parser rejects `&nbsp;`, so they spell it `&#160;`.
///
/// Returns the path to the written file; the caller owns cleanup of the
/// containing temp directory (the file's parent).
Future<String> createFixedLayoutMangaEpub({
  int pageCount = 5,
  List<String>? imageNames,
  bool svgWrapped = false,
  int textOnlyPages = 0,
  bool nestedImageDir = false,
  bool urlEncodedHrefs = false,
  bool coverPageReusesFirstImage = false,
  Map<int, String> itemrefProperties = const {},
  Map<int, String> pageDocNames = const {},
  Set<int> landscapePages = const {},
  bool prePaginated = false,
}) async {
  final names = imageNames ?? [for (var i = 0; i < pageCount; i++) 'p$i.png'];
  final archive = Archive();

  void addEntry(String path, List<int> bytes) {
    archive.addFile(ArchiveFile(path, bytes.length, bytes));
  }

  void addText(String path, String content) =>
      addEntry(path, utf8.encode(content));

  addText('META-INF/container.xml', '''<?xml version="1.0" encoding="UTF-8"?>
<container version="1.0" xmlns="urn:oasis:names:tc:opendocument:xmlns:container">
  <rootfiles>
    <rootfile full-path="OEBPS/content.opf" media-type="application/oebps-package+xml"/>
  </rootfiles>
</container>''');

  final docDir = nestedImageDir ? 'text/' : '';
  String imageRef(String name) {
    final encoded = urlEncodedHrefs ? Uri.encodeComponent(name) : name;
    return nestedImageDir ? '../images/$encoded' : 'images/$encoded';
  }

  (int, int) pageSize(int i) =>
      landscapePages.contains(i) ? (100 + i, 10 + i) : (10 + i, 100 + i);

  String pageDoc(String name, int i) {
    final body = svgWrapped
        ? '<svg xmlns="http://www.w3.org/2000/svg" '
              'xmlns:xlink="http://www.w3.org/1999/xlink" viewBox="0 0 10 10">'
              '<image xlink:href="${imageRef(name)}" width="10" height="10"/></svg>'
        : '<img src="${imageRef(name)}" alt=""/>';
    final (width, height) = pageSize(i);
    final viewport = prePaginated
        ? '<meta name="viewport" content="width=$width, height=$height"/>'
        : '';
    final nbsp = prePaginated ? '&#160;' : '&nbsp;';
    return '''<?xml version="1.0" encoding="UTF-8"?>
<html xmlns="http://www.w3.org/1999/xhtml">
<head><title>$nbsp</title>$viewport</head>
<body>$body</body>
</html>''';
  }

  final manifestItems = <String>[];
  final spineRefs = <String>[];

  if (coverPageReusesFirstImage) {
    addText('OEBPS/${docDir}cover.xhtml', pageDoc(names.first, 0));
    manifestItems.add(
      '<item id="coverpage" href="${docDir}cover.xhtml" media-type="application/xhtml+xml"/>',
    );
    spineRefs.add('<itemref idref="coverpage"/>');
  }

  for (var i = 0; i < names.length; i++) {
    final (width, height) = pageSize(i);
    addEntry(
      'OEBPS/images/${names[i]}',
      img.encodePng(img.Image(width: width, height: height)),
    );
    final doc = pageDocNames[i] ?? 'page_$i.xhtml';
    addText('OEBPS/$docDir$doc', pageDoc(names[i], i));
    manifestItems
      ..add(
        '<item id="img$i" href="images/${names[i]}" media-type="image/png"/>',
      )
      ..add(
        '<item id="page$i" href="$docDir$doc" media-type="application/xhtml+xml"/>',
      );
    final properties = itemrefProperties[i];
    spineRefs.add(
      properties == null
          ? '<itemref idref="page$i"/>'
          : '<itemref idref="page$i" properties="$properties"/>',
    );
  }

  for (var i = 0; i < textOnlyPages; i++) {
    addText('OEBPS/text_$i.xhtml', '''<?xml version="1.0" encoding="UTF-8"?>
<html xmlns="http://www.w3.org/1999/xhtml">
<head><title>Text</title></head>
<body><p>あとがき&nbsp;$i</p></body>
</html>''');
    manifestItems.add(
      '<item id="txt$i" href="text_$i.xhtml" media-type="application/xhtml+xml"/>',
    );
    spineRefs.add('<itemref idref="txt$i"/>');
  }

  addText('OEBPS/content.opf', '''<?xml version="1.0" encoding="UTF-8"?>
<package xmlns="http://www.idpf.org/2007/opf" version="3.0">
  <metadata xmlns:dc="http://purl.org/dc/elements/1.1/">
    <dc:title>漫画テスト</dc:title>
    <dc:language>ja</dc:language>
    ${prePaginated ? '<meta property="rendition:layout">pre-paginated</meta>' : ''}
  </metadata>
  <manifest>
    ${manifestItems.join('\n    ')}
  </manifest>
  <spine page-progression-direction="rtl">
    ${spineRefs.join('\n    ')}
  </spine>
</package>''');

  final tempDir = await Directory.systemTemp.createTemp('epub_manga_test_');
  final epubPath = '${tempDir.path}/manga.epub';
  await File(epubPath).writeAsBytes(ZipEncoder().encode(archive));

  return epubPath;
}

/// [epub] as a program writes it that doesn't know how long a file is until it
/// is written: each has its sizes after it, in 64 bits. The list at the end has
/// them too, so everybody can read it. `package:archive` reads the size as 0,
/// which `decodeZip` puts right.
Uint8List withSizesAfterFiles(Uint8List epub) {
  final zip = BytesBuilder();
  final list = BytesBuilder();
  void write(BytesBuilder to, List<(int value, int bytes)> fields) {
    for (final (value, bytes) in fields) {
      final data = ByteData(8)..setUint64(0, value, Endian.little);
      to.add(Uint8List.sublistView(data, 0, bytes));
    }
  }

  final files = ZipDecoder().decodeBytes(epub).files;
  for (final file in files) {
    final name = utf8.encode(file.name);
    final size = file.content.length;
    final start = zip.length;
    // Version, flags, method, time and date.
    const how = [(45, 2), (0x0808, 2), (0, 2), (0, 2), (0x5D98, 2)];
    write(zip, [
      (0x04034b50, 4),
      ...how,
      (0, 4),
      (0, 4),
      (0, 4),
      (name.length, 2),
      (0, 2),
    ]);
    zip
      ..add(name)
      ..add(file.content);
    write(zip, [(0x08074b50, 4), (file.crc32!, 4), (size, 8), (size, 8)]);
    write(list, [
      (0x02014b50, 4),
      (45, 2),
      ...how,
      (file.crc32!, 4),
      (size, 4),
      (size, 4),
      (name.length, 2),
      (0, 2),
      (0, 2),
      (0, 2),
      (0, 2),
      (0, 4),
      (start, 4),
    ]);
    list.add(name);
  }
  final listStart = zip.length;
  zip.add(list.toBytes());
  write(zip, [
    (0x06054b50, 4),
    (0, 4),
    (files.length, 2),
    (files.length, 2),
    (list.length, 4),
    (listStart, 4),
    (0, 2),
  ]);
  return zip.toBytes();
}
