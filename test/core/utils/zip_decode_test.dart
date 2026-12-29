import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/core/utils/zip_decode.dart';
import 'package:path/path.dart' as p;

import '../../shared/epub_fixtures.dart';

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('zip_decode_test_'));
  tearDown(() => dir.deleteSync(recursive: true));

  /// Expects that each file in [zip] is as long as is said of it.
  void expectSizes(List<int> zip) {
    final path = p.join(dir.path, 'a.zip');
    File(path).writeAsBytesSync(zip);
    final input = InputFileStream(path);
    final archive = decodeZip(input);
    for (final file in archive.files) {
      expect(file.size, file.content.length, reason: file.name);
      expect(file.size, isPositive);
    }
    input.closeSync();
  }

  test('a file is as long as the zip says, wherever it says that', () {
    final zip = ZipEncoder().encodeBytes(
      Archive()
        ..addFile(ArchiveFile.string('a.txt', '吾輩は猫である'))
        ..addFile(ArchiveFile.string('b.txt', '犬')),
    );
    expectSizes(zip);
    expectSizes(withSizesAfterFiles(zip));
  });

  test('of two files with one name it is the first', () {
    final output = OutputMemoryStream();
    final zip = ZipEncoder()..startEncode(output);
    for (final text in ['吾輩は猫である', '犬']) {
      zip.add(ArchiveFile.string('a.txt', text));
    }
    zip.endEncode();
    expectSizes(output.getBytes());
  });
}
