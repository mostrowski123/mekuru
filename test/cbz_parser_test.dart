import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:mekuru/core/platform/image_convert.dart';
import 'package:mekuru/features/manga/data/services/cbz_parser.dart';
import 'package:path/path.dart' as p;

import 'shared/avif_header.dart';
import 'shared/rar_fixtures.dart';

/// Minimal bytes that won't decode as a real image but pass filename filtering.
List<int> get fakeJpegBytes => [0xFF, 0xD8, 0xFF, 0xE0, 0, 0, 0, 0];

void main() {
  // Every extraction case runs on a ZIP and on a RAR of the same entries.
  for (final rar in [false, true]) {
    group(
      'CbzParser.extract (${rar ? 'RAR' : 'ZIP'})',
      skip: rar ? rarSkip : null,
      () {
        late Directory tmpDir;

        setUp(() {
          tmpDir = Directory.systemTemp.createTempSync('cbz_parser_test_');
        });

        tearDown(() {
          tmpDir.deleteSync(recursive: true);
        });

        /// Create a CBZ (ZIP), or a CBR (RAR), in [tmpDir] with the given
        /// [entries]. Each entry is a map of filename → content bytes.
        Future<String> createCbz(
          String name,
          Map<String, List<int>> entries,
        ) async {
          final archive = Archive();
          for (final entry in entries.entries) {
            archive.addFile(
              ArchiveFile(entry.key, entry.value.length, entry.value),
            );
          }
          final encoded = rar
              ? storedRar5(entries)
              : ZipEncoder().encode(archive);
          final cbzPath = '${tmpDir.path}/$name.${rar ? 'cbr' : 'cbz'}';
          await File(cbzPath).writeAsBytes(encoded);
          return cbzPath;
        }

        test('releases the archive file handle after extracting', () async {
          final cbzPath = await createCbz('handle', {
            'page.jpg': fakeJpegBytes,
          });

          await CbzParser.extract(cbzPath, '${tmpDir.path}/output');

          // Windows-only canary: deleting throws a sharing violation there if
          // the InputFileStream leaked. POSIX allows unlinking an open file, so
          // this cannot fail on Linux CI — it protects local Windows runs.
          File(cbzPath).deleteSync();
        });

        test('extracts an embedded .mokuro manifest beside images', () async {
          const mokuroJson = '{"title":"vol1","pages":[]}';
          final cbzPath = await createCbz('with_ocr', {
            'page_001.jpg': fakeJpegBytes,
            'vol1.mokuro': mokuroJson.codeUnits,
          });

          final outputDir = '${tmpDir.path}/output';
          final meta = await CbzParser.extract(cbzPath, outputDir);

          // p.join, not '/': the parser joins with the platform separator.
          expect(
            meta.mokuroJsonPath,
            p.join(outputDir, CbzParser.embeddedMokuroFileName),
          );
          expect(await File(meta.mokuroJsonPath!).readAsString(), mokuroJson);
          // The manifest is not an image page.
          expect(meta.imageFileNames, ['page_001.jpg']);
        });

        test(
          'mokuroJsonPath is null without a manifest, ignoring dot junk',
          () async {
            final cbzPath = await createCbz('plain', {
              'page_001.jpg': fakeJpegBytes,
              // macOS zip junk must not count as a manifest.
              '__MACOSX/._vol1.mokuro': [0x00],
            });

            final meta = await CbzParser.extract(
              cbzPath,
              '${tmpDir.path}/output',
            );

            expect(meta.mokuroJsonPath, isNull);
          },
        );

        test('reads ComicInfo.xml, which is not a page', () async {
          final cbzPath = await createCbz('info', {
            'page.jpg': fakeJpegBytes,
            'ComicInfo.xml': utf8.encode(
              '<ComicInfo><Title>題名</Title></ComicInfo>',
            ),
          });

          final meta = await CbzParser.extract(
            cbzPath,
            '${tmpDir.path}/output',
          );

          expect(meta.imageFileNames, ['page.jpg']);
          expect(meta.comicInfo?.title, '題名');
        });

        test('ignores a malformed comicinfo.xml', () async {
          final cbzPath = await createCbz('bad_info', {
            'page.jpg': fakeJpegBytes,
            'comicinfo.xml': utf8.encode('<ComicInfo><Title>broken'),
          });

          final meta = await CbzParser.extract(
            cbzPath,
            '${tmpDir.path}/output',
          );

          expect(meta.imageFileNames, ['page.jpg']);
          expect(meta.comicInfo, isNull);
        });

        test('extracts images and returns sorted filenames', () async {
          final cbzPath = await createCbz('test_manga', {
            'page_003.jpg': fakeJpegBytes,
            'page_001.jpg': fakeJpegBytes,
            'page_002.jpg': fakeJpegBytes,
          });

          final outputDir = '${tmpDir.path}/output';
          final metadata = await CbzParser.extract(cbzPath, outputDir);

          expect(metadata.title, 'test_manga');
          expect(metadata.imageFileNames, [
            'page_001.jpg',
            'page_002.jpg',
            'page_003.jpg',
          ]);
          expect(metadata.coverImagePath, contains('page_001.jpg'));
        });

        test('skips non-image files', () async {
          final cbzPath = await createCbz('mixed_content', {
            'page_01.jpg': fakeJpegBytes,
            'ComicInfo.xml': [0x3C], // <
            'thumbs.db': [0x00],
            'page_02.png': fakeJpegBytes,
          });

          final outputDir = '${tmpDir.path}/output';
          final metadata = await CbzParser.extract(cbzPath, outputDir);

          expect(metadata.imageFileNames, ['page_01.jpg', 'page_02.png']);
        });

        test('skips files whose basename starts with dot', () async {
          final cbzPath = await createCbz('with_hidden', {
            '.DS_Store': [0x00],
            '.hidden_image.jpg': fakeJpegBytes,
            'page_01.jpg': fakeJpegBytes,
          });

          final outputDir = '${tmpDir.path}/output';
          final metadata = await CbzParser.extract(cbzPath, outputDir);

          expect(metadata.imageFileNames, ['page_01.jpg']);
        });

        test('handles nested directory structure', () async {
          final cbzPath = await createCbz('nested', {
            'chapter1/page_01.jpg': fakeJpegBytes,
            'chapter1/page_02.jpg': fakeJpegBytes,
          });

          final outputDir = '${tmpDir.path}/output';
          final metadata = await CbzParser.extract(cbzPath, outputDir);

          // Images from nested dirs are flattened using basename.
          expect(metadata.imageFileNames.length, 2);
        });

        test('uses natural sort for filenames with numbers', () async {
          final cbzPath = await createCbz('natural_sort', {
            'page_10.jpg': fakeJpegBytes,
            'page_2.jpg': fakeJpegBytes,
            'page_1.jpg': fakeJpegBytes,
            'page_20.jpg': fakeJpegBytes,
          });

          final outputDir = '${tmpDir.path}/output';
          final metadata = await CbzParser.extract(cbzPath, outputDir);

          expect(metadata.imageFileNames, [
            'page_1.jpg',
            'page_2.jpg',
            'page_10.jpg',
            'page_20.jpg',
          ]);
        });

        test('handles empty archive', () async {
          final cbzPath = await createCbz('empty', {});

          final outputDir = '${tmpDir.path}/output';
          final metadata = await CbzParser.extract(cbzPath, outputDir);

          expect(metadata.imageFileNames, isEmpty);
          expect(metadata.coverImagePath, isNull);
        });

        test('counts the files it did not use, by kind', () async {
          // A bundle of volumes zipped together (MEKURU-3C).
          final cbzPath = await createCbz('bundle', {
            'Vol 1.cbz': [0x50, 0x4B, 0x03, 0x04],
            'Vol 2.CBZ': [0x50, 0x4B, 0x03, 0x04],
            'readme.txt': utf8.encode('synthetic'),
          });

          final metadata = await CbzParser.extract(
            cbzPath,
            '${tmpDir.path}/output',
          );

          expect(metadata.imageFileNames, isEmpty);
          expect(metadata.otherFiles, {'cbz': 2, 'txt': 1});
        });

        test('counts only the unused files beside the pages', () async {
          final cbzPath = await createCbz('pages_and_notes', {
            'page_2.jpg': fakeJpegBytes,
            'notes.txt': utf8.encode('synthetic'),
            'page_1.jpg': fakeJpegBytes,
          });

          final metadata = await CbzParser.extract(
            cbzPath,
            '${tmpDir.path}/output',
          );

          expect(metadata.imageFileNames, ['page_1.jpg', 'page_2.jpg']);
          expect(metadata.otherFiles, {'txt': 1});
        });

        test('names a kind by its extension only when it is short', () async {
          final cbzPath = await createCbz('odd_names', {
            '.DS_Store': [0x00],
            'README': [0x00],
            'notes.longextension': [0x00],
            'first.mokuro': utf8.encode('{"pages":[]}'),
            'second.mokuro': utf8.encode('{"pages":[]}'),
          });

          final metadata = await CbzParser.extract(
            cbzPath,
            '${tmpDir.path}/output',
          );

          // The first manifest is used. The second is unused and, like
          // `longextension`, has an extension too long to name: two others.
          expect(metadata.otherFiles, {'hidden': 1, 'none': 1, 'other': 2});
        });

        test('accepts various image extensions', () async {
          final cbzPath = await createCbz('extensions', {
            'page.jpg': fakeJpegBytes,
            'page.jpeg': fakeJpegBytes,
            'page.png': fakeJpegBytes,
            'page.gif': fakeJpegBytes,
            'page.webp': fakeJpegBytes,
            'page.bmp': fakeJpegBytes,
            'page.tiff': fakeJpegBytes,
            'page.tif': fakeJpegBytes,
            'page.avif': avifHeader(),
          });

          final outputDir = '${tmpDir.path}/output';
          final metadata = await CbzParser.extract(cbzPath, outputDir);

          expect(metadata.imageFileNames.length, 9);
          expect(metadata.dimensionsOf('page.avif')?.width, 1200);
        });

        test('title is derived from CBZ filename', () async {
          final cbzPath = await createCbz('My Awesome Manga Vol.3', {
            'page.jpg': fakeJpegBytes,
          });

          final outputDir = '${tmpDir.path}/output';
          final metadata = await CbzParser.extract(cbzPath, outputDir);

          expect(metadata.title, 'My Awesome Manga Vol.3');
        });

        test(
          'handles duplicate filenames from different subdirectories',
          () async {
            final cbzPath = await createCbz('dupes', {
              'chapter1/page_01.jpg': fakeJpegBytes,
              'chapter2/page_01.jpg': fakeJpegBytes,
            });

            final outputDir = '${tmpDir.path}/output';
            final metadata = await CbzParser.extract(cbzPath, outputDir);

            // The second file should get prefixed to avoid collision.
            expect(metadata.imageFileNames.length, 2);
            expect(metadata.imageFileNames.toSet().length, 2); // all unique
          },
        );

        test(
          'orders pages by their folder, whatever the archive order',
          () async {
            final cbzPath = await createCbz('chapters', {
              'ch2/001.jpg': fakeJpegBytes,
              'ch1/010.jpg': fakeJpegBytes,
              'ch1/002.jpg': fakeJpegBytes,
              'ch2/002.jpg': fakeJpegBytes,
            });

            final metadata = await CbzParser.extract(
              cbzPath,
              '${tmpDir.path}/output',
            );

            // ch1/002, ch1/010, ch2/001, ch2/002; the second 002.jpg is renamed.
            expect(metadata.imageFileNames, [
              '002.jpg',
              '010.jpg',
              '001.jpg',
              'ch2_002.jpg',
            ]);
            expect(metadata.coverImagePath, endsWith('002.jpg'));
          },
        );

        test('ignores case when ordering pages', () async {
          final cbzPath = await createCbz('mixed_case', {
            'Page10.jpg': fakeJpegBytes,
            'page2.jpg': fakeJpegBytes,
          });

          final metadata = await CbzParser.extract(
            cbzPath,
            '${tmpDir.path}/output',
          );

          expect(metadata.imageFileNames, ['page2.jpg', 'Page10.jpg']);
        });

        test(
          'avoids prefixed duplicate collisions with existing flattened names',
          () async {
            final cbzPath = await createCbz('dupe_prefix_collision', {
              'b_page_01.jpg': fakeJpegBytes,
              'a/page_01.jpg': fakeJpegBytes,
              'b/page_01.jpg': fakeJpegBytes,
            });

            final outputDir = '${tmpDir.path}/output';
            final metadata = await CbzParser.extract(cbzPath, outputDir);

            expect(metadata.imageFileNames.length, 3);
            expect(metadata.imageFileNames.toSet().length, 3);
          },
        );
      },
    );
  }

  group('CbzParser.extract reads the bytes, not the extension', () {
    late Directory tmpDir;

    setUp(() {
      tmpDir = Directory.systemTemp.createTempSync('cbz_sniff_test_');
    });

    tearDown(() {
      tmpDir.deleteSync(recursive: true);
    });

    Future<List<String>> pagesOf(String fileName, List<int> bytes) async {
      final path = p.join(tmpDir.path, fileName);
      await File(path).writeAsBytes(bytes);
      final meta = await CbzParser.extract(path, p.join(tmpDir.path, 'out'));
      return meta.imageFileNames;
    }

    test('a zip named .cbr', () async {
      final archive = Archive()
        ..addFile(ArchiveFile('page.jpg', fakeJpegBytes.length, fakeJpegBytes));

      expect(await pagesOf('book.cbr', ZipEncoder().encode(archive)), [
        'page.jpg',
      ]);
    });

    test('a RAR named .cbz, as servers send CBRs', skip: rarSkip, () async {
      expect(
        await pagesOf('book.cbz', storedRar5({'page.jpg': fakeJpegBytes})),
        ['page.jpg'],
      );
    });

    test('progress ends at 1 for a RAR', skip: rarSkip, () async {
      final path = p.join(tmpDir.path, 'book.cbr');
      await File(path).writeAsBytes(
        storedRar5({'1.jpg': fakeJpegBytes, '2.jpg': fakeJpegBytes}),
      );
      final progress = <double>[];

      await CbzParser.extract(
        path,
        p.join(tmpDir.path, 'out'),
        onProgress: progress.add,
      );

      expect(progress, isNotEmpty);
      expect(progress.last, 1.0);
      expect(progress, orderedEquals([...progress]..sort()));
    });
  });

  group('CbzParser image extension filtering', () {
    // Test the _isImageFile static method indirectly through extract behavior.
    // The logic is: files with image extensions are included, others are not.
    // We've already tested this above, but let's add edge cases.

    late Directory tmpDir;

    setUp(() {
      tmpDir = Directory.systemTemp.createTempSync('cbz_ext_test_');
    });

    tearDown(() {
      tmpDir.deleteSync(recursive: true);
    });

    test('rejects txt and xml files', () async {
      final archive = Archive();
      archive.addFile(ArchiveFile('readme.txt', 4, [0, 0, 0, 0]));
      archive.addFile(ArchiveFile('metadata.xml', 4, [0, 0, 0, 0]));
      archive.addFile(
        ArchiveFile('page.jpg', 8, [0xFF, 0xD8, 0xFF, 0xE0, 0, 0, 0, 0]),
      );
      final encoded = ZipEncoder().encode(archive);
      final cbzPath = '${tmpDir.path}/test.cbz';
      await File(cbzPath).writeAsBytes(encoded);

      final outputDir = '${tmpDir.path}/output';
      final metadata = await CbzParser.extract(cbzPath, outputDir);

      expect(metadata.imageFileNames, ['page.jpg']);
    });

    test('case-insensitive extension matching', () async {
      final archive = Archive();
      archive.addFile(
        ArchiveFile('page.JPG', 8, [0xFF, 0xD8, 0xFF, 0xE0, 0, 0, 0, 0]),
      );
      archive.addFile(
        ArchiveFile('page2.Png', 8, [0xFF, 0xD8, 0xFF, 0xE0, 0, 0, 0, 0]),
      );
      final encoded = ZipEncoder().encode(archive);
      final cbzPath = '${tmpDir.path}/test.cbz';
      await File(cbzPath).writeAsBytes(encoded);

      final outputDir = '${tmpDir.path}/output';
      final metadata = await CbzParser.extract(cbzPath, outputDir);

      // Should accept .JPG and .Png (case-insensitive).
      expect(metadata.imageFileNames.length, 2);
    });
  });

  group('readImageDimensionsFromBytes', () {
    Uint8List encoded(
      List<int> Function(img.Image) encode, {
      int width = 12,
      int height = 34,
    }) => Uint8List.fromList(encode(img.Image(width: width, height: height)));

    test('reads JPEG dimensions', () {
      final dims = readImageDimensionsFromBytes(encoded(img.encodeJpg));
      expect([dims?.width, dims?.height], [12, 34]);
    });

    test('reads PNG dimensions', () {
      final dims = readImageDimensionsFromBytes(encoded(img.encodePng));
      expect([dims?.width, dims?.height], [12, 34]);
    });

    test('reads formats without a direct parser via the fallback', () {
      // GIF and BMP go through the image package's header decode.
      for (final encode in [img.encodeGif, img.encodeBmp]) {
        final dims = readImageDimensionsFromBytes(encoded(encode));
        expect([dims?.width, dims?.height], [12, 34]);
      }
    });

    test('reads a JPEG without decoding its pixel data', () {
      // Truncated past the SOF header, so no scan data remains. A full decode
      // cannot succeed; reading the size must still work. This is the whole
      // point — img.decodeImage here costs ~31ms on a 1600x2300 page because
      // it allocates the entire coefficient buffer just to expose width and
      // height, which is what made CBZ import take minutes.
      final full = encoded(img.encodeJpg, width: 640, height: 480);
      final headerOnly = Uint8List.sublistView(full, 0, full.length ~/ 4);

      expect(
        () => img.decodeImage(headerOnly),
        throwsA(anything),
        reason: 'guard: a full decode must fail on this truncated input',
      );

      final dims = readImageDimensionsFromBytes(headerOnly);
      expect([dims?.width, dims?.height], [640, 480]);
    });

    test('reads the primary AVIF size, not a thumbnail', () {
      final dims = readImageDimensionsFromBytes(avifHeader());
      expect([dims?.width, dims?.height], [1200, 1700]);
    });

    test('reads the size of a page ImageIO encoded', () {
      final page = base64Decode(avifPageBase64);
      expect(isAvif(page), isTrue);
      final dims = readImageDimensionsFromBytes(page);
      expect([dims?.width, dims?.height], [96, 128]);
    });

    test('recognises AVIF by its ftyp brands only', () {
      expect(isAvif(avifHeader()), isTrue);
      expect(isAvif(avifHeader(major: 'mif1', compatible: 'avif')), isTrue);
      expect(isAvif(avifHeader(major: 'heic', compatible: 'heic')), isFalse);
      expect(isAvif(encoded(img.encodePng)), isFalse);
      expect(isAvif(encoded(img.encodeJpg)), isFalse);
    });

    test('returns null rather than throwing on unusable bytes', () {
      for (final bytes in [
        <int>[],
        [1, 2, 3, 4],
        [0xFF, 0xD8], // JPEG magic with no frame header
        [0xFF, 0xD8, 0xFF, 0xE0, 0, 0, 0, 0], // the test fixture bytes
      ]) {
        expect(readImageDimensionsFromBytes(Uint8List.fromList(bytes)), isNull);
      }
    });
  });

  group('CbzParser.extract page dimensions', () {
    late Directory tmpDir;

    setUp(() {
      tmpDir = Directory.systemTemp.createTempSync('cbz_dims_test_');
    });

    tearDown(() {
      tmpDir.deleteSync(recursive: true);
    });

    Future<String> createCbz(
      String name,
      Map<String, List<int>> entries,
    ) async {
      final archive = Archive();
      for (final entry in entries.entries) {
        archive.addFile(
          ArchiveFile(entry.key, entry.value.length, entry.value),
        );
      }
      final cbzPath = '${tmpDir.path}/$name.cbz';
      await File(cbzPath).writeAsBytes(ZipEncoder().encode(archive));
      return cbzPath;
    }

    List<int> png(int width, int height) =>
        img.encodePng(img.Image(width: width, height: height));

    test('reports dimensions per page during extraction', () async {
      // Dimensions come from the bytes already in hand while extracting, so
      // importing never re-reads the pages back off disk.
      final cbzPath = await createCbz('sized', {
        'page_1.png': png(100, 200),
        'page_2.png': png(300, 400),
      });

      final metadata = await CbzParser.extract(cbzPath, '${tmpDir.path}/out');

      expect(metadata.imageFileNames, ['page_1.png', 'page_2.png']);
      expect(metadata.dimensionsOf('page_1.png')?.width, 100);
      expect(metadata.dimensionsOf('page_1.png')?.height, 200);
      expect(metadata.dimensionsOf('page_2.png')?.width, 300);
      expect(metadata.dimensionsOf('page_2.png')?.height, 400);
    });

    test('yields null dimensions for pages that cannot be parsed', () async {
      final cbzPath = await createCbz('mixed', {
        'good.png': png(10, 20),
        'bad.jpg': fakeJpegBytes,
      });

      final metadata = await CbzParser.extract(cbzPath, '${tmpDir.path}/out');

      expect(metadata.imageFileNames, hasLength(2));
      expect(metadata.dimensionsOf('good.png')?.width, 10);
      expect(metadata.dimensionsOf('bad.jpg'), isNull);
    });

    test('reports extraction progress across the whole run', () async {
      final cbzPath = await createCbz('progress', {
        'a.png': png(8, 8),
        'b.png': png(8, 8),
        'c.png': png(8, 8),
        'd.png': png(8, 8),
      });
      final progress = <double>[];

      await CbzParser.extract(
        cbzPath,
        '${tmpDir.path}/out',
        onProgress: progress.add,
      );

      expect(progress, [0.25, 0.5, 0.75, 1.0]);
    });
  });
}
