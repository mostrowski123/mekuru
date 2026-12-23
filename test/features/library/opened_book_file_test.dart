import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/features/library/data/services/opened_book_file.dart';
import 'package:mekuru/features/manga/data/services/cbz_parser.dart'
    show NotABook;
import 'package:xml/xml.dart';

import '../../shared/epub_fixtures.dart';
import '../../shared/rar_fixtures.dart';

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('opened_book_'));
  tearDown(() => dir.deleteSync(recursive: true));

  /// What a file holding [bytes] turns out to be. It has no extension, as
  /// the copy of an opened file has none.
  Future<String> formatOf(List<int> bytes) {
    final file = File('${dir.path}/copy')..writeAsBytesSync(bytes);
    return openedFileFormat(file.path);
  }

  List<int> zip(Map<String, List<int>> files) {
    final archive = Archive();
    files.forEach(
      (name, bytes) =>
          archive.addFile(ArchiveFile.noCompress(name, bytes.length, bytes)),
    );
    return ZipEncoder().encode(archive);
  }

  final pdf = utf8.encode('%PDF-1.7\n%%EOF');

  test('each kind of book is told by its content', () async {
    final epub = await createTestEpub();
    addTearDown(() => File(epub).parent.deleteSync(recursive: true));

    expect(await formatOf(File(epub).readAsBytesSync()), 'epub');
    expect(await formatOf(zip({'1.jpg': testCoverJpegBytes})), 'cbz');
    // A .cbr and a .rar alike, old format and new.
    expect(await formatOf(rar4Basic), 'cbz');
    expect(await formatOf(rar5MultipleFiles), 'cbz');
    expect(await formatOf(pdf), 'pdf');
    expect(await formatOf([...utf8.encode('junk\r\n'), ...pdf]), 'pdf');
  });

  test('a zip with a PDF at its start is still a zip', () async {
    expect(
      await formatOf(
        zip({
          'extra.pdf': pdf,
          '1.jpg': [1],
        }),
      ),
      'cbz',
    );
  });

  test('any other file is no book', () async {
    for (final other in [
      utf8.encode('a text file'),
      <int>[],
      [0x50],
    ]) {
      await expectLater(formatOf(other), throwsA(NotABook.otherType));
    }
  });
  test('a damaged zip says it is damaged', () async {
    await expectLater(
      formatOf([0x50, 0x4B, 0x03, 0x04, 0, 0]),
      throwsFormatException,
    );
  });

  test('a book keeps the name the other app gave it', () {
    expect(openedFileName('よつばと! 1.cbr', 'cbz'), 'よつばと! 1.cbz');
    expect(openedFileName('Report.PDF', 'pdf'), 'Report.pdf');
    // No extension: the dot belongs to the title.
    expect(openedFileName('Vol.1', 'cbz'), 'Vol.1.cbz');
    expect(
      openedFileName('primary:Books/a.epub', 'epub'),
      'primary:Books a.epub',
    );
    expect(openedFileName('', 'pdf'), 'book.pdf');
    expect(openedFileName('.epub', 'epub'), 'book.epub');

    // 255 bytes is what a file system takes; 漢 is three.
    final long = openedFileName('${'漢' * 300}.cbz', 'cbz');
    expect(long, '${'漢' * 66}.cbz');
  });

  // iOS looks a file name's extension up among the kinds of data only, so a
  // type that is an archive but not data never gets Mekuru offered for it.
  test('iOS knows each comic type declared for Mekuru as data', () {
    final plist = XmlDocument.parse(
      File('ios/Runner/Info.plist').readAsStringSync(),
    );
    XmlElement valueOf(XmlElement dict, String key) => dict.childElements
        .firstWhere((e) => e.name.local == 'key' && e.innerText == key)
        .nextElementSibling!;
    List<String> strings(XmlElement array) => [
      for (final e in array.childElements) e.innerText,
    ];

    final root = plist.rootElement.childElements.single;
    final kindsOf = {
      for (final type in valueOf(
        root,
        'UTImportedTypeDeclarations',
      ).childElements)
        valueOf(type, 'UTTypeIdentifier').innerText: strings(
          valueOf(type, 'UTTypeConformsTo'),
        ),
    };
    // Apple's own types that are data.
    const data = {'public.data', 'public.zip-archive'};
    bool isData(String type) =>
        data.contains(type) || (kindsOf[type] ?? const []).any(isData);

    expect(kindsOf.keys, hasLength(3));
    expect(kindsOf.keys.where((type) => !isData(type)), isEmpty);
  });
}
